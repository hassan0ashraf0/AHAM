# AHAM — Entity Relationship Diagram

```mermaid
erDiagram
    USERS ||--o{ ORDERS : places
    USERS ||--o{ CART_ITEMS : owns
    USERS ||--o{ PROMO_REDEMPTIONS : redeems
    USERS ||--o{ WEB_SESSIONS : authenticates

    CATEGORIES ||--o{ SUBCATEGORIES : contains
    CATEGORIES ||--o{ PRODUCTS : classifies
    SUBCATEGORIES ||--o{ PRODUCTS : groups
    BRANDS ||--o{ PRODUCTS : brands
    SUPPLIERS ||--o{ PRODUCTS : supplies
    SUPPLIERS ||--o{ SUPPLIER_ORDERS : receives_from

    PRODUCTS ||--o{ PRODUCT_VARIANTS : has
    PRODUCTS ||--o{ PRODUCT_IMAGES : displays
    PRODUCTS ||--o{ ORDER_ITEMS : sold_as
    PRODUCT_VARIANTS ||--o{ CART_ITEMS : selected_as
    PRODUCT_VARIANTS ||--o{ ORDER_ITEMS : purchased_as
    PRODUCT_VARIANTS ||--o{ SUPPLIER_ORDER_ITEMS : replenished_as
    PRODUCT_VARIANTS ||--o{ STOCK_MOVEMENTS : changes

    ORDERS ||--|{ ORDER_ITEMS : contains
    ORDERS ||--o| PROMO_REDEMPTIONS : may_use
    PROMO_CODES ||--o{ ORDERS : discounts
    PROMO_CODES ||--o{ PROMO_REDEMPTIONS : redeemed_in

    SUPPLIER_ORDERS ||--|{ SUPPLIER_ORDER_ITEMS : contains

    USERS {
        int user_id PK
        string full_name
        string email UK
        string phone
        string password_hash
        string role
        string address
        string city
        string preferred_language
    }
    CATEGORIES {
        int category_id PK
        string name_en UK
        string name_ar
    }
    SUBCATEGORIES {
        int subcategory_id PK
        int category_id FK
        string name_en
        string name_ar
    }
    BRANDS {
        int brand_id PK
        string name UK
        string website_url
    }
    SUPPLIERS {
        int supplier_id PK
        string supplier_name
        string contact_name
        string email
        string phone
    }
    PRODUCTS {
        int product_id PK
        string sku UK
        string name_en
        string name_ar
        int brand_id FK
        int category_id FK
        int subcategory_id FK
        int supplier_id FK
        int price_piasters
        string price_basis
        string price_source_url
    }
    PRODUCT_VARIANTS {
        int variant_id PK
        int product_id FK
        string size
        string color
        string sku UK
        int stock_qty
    }
    PRODUCT_IMAGES {
        int image_id PK
        int product_id FK
        string image_url
        string source_page
        bool is_primary
    }
    CART_ITEMS {
        int cart_item_id PK
        string session_key
        int user_id FK
        int variant_id FK
        int quantity
    }
    ORDERS {
        int order_id PK
        string order_number UK
        int user_id FK
        int promo_code_id FK
        int subtotal_piasters
        int discount_piasters
        int total_piasters
        string status
        string payment_status
    }
    ORDER_ITEMS {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int variant_id FK
        string product_name_snapshot
        string variant_snapshot
        int quantity
        int unit_price_piasters
    }
    PROMO_CODES {
        int promo_code_id PK
        string code UK
        string discount_type
        int discount_value
        int usage_limit
        int used_count
    }
    PROMO_REDEMPTIONS {
        int redemption_id PK
        int promo_code_id FK
        int user_id FK
        int order_id FK
    }
    SUPPLIER_ORDERS {
        int supplier_order_id PK
        string supplier_order_number UK
        int supplier_id FK
        string status
    }
    SUPPLIER_ORDER_ITEMS {
        int supplier_order_item_id PK
        int supplier_order_id FK
        int variant_id FK
        int quantity_ordered
        int unit_cost_piasters
    }
    STOCK_MOVEMENTS {
        int stock_movement_id PK
        int variant_id FK
        string movement_type
        int quantity_change
        string reference_type
        int reference_id
    }
    WEB_SESSIONS {
        string session_key PK
        int user_id FK
        string csrf_token
        string language
        string expires_at
        string revoked_at
    }
```

## Relationship notes

- A product belongs to one category and one subcategory, and may be assigned one brand and one default supplier.
- A product has one or more size/colour variants. Stock is held at the variant level, while a database trigger enforces the aggregate 10-unit product limit.
- A product can have multiple images. One is designated primary; the remaining records form its gallery.
- Orders and supplier orders use line-item tables to support multiple products/variants per transaction.
- Order item names, variant labels and unit prices are snapshots so later catalog edits do not rewrite historical purchases.
- Guest carts are keyed by a signed session identifier; after login they are merged into the customer cart.
