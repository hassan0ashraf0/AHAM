from __future__ import annotations

from io import BytesIO
from pathlib import Path
from urllib.parse import urlencode, urlsplit
from wsgiref.util import setup_testing_defaults

import pytest

import sys
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "website"))
import application as app


@pytest.fixture(autouse=True)
def isolated_db(tmp_path, monkeypatch):
    monkeypatch.setattr(app, "DB_PATH", tmp_path / "sports_store_test.db")
    app.init_db()
    yield


def request(path, method="GET", fields=None, cookie="", referer="/", content_type="application/x-www-form-urlencoded"):
    fields = fields or {}
    if content_type == "application/x-www-form-urlencoded":
        body = urlencode(fields).encode()
    else:
        body = fields if isinstance(fields, bytes) else b""
    environ = {}
    setup_testing_defaults(environ)
    parsed_path = urlsplit(path)
    environ.update({
        "PATH_INFO": parsed_path.path,
        "REQUEST_METHOD": method,
        "QUERY_STRING": parsed_path.query,
        "wsgi.input": BytesIO(body),
        "CONTENT_LENGTH": str(len(body)),
        "CONTENT_TYPE": content_type,
        "HTTP_COOKIE": cookie,
        "HTTP_REFERER": referer,
    })
    captured = {}
    def start_response(status, headers):
        captured["status"] = status
        captured["headers"] = dict(headers)
    output = b"".join(app.application(environ, start_response))
    set_cookie = captured["headers"].get("Set-Cookie", "")
    next_cookie = set_cookie.split(";", 1)[0] if set_cookie else cookie
    captured["body"] = output.decode("utf-8", errors="replace")
    return captured, next_cookie


def csrf_for(cookie):
    return app.load_session({"HTTP_COOKIE": cookie})["csrf"]


def login(email="customer@sportsstore.local", password="Customer@123", cookie=""):
    _, cookie = request("/login", cookie=cookie)
    fields = {"csrf_token": csrf_for(cookie), "email": email, "password": password, "next": "/account"}
    response, cookie = request("/login", "POST", fields, cookie)
    assert response["status"].startswith("303")
    return cookie


def test_home_catalog_and_product_pages_render():
    for path in ("/", "/catalog", "/product/1", "/about", "/contact", "/login", "/register"):
        response, _ = request(path)
        assert response["status"].startswith("200"), path
        assert "AHAM" in response["body"]


def test_seed_contains_13_jerseys_and_unique_images():
    db = app.connect_db()
    try:
        assert db.execute("SELECT COUNT(*) FROM products WHERE subcategory_id=2").fetchone()[0] == 13
        urls = [r[0] for r in db.execute("SELECT image_url FROM product_images WHERE product_id BETWEEN 1 AND 12")]
        assert len(urls) == 12
        assert len(set(urls)) == 12
    finally:
        db.close()


def test_admin_routes_are_protected_and_dashboard_renders():
    response, cookie = request("/admin")
    assert response["status"].startswith("303")
    cookie = login("admin@sportsstore.local", "Admin@123", cookie)
    for path in ("/admin", "/admin/suppliers", "/admin/promos", "/admin/reports", "/admin/products/new", "/admin/products/1/edit"):
        response, cookie = request(path, cookie=cookie)
        assert response["status"].startswith("200"), path


def test_register_profile_and_logout():
    _, cookie = request("/register")
    fields = {
        "csrf_token": csrf_for(cookie), "full_name": "Test Customer", "email": "new.customer@example.test",
        "phone": "01012345678", "password": "TestPass123", "confirm_password": "TestPass123"
    }
    response, cookie = request("/register", "POST", fields, cookie)
    assert response["status"].startswith("303")
    response, cookie = request("/account", cookie=cookie)
    assert response["status"].startswith("200")
    assert "Test Customer" in response["body"]
    fields = {"csrf_token": csrf_for(cookie)}
    response, cookie = request("/logout", "POST", fields, cookie)
    assert response["status"].startswith("303")


def test_search_sort_and_filter_work_together():
    response, _ = request("/catalog?q=Real%20Madrid&category=1&subcategory=2&sort=price_desc")
    assert response["status"].startswith("200")
    assert "Real Madrid 26/27 Home Jersey" in response["body"]
    assert "FC Barcelona" not in response["body"]


