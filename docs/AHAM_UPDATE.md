# AHAM website update

This update modifies the original Python WSGI/Jinja2/SQLite codebase. It does not replace it with a new framework or database.

## What changed

- AHAM is used in the header, footer, HTML titles, metadata, About page, login screen, and new generated SKU/order references. Legacy demo account emails and existing order/variant identifiers are unchanged for compatibility.
- All 34 seed products now have relevant, distinct 1000 × 1000 WebP images bundled locally, with original source attribution in the database and source register. The new hero uses an actual athletics photograph.
- Every existing subcategory was expanded: 23 to 34 products, including 13 club jerseys. Added data is bilingual, with demonstration EGP prices and explicit sample inventory by variant.
- The active primary navigation item is calculated on the server from the catalog route, filters, and product category. The mobile navigation scrolls the active item into view.
- The admin can enter stock per size/color in a dedicated Stock Quantity number input, add/remove variant rows, and see their total before saving. Server and SQLite validate non-negative integer stock and the original maximum of ten units across all variants. Existing stock movements, cart and checkout continue to use the same inventory data.

## Catalog expansion

| Subcategory | Previous | AHAM |
|---|---:|---:|
| Lifestyle T-shirts | 1 | 2 |
| Football team jerseys | 12 | 13 |
| Running shoes | 2 | 3 |
| Football shoes | 1 | 2 |
| Sports shorts | 1 | 2 |
| Sports pants | 1 | 2 |
| Sports bags | 1 | 2 |
| Socks | 1 | 2 |
| Footballs | 1 | 2 |
| Boxing gloves | 1 | 2 |
| Goalkeeper gloves | 1 | 2 |
| **Total** | **23** | **34** |

## Database changes

- `product_variants.stock_qty` remains the authoritative inventory column.
- Added whole-number insert/update triggers, plus a stricter column check for new SQLite databases.
- Added `schema_migrations` and `database/aham_catalog_upgrade.sql`.
- The one-time migration adds new product, image, variant and opening-stock movement records; it replaces only known original seeded primary image URLs (and restores missing images for known seed products). Existing inventory, history and custom primary images are preserved.
- Root DDL/DML mirrors remain synchronized with the canonical files under `database/`.

## Existing database upgrade

1. Stop the local server and back up `website/sports_store.db` (including any existing custom uploaded pictures).
2. Replace/update the source files from this archive. Preserve the DB and custom uploads.
3. Run `python website/run.py` from the project root. The migration runs automatically once.

## Main files modified

`website/application.py`, `website/run.py`, `website/templates/*.html`, `website/static/css/style.css`, `website/static/js/app.js`, product photographs in `website/static/uploads/products/`, `website/static/images/aham-hero.webp`, both DDL and DML copies, `database/aham_catalog_upgrade.sql`, `tests/test_app.py`, `README.md`, the report and supporting documentation.

## Validation and boundaries

40 automated tests passed. Chromium desktop and mobile browser smoke tests passed. The original ten-unit total per product is deliberately kept. New prices and quantities are demo data, not verified live availability. Product photography source attribution is included, but commercial image permissions must be confirmed before publishing. Payment and shipping remain the original demonstration implementation.
