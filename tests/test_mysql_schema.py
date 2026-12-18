from pathlib import Path
import os
import pytest

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = (ROOT / "database" / "mysql_schema.sql").read_text(encoding="utf-8")
APP = (ROOT / "website" / "application.py").read_text(encoding="utf-8")


def test_mysql_schema_is_non_destructive_and_idempotent():
    assert "DROP TABLE" not in SCHEMA.upper()
    assert "CREATE TABLE IF NOT EXISTS" in SCHEMA.upper()
    assert "CREATE DATABASE IF NOT EXISTS AHAM" in SCHEMA.upper()


def test_stock_schema_has_no_artificial_ten_unit_cap():
    assert "stock_qty BIGINT NOT NULL DEFAULT 0 CHECK(stock_qty >= 0)" in SCHEMA
    assert "BETWEEN 0 AND 10" not in SCHEMA.upper()
    assert "stock_qty) + NEW.stock_qty > 10" not in SCHEMA


def test_application_uses_mysql_driver_and_has_no_sqlite_connection():
    assert "import pymysql" in APP
    assert "pymysql.connect(" in APP
    assert "sqlite3.connect(" not in APP


@pytest.mark.skipif(os.getenv("AHAM_TEST_MYSQL") != "1", reason="Set AHAM_TEST_MYSQL=1 to run against a dedicated local MySQL test server")
def test_mysql_accepts_fifty_units_for_a_product_variant():
    pymysql = pytest.importorskip("pymysql")
    import sys
    sys.path.insert(0, str(ROOT / "website"))
    import application as app
    app.init_db()
    db = app.connect_db()
    sku = "TEST-STOCK-50-" + __import__("secrets").token_hex(4).upper()
    try:
        product = db.execute("SELECT product_id FROM products ORDER BY product_id LIMIT 1").fetchone()
        assert product is not None
        db.execute("INSERT INTO product_variants(product_id,size,color,sku,stock_qty) VALUES (?,?,?,?,?)",
                   (product["product_id"], "TEST50", sku, sku, 50))
        row = db.execute("SELECT stock_qty FROM product_variants WHERE sku=?", (sku,)).fetchone()
        assert int(row["stock_qty"]) == 50
        db.execute("DELETE FROM product_variants WHERE sku=?", (sku,))
    finally:
        db.close()