def test_guest_cart_and_paid_checkout_with_promo_deduct_stock_atomically():
    _, cookie = request("/product/1")
    fields = {"csrf_token": csrf_for(cookie), "variant_id": "1", "quantity": "1"}
    response, cookie = request("/cart/add", "POST", fields, cookie, referer="/product/1")
    assert response["status"].startswith("303")
    cookie = login(cookie=cookie)
    response, cookie = request("/cart", cookie=cookie)
    assert "Real Madrid 26/27 Home Jersey" in response["body"]
    fields = {
        "csrf_token": csrf_for(cookie), "full_name": "Demo Customer", "phone": "01000000002",
        "address": "Smouha", "city": "Alexandria", "payment_method": "simulated_card", "promo_code": "WELCOME10"
    }
    response, cookie = request("/checkout", "POST", fields, cookie)
    assert response["status"].startswith("303")
    db = app.connect_db()
    try:
        order = db.execute("SELECT * FROM orders ORDER BY order_id DESC LIMIT 1").fetchone()
        assert order["payment_status"] == "paid"
        assert order["discount_piasters"] > 0
        assert db.execute("SELECT stock_qty FROM product_variants WHERE variant_id=1").fetchone()[0] == 1
        assert db.execute("SELECT COUNT(*) FROM cart_items WHERE user_id=2").fetchone()[0] == 0
    finally:
        db.close()


def test_failed_checkout_rolls_back_order_and_keeps_cart():
    cookie = login()
    fields = {"csrf_token": csrf_for(cookie), "variant_id": "2", "quantity": "1"}
    request("/cart/add", "POST", fields, cookie, referer="/product/1")
    db = app.connect_db()
    try:
        db.execute("UPDATE product_variants SET stock_qty=0 WHERE variant_id=2")
        before = db.execute("SELECT COUNT(*) FROM orders").fetchone()[0]
    finally:
        db.close()
    fields = {"csrf_token": csrf_for(cookie), "full_name": "Demo Customer", "phone": "01000000002", "address": "Smouha", "city": "Alexandria", "payment_method": "cash_on_delivery"}
    request("/checkout", "POST", fields, cookie)
    db = app.connect_db()
    try:
        assert db.execute("SELECT COUNT(*) FROM orders").fetchone()[0] == before
        assert db.execute("SELECT COUNT(*) FROM cart_items WHERE user_id=2").fetchone()[0] == 1
        assert db.execute("SELECT stock_qty FROM product_variants WHERE variant_id=2").fetchone()[0] == 0
    finally:
        db.close()


def test_database_trigger_enforces_aggregate_stock_limit():
    db = app.connect_db()
    try:
        with pytest.raises(Exception):
            db.execute("INSERT INTO product_variants(product_id,size,color,sku,stock_qty) VALUES (1,'XXL','White','OVER-CAP-1',10)")
        total = db.execute("SELECT SUM(stock_qty) FROM product_variants WHERE product_id=1").fetchone()[0]
        assert total <= 10
    finally:
        db.close()


def test_supplier_receipt_updates_stock_and_rejects_over_cap():
    cookie = login("admin@sportsstore.local", "Admin@123")
    fields = {"csrf_token": csrf_for(cookie)}
    response, cookie = request("/admin/supplier-orders/1/receive", "POST", fields, cookie)
    assert response["status"].startswith("303")
    db = app.connect_db()
    try:
        assert db.execute("SELECT status FROM supplier_orders WHERE supplier_order_id=1").fetchone()[0] == "received"
        before = db.execute("SELECT SUM(stock_qty) FROM product_variants WHERE product_id=15").fetchone()[0]
        cur = db.execute("INSERT INTO supplier_orders(supplier_order_number,supplier_id,status) VALUES ('PO-OVER-CAP',2,'pending')")
        db.execute("INSERT INTO supplier_order_items(supplier_order_id,variant_id,quantity_ordered,unit_cost_piasters) VALUES (?,?,?,?)", (cur.lastrowid,55,10,10000))
        po_id = cur.lastrowid
    finally:
        db.close()
    fields = {"csrf_token": csrf_for(cookie)}
    request(f"/admin/supplier-orders/{po_id}/receive", "POST", fields, cookie)
    db = app.connect_db()
    try:
        assert db.execute("SELECT status FROM supplier_orders WHERE supplier_order_id=?", (po_id,)).fetchone()[0] == "pending"
        assert db.execute("SELECT SUM(stock_qty) FROM product_variants WHERE product_id=15").fetchone()[0] == before
    finally:
        db.close()


