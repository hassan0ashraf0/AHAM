PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
    user_id INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name TEXT NOT NULL CHECK(length(trim(full_name)) >= 2),
    email TEXT NOT NULL COLLATE NOCASE UNIQUE,
    phone TEXT,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'customer' CHECK(role IN ('customer','admin')),
    address TEXT,
    city TEXT,
    preferred_language TEXT NOT NULL DEFAULT 'en' CHECK(preferred_language IN ('en','ar')),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK(is_active IN (0,1)),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS web_sessions (
    session_key TEXT PRIMARY KEY,
    user_id INTEGER REFERENCES users(user_id) ON DELETE CASCADE,
    csrf_token TEXT NOT NULL,
    language TEXT NOT NULL DEFAULT 'en' CHECK(language IN ('en','ar')),
    expires_at TEXT NOT NULL,
    revoked_at TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_seen_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS ix_web_sessions_user ON web_sessions(user_id);

CREATE TABLE IF NOT EXISTS brands (
    brand_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL COLLATE NOCASE UNIQUE,
    website_url TEXT
);

CREATE TABLE IF NOT EXISTS categories (
    category_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name_en TEXT NOT NULL UNIQUE,
    name_ar TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS subcategories (
    subcategory_id INTEGER PRIMARY KEY AUTOINCREMENT,
    category_id INTEGER NOT NULL REFERENCES categories(category_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    name_en TEXT NOT NULL,
    name_ar TEXT NOT NULL,
    UNIQUE(category_id, name_en)
);

CREATE TABLE IF NOT EXISTS suppliers (
    supplier_id INTEGER PRIMARY KEY AUTOINCREMENT,
    supplier_name TEXT NOT NULL,
    contact_name TEXT,
    email TEXT,
    phone TEXT,
    address TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS products (
    product_id INTEGER PRIMARY KEY AUTOINCREMENT,
    sku TEXT NOT NULL UNIQUE,
    name_en TEXT NOT NULL,
    name_ar TEXT NOT NULL,
    description_en TEXT NOT NULL DEFAULT '',
    description_ar TEXT NOT NULL DEFAULT '',
    brand_id INTEGER REFERENCES brands(brand_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    category_id INTEGER NOT NULL REFERENCES categories(category_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    subcategory_id INTEGER NOT NULL REFERENCES subcategories(subcategory_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    team_name TEXT,
    price_piasters INTEGER NOT NULL CHECK(price_piasters > 0),
    compare_at_piasters INTEGER CHECK(compare_at_piasters IS NULL OR compare_at_piasters >= price_piasters),
    price_basis TEXT NOT NULL DEFAULT 'demonstration' CHECK(price_basis IN ('demonstration','verified')),
    price_source_url TEXT,
    supplier_id INTEGER REFERENCES suppliers(supplier_id) ON UPDATE CASCADE ON DELETE SET NULL,
    is_active INTEGER NOT NULL DEFAULT 1 CHECK(is_active IN (0,1)),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS product_variants (
    variant_id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id INTEGER NOT NULL REFERENCES products(product_id) ON UPDATE CASCADE ON DELETE CASCADE,
    size TEXT NOT NULL DEFAULT 'One Size',
    color TEXT NOT NULL DEFAULT 'Default',
    sku TEXT NOT NULL UNIQUE,
    stock_qty INTEGER NOT NULL DEFAULT 0 CHECK(typeof(stock_qty) = 'integer' AND stock_qty BETWEEN 0 AND 10),
    UNIQUE(product_id, size, color)
);

CREATE TABLE IF NOT EXISTS product_images (
    image_id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id INTEGER NOT NULL REFERENCES products(product_id) ON UPDATE CASCADE ON DELETE CASCADE,
    image_url TEXT NOT NULL,
    alt_text TEXT NOT NULL DEFAULT '',
    source_page TEXT,
    is_primary INTEGER NOT NULL DEFAULT 0 CHECK(is_primary IN (0,1)),
    sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS cart_items (
    cart_item_id INTEGER PRIMARY KEY AUTOINCREMENT,
    session_key TEXT NOT NULL,
    user_id INTEGER REFERENCES users(user_id) ON DELETE CASCADE,
    variant_id INTEGER NOT NULL REFERENCES product_variants(variant_id) ON DELETE CASCADE,
    quantity INTEGER NOT NULL CHECK(quantity BETWEEN 1 AND 10),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE UNIQUE INDEX IF NOT EXISTS ux_cart_guest_variant ON cart_items(session_key, variant_id) WHERE user_id IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS ux_cart_user_variant ON cart_items(user_id, variant_id) WHERE user_id IS NOT NULL;

CREATE TABLE IF NOT EXISTS promo_codes (
    promo_code_id INTEGER PRIMARY KEY AUTOINCREMENT,
    code TEXT NOT NULL COLLATE NOCASE UNIQUE,
    discount_type TEXT NOT NULL CHECK(discount_type IN ('percentage','fixed')),
    discount_value INTEGER NOT NULL CHECK(discount_value > 0),
    minimum_order_piasters INTEGER NOT NULL DEFAULT 0 CHECK(minimum_order_piasters >= 0),
    starts_at TEXT,
    expires_at TEXT,
    usage_limit INTEGER CHECK(usage_limit IS NULL OR usage_limit > 0),
    used_count INTEGER NOT NULL DEFAULT 0 CHECK(used_count >= 0),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK(is_active IN (0,1)),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK(discount_type <> 'percentage' OR discount_value <= 100)
);

CREATE TABLE IF NOT EXISTS orders (
    order_id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_number TEXT NOT NULL UNIQUE,
    user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE RESTRICT,
    customer_name TEXT NOT NULL,
    customer_email TEXT NOT NULL,
    customer_phone TEXT NOT NULL,
    shipping_address TEXT NOT NULL,
    shipping_city TEXT NOT NULL,
    subtotal_piasters INTEGER NOT NULL CHECK(subtotal_piasters >= 0),
    discount_piasters INTEGER NOT NULL DEFAULT 0 CHECK(discount_piasters >= 0),
    total_piasters INTEGER NOT NULL CHECK(total_piasters >= 0),
    promo_code_id INTEGER REFERENCES promo_codes(promo_code_id) ON DELETE SET NULL,
    status TEXT NOT NULL DEFAULT 'processing' CHECK(status IN ('processing','confirmed','shipped','delivered','cancelled')),
    payment_method TEXT NOT NULL CHECK(payment_method IN ('cash_on_delivery','simulated_card')),
    payment_status TEXT NOT NULL DEFAULT 'pending' CHECK(payment_status IN ('pending','paid','failed','refunded')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK(total_piasters = subtotal_piasters - discount_piasters)
);

CREATE TABLE IF NOT EXISTS order_items (
    order_item_id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(product_id) ON DELETE RESTRICT,
    variant_id INTEGER NOT NULL REFERENCES product_variants(variant_id) ON DELETE RESTRICT,
    product_name_snapshot TEXT NOT NULL,
    variant_snapshot TEXT NOT NULL,
    quantity INTEGER NOT NULL CHECK(quantity > 0),
    unit_price_piasters INTEGER NOT NULL CHECK(unit_price_piasters > 0),
    line_total_piasters INTEGER NOT NULL CHECK(line_total_piasters = quantity * unit_price_piasters)
);

CREATE TABLE IF NOT EXISTS promo_redemptions (
    redemption_id INTEGER PRIMARY KEY AUTOINCREMENT,
    promo_code_id INTEGER NOT NULL REFERENCES promo_codes(promo_code_id) ON DELETE RESTRICT,
    user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE RESTRICT,
    order_id INTEGER NOT NULL UNIQUE REFERENCES orders(order_id) ON DELETE CASCADE,
    redeemed_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS supplier_orders (
    supplier_order_id INTEGER PRIMARY KEY AUTOINCREMENT,
    supplier_order_number TEXT NOT NULL UNIQUE,
    supplier_id INTEGER NOT NULL REFERENCES suppliers(supplier_id) ON DELETE RESTRICT,
    status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','received','cancelled')),
    notes TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    received_at TEXT
);

CREATE TABLE IF NOT EXISTS supplier_order_items (
    supplier_order_item_id INTEGER PRIMARY KEY AUTOINCREMENT,
    supplier_order_id INTEGER NOT NULL REFERENCES supplier_orders(supplier_order_id) ON DELETE CASCADE,
    variant_id INTEGER NOT NULL REFERENCES product_variants(variant_id) ON DELETE RESTRICT,
    quantity_ordered INTEGER NOT NULL CHECK(quantity_ordered > 0),
    unit_cost_piasters INTEGER NOT NULL DEFAULT 0 CHECK(unit_cost_piasters >= 0),
    UNIQUE(supplier_order_id, variant_id)
);

CREATE TABLE IF NOT EXISTS stock_movements (
    stock_movement_id INTEGER PRIMARY KEY AUTOINCREMENT,
    variant_id INTEGER NOT NULL REFERENCES product_variants(variant_id) ON DELETE RESTRICT,
    movement_type TEXT NOT NULL CHECK(movement_type IN ('sale','supplier_receipt','admin_adjustment','return')),
    quantity_change INTEGER NOT NULL CHECK(quantity_change <> 0),
    reference_type TEXT,
    reference_id INTEGER,
    note TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS contact_messages (
    message_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    subject TEXT NOT NULL,
    message TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS ix_products_category ON products(category_id, subcategory_id, is_active);
CREATE INDEX IF NOT EXISTS ix_products_brand ON products(brand_id);
CREATE INDEX IF NOT EXISTS ix_products_created ON products(created_at DESC);
CREATE INDEX IF NOT EXISTS ix_variants_product ON product_variants(product_id);
CREATE INDEX IF NOT EXISTS ix_orders_user ON orders(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS ix_orders_status ON orders(status, payment_status);
CREATE INDEX IF NOT EXISTS ix_order_items_product ON order_items(product_id);
CREATE INDEX IF NOT EXISTS ix_supplier_orders_status ON supplier_orders(status);
CREATE INDEX IF NOT EXISTS ix_stock_movements_variant ON stock_movements(variant_id, created_at DESC);

-- Aggregate inventory limit: sum of all size/color variants for one product may never exceed 10.
CREATE TRIGGER IF NOT EXISTS trg_variant_stock_limit_insert
BEFORE INSERT ON product_variants
BEGIN
    SELECT CASE WHEN
        (SELECT COALESCE(SUM(stock_qty),0) FROM product_variants WHERE product_id = NEW.product_id) + NEW.stock_qty > 10
    THEN RAISE(ABORT, 'Product stock limit is 10 units across all variants') END;
END;

CREATE TRIGGER IF NOT EXISTS trg_variant_stock_limit_update
BEFORE UPDATE OF stock_qty, product_id ON product_variants
BEGIN
    SELECT CASE WHEN
        (SELECT COALESCE(SUM(stock_qty),0) FROM product_variants WHERE product_id = NEW.product_id AND variant_id <> OLD.variant_id) + NEW.stock_qty > 10
    THEN RAISE(ABORT, 'Product stock limit is 10 units across all variants') END;
END;


CREATE TRIGGER IF NOT EXISTS trg_product_subcategory_insert
BEFORE INSERT ON products
BEGIN
    SELECT CASE WHEN (SELECT category_id FROM subcategories WHERE subcategory_id=NEW.subcategory_id) IS NOT NEW.category_id
        THEN RAISE(ABORT, 'Product category must match its subcategory parent') END;
END;

CREATE TRIGGER IF NOT EXISTS trg_product_subcategory_update
BEFORE UPDATE OF category_id, subcategory_id ON products
BEGIN
    SELECT CASE WHEN (SELECT category_id FROM subcategories WHERE subcategory_id=NEW.subcategory_id) IS NOT NEW.category_id
        THEN RAISE(ABORT, 'Product category must match its subcategory parent') END;
END;

CREATE TRIGGER IF NOT EXISTS trg_subcategory_parent_update
BEFORE UPDATE OF category_id ON subcategories
WHEN EXISTS (SELECT 1 FROM products WHERE subcategory_id=OLD.subcategory_id AND category_id<>NEW.category_id)
BEGIN
    SELECT RAISE(ABORT, 'Cannot move a subcategory while products reference it');
END;

CREATE TRIGGER IF NOT EXISTS trg_promo_usage_limit
BEFORE UPDATE OF used_count ON promo_codes
WHEN NEW.usage_limit IS NOT NULL AND NEW.used_count > NEW.usage_limit
BEGIN
    SELECT RAISE(ABORT, 'Promo code usage limit exceeded');
END;

CREATE TRIGGER IF NOT EXISTS trg_order_total_integrity
BEFORE INSERT ON orders
BEGIN
    SELECT CASE WHEN NEW.discount_piasters > NEW.subtotal_piasters
        THEN RAISE(ABORT, 'Discount cannot exceed subtotal') END;
END;

-- AHAM: enforce whole quantities on existing databases as well as new ones.
CREATE TRIGGER IF NOT EXISTS trg_variant_integer_insert
BEFORE INSERT ON product_variants
WHEN typeof(NEW.stock_qty) <> 'integer'
BEGIN SELECT RAISE(ABORT, 'Stock Quantity must be a whole number'); END;
CREATE TRIGGER IF NOT EXISTS trg_variant_integer_update
BEFORE UPDATE OF stock_qty ON product_variants
WHEN typeof(NEW.stock_qty) <> 'integer'
BEGIN SELECT RAISE(ABORT, 'Stock Quantity must be a whole number'); END;
CREATE TABLE IF NOT EXISTS schema_migrations (
    migration_key TEXT PRIMARY KEY,
    applied_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
