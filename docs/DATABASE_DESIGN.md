# Database design and normalization

## 1. Scope

The schema implements the supplied E-Commerce Order Processing System requirements and the AHAM extensions. It supports customer/admin accounts, a bilingual product catalog, variant stock, carts, checkout, promotions, suppliers, stock movements and reporting.

## 2. Main tables

| Table | Purpose | Important keys / rules |
|---|---|---|
| `users` | Customer and admin identities | `user_id` PK; unique case-insensitive email; role CHECK; password hash only |
| `web_sessions` | Revocable signed-session registry | session key PK; user FK; expiry and revocation fields |
| `brands` | Nike, Adidas, Puma and future brands | unique name |
| `categories` | Five main store categories | unique English name; bilingual labels |
| `subcategories` | Eleven product subcategories | category FK; unique category/name pair |
| `suppliers` | Supplier contact directory | supplier PK |
| `products` | Catalog-level product identity and pricing | unique SKU; category/subcategory/brand/supplier FKs; positive price; price basis and price-source URL |
| `product_variants` | Size/colour SKU and on-hand stock | unique variant SKU and product/size/colour; stock 0–10; aggregate product cap trigger |
| `product_images` | Primary and gallery image references | product FK; image URL and source attribution; primary flag |
| `cart_items` | Guest and authenticated cart lines | variant FK; quantity 1–10; partial unique indexes for guest/user carts |
| `promo_codes` | Percentage/fixed discounts | unique code; discount CHECK; optional expiry/usage limits |
| `orders` | Checkout header and shipping/payment snapshots | user/promo FKs; non-negative totals; total = subtotal − discount |
| `order_items` | Purchased product/variant snapshots | order/product/variant FKs; positive quantity and unit price; line total check |
| `promo_redemptions` | Audit of promo use | promo/user/order FKs; one redemption record per order |
| `supplier_orders` | Supplier purchase-order header | supplier FK; pending/received/cancelled status |
| `supplier_order_items` | Requested variant replenishment | supplier order and variant FKs; positive quantity |
| `stock_movements` | Inventory audit trail | variant FK; movement type; non-zero signed quantity |
| `contact_messages` | Customer contact form submissions | generated message PK |

## 3. Normalization to 3NF

### First Normal Form (1NF)

- Each column stores one value; multi-valued size/colour combinations are not stored as comma-separated lists.
- Product sizes and colours are represented as separate `product_variants` rows.
- Product images are stored as separate `product_images` rows rather than repeating image columns in `products`.
- Order lines and supplier-order lines are separate rows in their respective child tables.

### Second Normal Form (2NF)

- Every table uses a single-column surrogate primary key, so non-key attributes depend on the whole primary key.
- Natural uniqueness is still enforced where meaningful: email, brand name, category name, product SKU, variant SKU, `(product_id,size,color)`, promo code and order number.
- Many-to-one relationships are represented through foreign keys rather than repeating parent attributes in child rows.

### Third Normal Form (3NF)

- Brand attributes live in `brands`; category labels live in `categories`; subcategory labels live in `subcategories`; supplier contact details live in `suppliers`.
- Products store only foreign keys to brand, category, subcategory and supplier. They do not duplicate brand website, category name or supplier contact information.
- Variant stock is stored once per variant. Product-level aggregate stock is calculated from variants, not stored as a second writable value.
- Promo-code definitions are separated from individual redemptions.
- Customer identity is stored in `users`; orders contain delivery/contact snapshots needed to preserve the details used for that transaction.

`order_items.product_name_snapshot`, `variant_snapshot` and `unit_price_piasters` are deliberate historical snapshots. They preserve what the customer purchased if the catalog name, variant description or current price changes later. They are not used as the authoritative current catalog data.

## 4. Integrity rules

### Product stock cap

`product_variants.stock_qty` has a column CHECK of 0–10. Two triggers (`trg_variant_stock_limit_insert` and `trg_variant_stock_limit_update`) calculate the sum of all variants for the affected product and abort if it would exceed 10. This makes the aggregate rule independent of frontend validation.

### Other constraints

- Foreign keys protect all catalog, order, supplier and user relationships. A database trigger also ensures each product category matches the parent category of its subcategory, and prevents moving a subcategory that is already referenced by products.
- Email, SKU, order number and promo code uniqueness are database-enforced.
- Product price and order-item unit price must be positive.
- Quantities cannot be zero/negative; stock cannot be negative.
- Promo percentage must be 1–100; fixed discounts must be positive.
- Order totals cannot be negative and must equal subtotal less discount.
- Line totals must equal quantity × unit price.
- Promo usage cannot exceed the configured usage limit.

## 5. Transaction design

### Checkout

1. Start `BEGIN IMMEDIATE` so another writer cannot concurrently reserve the same SQLite stock before this transaction completes.
2. Reload cart rows and current stock inside the transaction.
3. Validate product active state, quantity, promo dates, minimum order and usage limit.
4. Insert order header and order-item snapshots.
5. Deduct each variant stock quantity; stock triggers validate the result.
6. Insert stock movement records.
7. Increment promo usage and insert a redemption record.
8. Clear the customer's cart.
9. `COMMIT`; any exception triggers `ROLLBACK`.

### Supplier receipt

1. Start `BEGIN IMMEDIATE`.
2. Confirm the purchase order is pending.
3. Check the aggregate stock capacity for every line before updating any line.
4. If any line would exceed 10 units, reject the entire receipt and roll back.
5. Otherwise increment variant stock, record movements, mark the supplier order received and commit.

## 6. Indexing

Indexes support category/subcategory catalog filters, brand filters, newest-product ordering, variant lookup, customer order history, order status reporting, product sales aggregation, pending supplier orders and stock movement history.