def test_language_switch_changes_direction_and_content():
    _, cookie = request("/")
    response, cookie = request("/lang/ar", cookie=cookie, referer="/")
    response, cookie = request("/", cookie=cookie)
    assert 'lang="ar" dir="rtl"' in response["body"]
    assert "الرئيسية" in response["body"]


def test_reports_are_database_backed_and_render():
    cookie = login("admin@sportsstore.local", "Admin@123")
    response, cookie = request("/admin/reports", cookie=cookie)
    assert response["status"].startswith("200")
    assert "TOTAL SALES" in response["body"]
    assert "Real Madrid" in response["body"]


def test_admin_can_create_product_and_database_rejects_overstock_form():
    cookie = login("admin@sportsstore.local", "Admin@123")
    fields = {
        "csrf_token": csrf_for(cookie), "sku": "TEST-TRAIN-01", "name_en": "Test Training Tee", "name_ar": "تيشيرت تدريب تجريبي",
        "description_en": "Test description", "description_ar": "وصف تجريبي", "category_id": "1", "subcategory_id": "1",
        "brand_id": "1", "supplier_id": "1", "price_egp": "150", "price_basis": "demonstration",
        "image_url": "https://images.example.test/test-tee.jpg", "source_page": "https://example.test/product",
        "variants": "M | Black | 2\nL | Black | 3"
    }
    response, cookie = request("/admin/products/new", "POST", fields, cookie)
    assert response["status"].startswith("303")
    db = app.connect_db()
    try:
        product = db.execute("SELECT product_id FROM products WHERE sku='TEST-TRAIN-01'").fetchone()
        assert product
        assert db.execute("SELECT SUM(stock_qty) FROM product_variants WHERE product_id=?", (product["product_id"],)).fetchone()[0] == 5
    finally:
        db.close()
    fields["csrf_token"] = csrf_for(cookie)
    fields["variants"] = "M | Black | 6\nL | Black | 5"
    response, cookie = request(f"/admin/products/{product['product_id']}/edit", "POST", fields, cookie)
    assert response["status"].startswith("303")
    db = app.connect_db()
    try:
        assert db.execute("SELECT SUM(stock_qty) FROM product_variants WHERE product_id=?", (product["product_id"],)).fetchone()[0] == 5
    finally:
        db.close()


def test_catalog_taxonomy_and_promo_admin_work():
    cookie = login("admin@sportsstore.local", "Admin@123")
    response, cookie = request("/admin/categories", cookie=cookie)
    assert response["status"].startswith("200")
    fields = {"csrf_token": csrf_for(cookie), "action": "add_subcategory", "category_id": "1", "name_en": "Training Tops", "name_ar": "قمصان التدريب"}
    request("/admin/categories", "POST", fields, cookie)
    db = app.connect_db()
    try:
        assert db.execute("SELECT 1 FROM subcategories WHERE name_en='Training Tops'").fetchone()
    finally:
        db.close()
    fields = {"csrf_token": csrf_for(cookie), "code": "TEST20", "discount_type": "percentage", "discount_value": "20", "minimum_order": "0", "usage_limit": "5"}
    request("/admin/promos", "POST", fields, cookie)
    db = app.connect_db()
    try:
        promo = db.execute("SELECT * FROM promo_codes WHERE code='TEST20'").fetchone()
        assert promo and promo["discount_value"] == 20 and promo["usage_limit"] == 5
        promo_id = promo["promo_code_id"]
    finally:
        db.close()
    fields = {"csrf_token": csrf_for(cookie), "code": "TEST25", "discount_type": "percentage", "discount_value": "25", "minimum_order": "100", "usage_limit": "6"}
    request(f"/admin/promos/{promo_id}/edit", "POST", fields, cookie)
    db = app.connect_db()
    try:
        promo = db.execute("SELECT * FROM promo_codes WHERE promo_code_id=?", (promo_id,)).fetchone()
        assert promo["code"] == "TEST25" and promo["discount_value"] == 25 and promo["minimum_order_piasters"] == 10000
    finally:
        db.close()


