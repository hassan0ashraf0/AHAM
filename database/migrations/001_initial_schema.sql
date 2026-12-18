-- AHAM MySQL 8.0+ schema.
-- Database name is configured by DB_NAME (default: aham).
-- Run once in MySQL Workbench. Stock and cart quantities have no artificial upper limit; values must be non-negative/positive.
CREATE DATABASE IF NOT EXISTS aham CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE aham;

CREATE TABLE IF NOT EXISTS users (
    user_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    full_name TEXT NOT NULL CHECK(length(trim(full_name)) >= 2),
    email VARCHAR(255) NOT NULL UNIQUE,
    phone TEXT,
    password_hash TEXT NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'customer' CHECK(role IN ('customer','admin')),
    address TEXT,
    city TEXT,
    preferred_language VARCHAR(5) NOT NULL DEFAULT 'en' CHECK(preferred_language IN ('en','ar')),
    is_active BIGINT NOT NULL DEFAULT 1 CHECK(is_active IN (0,1)),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS web_sessions (
    session_key VARCHAR(128) PRIMARY KEY,
    user_id BIGINT,
    csrf_token TEXT NOT NULL,
    language VARCHAR(5) NOT NULL DEFAULT 'en' CHECK(language IN ('en','ar')),
    expires_at TEXT NOT NULL,
    revoked_at TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_seen_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_web_sessions_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);
CREATE INDEX ix_web_sessions_user ON web_sessions(user_id);

CREATE TABLE IF NOT EXISTS brands (
    brand_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    website_url TEXT
);

CREATE TABLE IF NOT EXISTS categories (
    category_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name_en VARCHAR(120) NOT NULL UNIQUE,
    name_ar VARCHAR(120) NOT NULL
);

CREATE TABLE IF NOT EXISTS subcategories (
    subcategory_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    category_id BIGINT NOT NULL,
    name_en VARCHAR(120) NOT NULL,
    name_ar VARCHAR(120) NOT NULL,
    UNIQUE(category_id, name_en),
    CONSTRAINT fk_subcategories_category FOREIGN KEY (category_id) REFERENCES categories(category_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS suppliers (
    supplier_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    supplier_name TEXT NOT NULL,
    contact_name TEXT,
    email TEXT,
    phone TEXT,
    address TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS products (
    product_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(100) NOT NULL UNIQUE,
    name_en TEXT NOT NULL,
    name_ar VARCHAR(120) NOT NULL,
    description_en VARCHAR(2000) NOT NULL DEFAULT '',
    description_ar VARCHAR(2000) NOT NULL DEFAULT '',
    brand_id BIGINT,
    category_id BIGINT NOT NULL,
    subcategory_id BIGINT NOT NULL,
    team_name TEXT,
    price_piasters BIGINT NOT NULL CHECK(price_piasters > 0),
    compare_at_piasters BIGINT,
    price_basis VARCHAR(20) NOT NULL DEFAULT 'demonstration' CHECK(price_basis IN ('demonstration','verified')),
    price_source_url TEXT,
    supplier_id BIGINT NULL,
    is_active BIGINT NOT NULL DEFAULT 1 CHECK(is_active IN (0,1)),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (compare_at_piasters IS NULL OR compare_at_piasters >= price_piasters),
    CONSTRAINT fk_products_brand FOREIGN KEY (brand_id) REFERENCES brands(brand_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(category_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_products_subcategory FOREIGN KEY (subcategory_id) REFERENCES subcategories(subcategory_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_products_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS product_variants (
    variant_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT NOT NULL,
    size VARCHAR(30) NOT NULL DEFAULT 'One Size',
    color VARCHAR(60) NOT NULL DEFAULT 'Default',
    sku VARCHAR(100) NOT NULL UNIQUE,
    stock_qty BIGINT NOT NULL DEFAULT 0 CHECK(stock_qty >= 0),
    UNIQUE(product_id, size, color),
    CONSTRAINT fk_variants_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS product_images (
    image_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT NOT NULL,
    image_url TEXT NOT NULL,
    alt_text VARCHAR(500) NOT NULL DEFAULT '',
    source_page TEXT,
    is_primary BIGINT NOT NULL DEFAULT 0 CHECK(is_primary IN (0,1)),
    sort_order BIGINT NOT NULL DEFAULT 0,
    CONSTRAINT fk_images_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS cart_items (
    cart_item_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    session_key VARCHAR(128) NOT NULL,
    user_id BIGINT,
    variant_id BIGINT NOT NULL,
    quantity BIGINT NOT NULL CHECK(quantity >= 1),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_cart_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_cart_variant FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE CASCADE
);
CREATE UNIQUE INDEX ux_cart_guest_variant ON cart_items(session_key, variant_id);
CREATE UNIQUE INDEX ux_cart_user_variant ON cart_items(user_id, variant_id);
CREATE TABLE IF NOT EXISTS promo_codes (
    promo_code_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(255) NOT NULL UNIQUE,
    discount_type VARCHAR(20) NOT NULL CHECK(discount_type IN ('percentage','fixed')),
    discount_value BIGINT NOT NULL CHECK(discount_value > 0),
    minimum_order_piasters BIGINT NOT NULL DEFAULT 0 CHECK(minimum_order_piasters >= 0),
    starts_at TEXT,
    expires_at TEXT,
    usage_limit BIGINT CHECK(usage_limit IS NULL OR usage_limit > 0),
    used_count BIGINT NOT NULL DEFAULT 0 CHECK(used_count >= 0),
    is_active BIGINT NOT NULL DEFAULT 1 CHECK(is_active IN (0,1)),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK(discount_type <> 'percentage' OR discount_value <= 100)
);

CREATE TABLE IF NOT EXISTS orders (
    order_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    order_number VARCHAR(100) NOT NULL UNIQUE,
    user_id BIGINT NOT NULL,
    customer_name TEXT NOT NULL,
    customer_email TEXT NOT NULL,
    customer_phone TEXT NOT NULL,
    shipping_address TEXT NOT NULL,
    shipping_city TEXT NOT NULL,
    subtotal_piasters BIGINT NOT NULL CHECK(subtotal_piasters >= 0),
    discount_piasters BIGINT NOT NULL DEFAULT 0 CHECK(discount_piasters >= 0),
    total_piasters BIGINT NOT NULL CHECK(total_piasters >= 0),
    promo_code_id BIGINT NULL,
    status VARCHAR(40) NOT NULL DEFAULT 'processing' CHECK(status IN ('processing','confirmed','shipped','delivered','cancelled')),
    payment_method VARCHAR(30) NOT NULL CHECK(payment_method IN ('cash_on_delivery','simulated_card')),
    payment_status VARCHAR(40) NOT NULL DEFAULT 'pending' CHECK(payment_status IN ('pending','paid','failed','refunded')),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK(total_piasters = subtotal_piasters - discount_piasters),
    CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE RESTRICT,
    CONSTRAINT fk_orders_promo FOREIGN KEY (promo_code_id) REFERENCES promo_codes(promo_code_id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS order_items (
    order_item_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    variant_id BIGINT NOT NULL,
    product_name_snapshot TEXT NOT NULL,
    variant_snapshot TEXT NOT NULL,
    quantity BIGINT NOT NULL CHECK(quantity > 0),
    unit_price_piasters BIGINT NOT NULL CHECK(unit_price_piasters > 0),
    line_total_piasters BIGINT NOT NULL,
    CHECK (line_total_piasters = quantity * unit_price_piasters),
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT,
    CONSTRAINT fk_order_items_variant FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS promo_redemptions (
    redemption_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    promo_code_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    order_id BIGINT NOT NULL UNIQUE,
    redeemed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_redemptions_promo FOREIGN KEY (promo_code_id) REFERENCES promo_codes(promo_code_id) ON DELETE RESTRICT,
    CONSTRAINT fk_redemptions_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE RESTRICT,
    CONSTRAINT fk_redemptions_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS supplier_orders (
    supplier_order_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    supplier_order_number VARCHAR(100) NOT NULL UNIQUE,
    supplier_id BIGINT NOT NULL,
    status VARCHAR(40) NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','received','cancelled')),
    notes TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    received_at TEXT,
    CONSTRAINT fk_supplier_orders_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS supplier_order_items (
    supplier_order_item_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    supplier_order_id BIGINT NOT NULL,
    variant_id BIGINT NOT NULL,
    quantity_ordered BIGINT NOT NULL CHECK(quantity_ordered > 0),
    unit_cost_piasters BIGINT NOT NULL DEFAULT 0 CHECK(unit_cost_piasters >= 0),
    UNIQUE(supplier_order_id, variant_id),
    CONSTRAINT fk_supplier_items_order FOREIGN KEY (supplier_order_id) REFERENCES supplier_orders(supplier_order_id) ON DELETE CASCADE,
    CONSTRAINT fk_supplier_items_variant FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS stock_movements (
    stock_movement_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    variant_id BIGINT NOT NULL,
    movement_type VARCHAR(30) NOT NULL CHECK(movement_type IN ('sale','supplier_receipt','admin_adjustment','return')),
    quantity_change BIGINT NOT NULL CHECK(quantity_change <> 0),
    reference_type TEXT,
    reference_id BIGINT,
    note TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_stock_movements_variant FOREIGN KEY (variant_id) REFERENCES product_variants(variant_id) ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS contact_messages (
    message_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    subject TEXT NOT NULL,
    message TEXT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX ix_products_category ON products(category_id, subcategory_id, is_active);
CREATE INDEX ix_products_brand ON products(brand_id);
CREATE INDEX ix_products_created ON products(created_at DESC);
CREATE INDEX ix_variants_product ON product_variants(product_id);
CREATE INDEX ix_orders_user ON orders(user_id, created_at DESC);
CREATE INDEX ix_orders_status ON orders(status, payment_status);
CREATE INDEX ix_order_items_product ON order_items(product_id);
CREATE INDEX ix_supplier_orders_status ON supplier_orders(status);
CREATE INDEX ix_stock_movements_variant ON stock_movements(variant_id, created_at DESC);

CREATE TABLE IF NOT EXISTS schema_migrations (
    migration_key VARCHAR(128) PRIMARY KEY,
    applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