def test_uploaded_image_validation_and_storage(tmp_path, monkeypatch):
    monkeypatch.setattr(app, "UPLOAD_DIR", tmp_path)
    image = {"content_type": "image/png", "data": b"\x89PNG\r\n\x1a\n" + b"demo-image-data", "filename": "demo.png"}
    relative = app.save_uploaded_image(image)
    assert relative.startswith("/static/uploads/products/")
    assert (tmp_path / Path(relative).name).exists()
    with pytest.raises(ValueError):
        app.save_uploaded_image({"content_type": "text/plain", "data": b"not-image", "filename": "x.txt"})


def test_revoked_session_cookie_cannot_reopen_customer_account():
    cookie = login()
    old_cookie = cookie
    fields = {"csrf_token": csrf_for(cookie)}
    request("/logout", "POST", fields, cookie)
    response, _ = request("/account", cookie=old_cookie)
    assert response["status"].startswith("303")
    assert response["headers"].get("Location", "").startswith("/login")


def test_concurrent_stock_decrements_are_serialized_by_immediate_transactions():
    import threading
    db = app.connect_db()
    try:
        db.execute("UPDATE product_variants SET stock_qty=1 WHERE variant_id=1")
        db.execute("UPDATE product_variants SET stock_qty=0 WHERE variant_id IN (2,3,4)")
    finally:
        db.close()
    outcomes = []
    barrier = threading.Barrier(2)
    def attempt_purchase():
        conn = app.connect_db()
        try:
            barrier.wait()
            conn.execute("BEGIN IMMEDIATE")
            stock = conn.execute("SELECT stock_qty FROM product_variants WHERE variant_id=1").fetchone()[0]
            if stock > 0:
                conn.execute("UPDATE product_variants SET stock_qty=stock_qty-1 WHERE variant_id=1")
                conn.execute("COMMIT")
                outcomes.append(True)
            else:
                conn.execute("ROLLBACK")
                outcomes.append(False)
        finally:
            conn.close()
    threads = [threading.Thread(target=attempt_purchase) for _ in range(2)]
    for thread in threads: thread.start()
    for thread in threads: thread.join()
    assert sorted(outcomes) == [False, True]
    db = app.connect_db()
    try:
        assert db.execute("SELECT stock_qty FROM product_variants WHERE variant_id=1").fetchone()[0] == 0
    finally:
        db.close()


def test_customer_can_change_password_and_old_session_is_revoked():
    cookie = login()
    old_cookie = cookie
    fields = {
        "csrf_token": csrf_for(cookie), "current_password": "Customer@123",
        "new_password": "Customer@456", "confirm_password": "Customer@456"
    }
    response, cookie = request("/account/password", "POST", fields, cookie)
    assert response["status"].startswith("303")
    response, _ = request("/account", cookie=old_cookie)
    assert response["status"].startswith("303")
    new_cookie = login(password="Customer@456")
    response, _ = request("/account", cookie=new_cookie)
    assert response["status"].startswith("200")


def test_update_trigger_also_enforces_aggregate_stock_limit():
    db = app.connect_db()
    try:
        with pytest.raises(Exception):
            db.execute("UPDATE product_variants SET stock_qty=10 WHERE variant_id=1")
        total = db.execute("SELECT SUM(stock_qty) FROM product_variants WHERE product_id=1").fetchone()[0]
        assert total <= 10
    finally:
        db.close()


def test_database_rejects_product_category_subcategory_mismatch():
    db = app.connect_db()
    try:
        with pytest.raises(Exception):
            db.execute("""INSERT INTO products(sku,name_en,name_ar,brand_id,category_id,subcategory_id,price_piasters)
                VALUES ('BAD-CAT-01','Bad category','تصنيف خاطئ',1,1,3,10000)""")
    finally:
        db.close()


def test_startup_does_not_overwrite_existing_admin_catalog_edits():
    db = app.connect_db()
    try:
        db.execute("UPDATE products SET name_en='Admin Edited Product' WHERE product_id=13")
    finally:
        db.close()
    app.init_db()
    db = app.connect_db()
    try:
        assert db.execute("SELECT name_en FROM products WHERE product_id=13").fetchone()[0] == 'Admin Edited Product'
    finally:
        db.close()


def test_sample_order_header_matches_order_item_totals():
    db = app.connect_db()
    try:
        order = db.execute("SELECT subtotal_piasters,discount_piasters,total_piasters FROM orders WHERE order_id=1").fetchone()
        lines = db.execute("SELECT COALESCE(SUM(line_total_piasters),0) FROM order_items WHERE order_id=1").fetchone()[0]
        assert order["subtotal_piasters"] == lines
        assert order["total_piasters"] == order["subtotal_piasters"] - order["discount_piasters"]
    finally:
        db.close()


def test_all_seeded_products_have_unique_primary_image_and_attributed_source():
    db = app.connect_db()
    try:
        rows = db.execute("SELECT p.product_id,pi.image_url,pi.source_page FROM products p LEFT JOIN product_images pi ON pi.product_id=p.product_id AND pi.is_primary=1").fetchall()
        assert len(rows) == 34
        assert all(row["image_url"] and row["source_page"] for row in rows)
        assert len({row["image_url"] for row in rows}) == 34
    finally:
        db.close()


def test_seeded_stock_movement_ledger_reconciles_to_variant_stock():
    db = app.connect_db()
    try:
        for row in db.execute("SELECT variant_id,stock_qty FROM product_variants"):
            movement_total = db.execute("SELECT COALESCE(SUM(quantity_change),0) FROM stock_movements WHERE variant_id=?", (row["variant_id"],)).fetchone()[0]
            assert movement_total == row["stock_qty"]
    finally:
        db.close()


def test_multipart_parser_accepts_multiple_gallery_uploads():
    boundary = "----SportsStoreBoundary"
    payload = b"\x89PNG\r\n\x1a\n" + b"sample-image"
    parts = []
    for filename in ("gallery-one.png", "gallery-two.png"):
        parts.append(
            f"--{boundary}\r\nContent-Disposition: form-data; name=\"gallery_images\"; filename=\"{filename}\"\r\nContent-Type: image/png\r\n\r\n".encode()
            + payload + b"\r\n"
        )
    body = b"".join(parts) + f"--{boundary}--\r\n".encode()
    environ = {"REQUEST_METHOD": "POST", "CONTENT_LENGTH": str(len(body)), "CONTENT_TYPE": f"multipart/form-data; boundary={boundary}", "wsgi.input": BytesIO(body)}
    fields, files = app.parse_request(environ)
    assert fields == {}
    assert isinstance(files["gallery_images"], list)
    assert [f["filename"] for f in files["gallery_images"]] == ["gallery-one.png", "gallery-two.png"]


def test_supplier_directory_can_be_edited_and_stock_audit_renders():
    cookie = login("admin@sportsstore.local", "Admin@123")
    fields = {"csrf_token": csrf_for(cookie), "supplier_name": "New Supplier", "email": "new@supplier.test", "phone": "01234567890", "address": "Alexandria"}
    request("/admin/suppliers", "POST", fields, cookie)
    db = app.connect_db()
    try:
        supplier = db.execute("SELECT * FROM suppliers WHERE supplier_name='New Supplier'").fetchone()
        assert supplier
        supplier_id = supplier["supplier_id"]
    finally:
        db.close()
    fields = {"csrf_token": csrf_for(cookie), "supplier_name": "Updated Supplier", "email": "updated@supplier.test", "phone": "01000000000", "address": "Cairo"}
    request(f"/admin/suppliers/{supplier_id}/edit", "POST", fields, cookie)
    db = app.connect_db()
    try:
        assert db.execute("SELECT supplier_name FROM suppliers WHERE supplier_id=?", (supplier_id,)).fetchone()[0] == "Updated Supplier"
    finally:
        db.close()
    response, cookie = request("/admin/suppliers", cookie=cookie)
    assert response["status"].startswith("200")
    assert "Recent stock movements" in response["body"]
    assert "Updated Supplier" in response["body"]


def test_admin_product_form_saves_main_and_multiple_gallery_uploads(tmp_path, monkeypatch):
    monkeypatch.setattr(app, "UPLOAD_DIR", tmp_path)
    cookie = login("admin@sportsstore.local", "Admin@123")
    fields = {
        "csrf_token": csrf_for(cookie), "sku": "UPLOAD-GALLERY-01", "name_en": "Gallery Test Product", "name_ar": "منتج اختبار المعرض",
        "description_en": "Image upload test", "description_ar": "اختبار رفع الصور", "category_id": "1", "subcategory_id": "1",
        "brand_id": "1", "supplier_id": "1", "price_egp": "200", "price_basis": "demonstration",
        "image_url": "", "source_page": "https://example.test/image-source", "price_source_url": "", "variants": "M | Black | 1"
    }
    boundary = "----SportsStoreGalleryBoundary"
    body = bytearray()
    def add_field(name, value):
        body.extend(f"--{boundary}\r\nContent-Disposition: form-data; name=\"{name}\"\r\n\r\n{value}\r\n".encode())
    def add_file(name, filename):
        body.extend(f"--{boundary}\r\nContent-Disposition: form-data; name=\"{name}\"; filename=\"{filename}\"\r\nContent-Type: image/png\r\n\r\n".encode())
        body.extend(b"\x89PNG\r\n\x1a\n" + filename.encode() + b"\r\n")
    for name, value in fields.items(): add_field(name, value)
    add_file("image", "main.png")
    add_file("gallery_images", "gallery-a.png")
    add_file("gallery_images", "gallery-b.png")
    body.extend(f"--{boundary}--\r\n".encode())
    response, cookie = request("/admin/products/new", "POST", bytes(body), cookie, content_type=f"multipart/form-data; boundary={boundary}")
    assert response["status"].startswith("303")
    db = app.connect_db()
    try:
        product = db.execute("SELECT product_id FROM products WHERE sku='UPLOAD-GALLERY-01'").fetchone()
        assert product
        images = db.execute("SELECT image_url,is_primary FROM product_images WHERE product_id=? ORDER BY is_primary DESC,image_id", (product["product_id"],)).fetchall()
        assert len(images) == 3 and images[0]["is_primary"] == 1
        assert sum(1 for row in images if not row["is_primary"]) == 2
        assert all(row["image_url"].startswith("/static/uploads/products/") for row in images)
    finally:
        db.close()

def test_catalog_expanded_and_all_images_local():
    db = app.connect_db()
    try:
        rows = db.execute("SELECT s.subcategory_id, COUNT(p.product_id) FROM subcategories s LEFT JOIN products p USING(subcategory_id) GROUP BY s.subcategory_id").fetchall()
        assert len(rows) == 11 and min(row[1] for row in rows) >= 2
        for row in db.execute("SELECT image_url FROM product_images WHERE is_primary=1"):
            assert row[0].startswith("/static/uploads/products/")
            assert (app.STATIC_DIR / row[0].removeprefix("/static/")).is_file()
    finally:
        db.close()


@pytest.mark.parametrize(("path", "active"), [
    ("/", "/"), ("/catalog", "/catalog"),
    ("/catalog?category=1", "/catalog?category=1"),
    ("/catalog?category=2&sort=price_asc", "/catalog?category=2"),
    ("/catalog?subcategory=6", "/catalog?category=3"),
    ("/catalog?category=4", "/catalog?category=4"),
    ("/catalog?subcategory=11", "/catalog?category=5"),
    ("/catalog?category=1&subcategory=2", "/catalog?subcategory=2"),
    ("/product/1", "/catalog?subcategory=2"),
    ("/product/14", "/catalog?category=2"),
])
def test_active_navigation_server_rendered(path, active):
    for _ in range(2):  # direct page load and refresh
        response, _ = request(path)
        assert response["status"].startswith("200")
        assert f'href="{active}" class="nav-active" aria-current="page"' in response["body"]
        assert response["body"].count('aria-current="page"') == 1


def test_stock_inputs_add_edit_zero_and_invalid():
    cookie = login("admin@sportsstore.local", "Admin@123")
    response, cookie = request("/admin/products/new", cookie=cookie)
    assert 'name="variant_stock_0" value="" min="0" max="10" step="1"' in response["body"]
    fields = {
        "csrf_token": csrf_for(cookie), "sku": "AHAM-STOCK-TEST", "name_en": "Inventory Test Tee", "name_ar": "تيشيرت اختبار",
        "category_id": "1", "subcategory_id": "1", "price_egp": "100", "price_basis": "demonstration",
        "image_url": "/static/uploads/products/ts-nike-club.webp",
        "variant_size_0": "M", "variant_color_0": "Blue", "variant_stock_0": "4",
        "variant_size_1": "L", "variant_color_1": "Blue", "variant_stock_1": "3",
    }
    response, cookie = request("/admin/products/new", "POST", fields, cookie)
    assert response["headers"]["Location"] == "/admin"
    with app.connect_db() as db:
        pid = db.execute("SELECT product_id FROM products WHERE sku='AHAM-STOCK-TEST'").fetchone()[0]
    edit = f"/admin/products/{pid}/edit"
    def total():
        with app.connect_db() as db:
            return db.execute("SELECT SUM(stock_qty) FROM product_variants WHERE product_id=?", (pid,)).fetchone()[0]
    assert total() == 7
    form, cookie = request(edit, cookie=cookie)
    assert 'value="4" min="0" max="10" step="1"' in form["body"]
    for invalid in ["-1", "1.5", "1e0", "", "11"]:
        fields["variant_stock_0"] = invalid
        fields["csrf_token"] = csrf_for(cookie)
        response, cookie = request(edit, "POST", fields, cookie)
        assert response["headers"]["Location"] == edit
        assert total() == 7
    fields.update(variant_stock_0="0", variant_stock_1="0", csrf_token=csrf_for(cookie))
    response, cookie = request(edit, "POST", fields, cookie)
    assert response["headers"]["Location"] == "/admin"
    assert total() == 0
    detail, cookie = request(f"/product/{pid}", cookie=cookie)
    assert "Out of stock" in detail["body"] and 'type="submit" disabled' in detail["body"]
    catalog, _ = request("/catalog?availability=out_stock&q=Inventory+Test+Tee", cookie=cookie)
    assert "Inventory Test Tee" in catalog["body"]
    fields.update(variant_stock_0="2", csrf_token=csrf_for(cookie))
    response, cookie = request(edit, "POST", fields, cookie)
    assert total() == 2
    with app.connect_db() as db:
        assert db.execute("SELECT SUM(quantity_change) FROM stock_movements JOIN product_variants USING(variant_id) WHERE product_id=?", (pid,)).fetchone()[0] == 2


def test_database_rejects_fractional_stock():
    import sqlite3
    with app.connect_db() as db:
        with pytest.raises(sqlite3.IntegrityError):
            db.execute("UPDATE product_variants SET stock_qty=1.25 WHERE variant_id=1")
        with pytest.raises(sqlite3.IntegrityError):
            db.execute("INSERT INTO product_variants(product_id, size, color, sku, stock_qty) VALUES(1,'XXS','White','FRACTION-TEST',1.5)")


def test_upgrade_existing_database_preserves_records(monkeypatch, tmp_path):
    # Simulate the database as it was before the AHAM migration.
    import sqlite3
    path = tmp_path / "legacy.db"
    with sqlite3.connect(path) as db:
        db.executescript((app.PROJECT_DIR / "database/database_DDL.sql").read_text())
        seed = (app.PROJECT_DIR / "database/database_DML.sql").read_text().split("-- AHAM catalog expansion and local photo migration.")[0]
        db.executescript(seed)
        db.execute("UPDATE product_variants SET stock_qty=0 WHERE variant_id=1")
        db.execute("UPDATE product_images SET image_url='https://example.test/admin-custom.webp' WHERE product_id=2")
    monkeypatch.setattr(app,"DB_PATH",path)
    app.init_db()
    app.init_db()
    with app.connect_db() as db:
        assert db.execute("SELECT COUNT(*) FROM products").fetchone()[0] == 34
        assert db.execute("SELECT stock_qty FROM product_variants WHERE variant_id=1").fetchone()[0] == 0
        assert db.execute("SELECT image_url FROM product_images WHERE product_id=2").fetchone()[0] == "https://example.test/admin-custom.webp"
        assert db.execute("SELECT COUNT(*) FROM schema_migrations").fetchone()[0] == 1
        assert db.execute("SELECT COUNT(*) FROM orders").fetchone()[0] > 0
