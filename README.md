# AHAM — Full-Stack Sports E-Commerce

A locally runnable sports e-commerce application built with Python WSGI, Jinja2, MySQL, HTML, CSS and JavaScript. It covers the database project requirements (A1–A5, C1–C5, D1–D3) and extends them with sports-specific catalog features, bilingual UI, editable stock quantities, product image management and supplier workflows.

> **Important:** This is a development/demo store. Product inventory, sample orders and demonstration prices are not live retail data. Card checkout is simulated; no card number is collected or stored.

## 1. Technology

- **Backend:** Python 3.10+ using the standard-library WSGI server.
- **Templates:** Jinja2.
- **Database:** MySQL 8.0+ with foreign keys, CHECK constraints, indexes and explicit transactions.
- **Frontend:** HTML5, CSS3, JavaScript; responsive custom UI.
- **Charts/reports:** database-backed tables and CSS bar visualizations.
- **Tests:** pytest.

MySQL 8.0+ is the application database. The schema is relational, uses foreign keys and CHECK constraints, and the application uses explicit transactions with row-level locking for checkout and stock receiving.

## 2. Run locally

### Requirements

- Python 3.10 or newer.
- Internet access is optional for the seeded product images and hero (all are local). Google Fonts and custom remote image URLs may require connectivity.

### Windows PowerShell

```powershell
cd AHAM
py -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
```

Open `.env` and replace `DB_PASSWORD` with your actual MySQL root password (the password you enter in MySQL Workbench); do not leave `replace-with-your-mysql-password`. Also replace `SECRET_KEY` with a long random secret. Then run:

```powershell
python website\run.py
```

### macOS / Linux

```bash
cd AHAM
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
# Edit .env and set a long random SECRET_KEY.
python website/run.py
```

Open **http://127.0.0.1:5000**.

On first launch the application connects to MySQL, creates the configured database and applies the schema. Sample seed data is loaded only when the MySQL products table is empty. Existing SQLite data can be copied with `database/migrate_sqlite_to_mysql.py`; the original SQLite file is not modified.

## 3. Demo accounts

| Role | Email | Password |
|---|---|---|
| Admin | `admin@sportsstore.local` | `Admin@123` |
| Customer | `customer@sportsstore.local` | `Customer@123` |

These are local demonstration credentials only. Change the admin password from **Account → Change password** before using a shared or hosted environment. Never deploy with the example `SECRET_KEY`.

## 4. Main features

### Customer storefront

- Home page with featured, newest and best-selling products.
- Catalog with combined search, category, subcategory, brand, price, size, colour, availability and sort filters.
- Product detail pages with image gallery, sizes, colours, stock and add-to-cart.
- Guest cart and account-linked cart; guest cart is merged after login.
- Registration, login, logout, profile editing and password changes.
- Checkout with cash-on-delivery or a clearly labelled simulated-card option.
- Promo-code validation and customer order history.
- Arabic/English switcher; `lang`, `dir`, translated UI labels and bilingual product names/descriptions.

### Admin

- Product add/edit/deactivate.
- Product image URL, main-image upload/preview, multiple gallery-image uploads, additional gallery URLs and gallery clearing.
- Product variants by size and colour, with editable Stock Quantity fields, integer validation and automatic out-of-stock status.
- Category, subcategory and brand creation/renaming.
- Supplier directory add/edit, purchase orders, stock receiving and movement audit trail.
- Promo-code create/edit and activation/deactivation.
- Dashboard, low-stock watch and reports for paid sales, top customers, best sellers, pending supplier orders and promo usage.

### Mandatory stock rule

Administrators can set any non-negative whole-number stock quantity for each size/colour variant. There is no artificial 10-unit cap. Checkout and supplier receiving validate availability and update stock transactionally.

## 5. Database files

- `database_DDL.sql` — copy of the MySQL schema at repository root.
- `database_DML.sql` — copy of sample data at repository root.
- `database/mysql_schema.sql` — canonical MySQL schema.
- `database/mysql_seed.sql` — canonical MySQL sample data including the supplied catalog.
- `database/migrate_sqlite_to_mysql.py` — one-time row-preserving SQLite-to-MySQL data migration utility.
- `docs/ERD.md` — Mermaid ER diagram.
- `docs/DATABASE_DESIGN.md` — entities, relationships and 3NF explanation.

For an existing SQLite installation, stop the server and use `database/migrate_sqlite_to_mysql.py` to copy its records into an empty MySQL database. The original `website/sports_store.db` is kept unchanged as a backup. The `.sqlite_reference.sql` files are historical copies only; execute the active `.sql` files without that suffix.

## 6. Tests

Install dependencies and run:

```bash
pytest -q
```

The test suite and MySQL connection should be run against a configured MySQL 8.0 instance. See `MYSQL_SETUP.md` for setup and data migration instructions.

## 7. Product images and prices

- Each of the 35 seeded products has a distinct, locally bundled 1000 × 1000 WebP photo and a source-page attribution in `product_images`. Products with verified prices also store a separate `price_source_url` so image attribution and price evidence are not conflated.
- Club jerseys are seeded with 2026/27 listings where a current listing was found; Zamalek is labelled **2026 Home Jersey** because that is the year stated by the cited product listing.
- Only prices marked `verified` were copied from current official Egypt-store listings during research. All other EGP prices are explicitly marked `demonstration`.
- All seeded product photos are downloaded, inspected and stored locally under `website/static/uploads/products/`. The source register preserves the original image and product page links. Custom external URLs still have a fallback. Confirm image permissions before using any retail/brand photograph commercially.
- Do not interpret seeded quantities as live supplier or retailer stock.

See `docs/PRODUCT_IMAGE_SOURCES.md` for the source register and `docs/IMPLEMENTATION_STATUS.md` for verified and outstanding work.

## 8. Project layout

```text
AHAM/
├── README.md
├── report.pdf
├── report.md
├── .env.example
├── .gitignore
├── requirements.txt
├── database_DDL.sql
├── database_DML.sql
├── database/
│   ├── database_DDL.sql
│   └── database_DML.sql
├── docs/
│   ├── ERD.md
│   ├── DATABASE_DESIGN.md
│   ├── PRODUCT_IMAGE_SOURCES.md
│   ├── TESTING.md
│   ├── SECURITY.md
│   ├── ROUTES.md
│   └── IMPLEMENTATION_STATUS.md
├── tests/
│   └── test_app.py
└── website/
    ├── application.py
    ├── run.py
    ├── sports_store.db       # generated on first run
    ├── templates/
    └── static/
        ├── css/
        ├── js/
        └── uploads/products/
```

## 9. Limitations before production

1. Payment is simulated; integrate a PCI-compliant payment provider before accepting real payments.
2. Seeded product photographs are bundled locally for the demonstration. Confirm rights to publish retailer and brand assets in production.
3. Shipping fees, tax rules, email notifications, password-reset email and production deployment/HTTPS are not integrated.
4. Supplier delivery currently receives the complete purchase order; partial receiving is not implemented.
5. The local WSGI server is for development. Deploy behind a production WSGI server and HTTPS reverse proxy for public use.

## 10. Publish to GitHub

The folder is initialized as a local Git repository. To publish it, create an empty repository on GitHub, then run:

```bash
git remote add origin https://github.com/<your-account>/<your-repository>.git
git branch -M main
git push -u origin main
```

No remote repository has been created or pushed from this environment.
\n\n## MySQL setup\nSee [MYSQL_SETUP.md](MYSQL_SETUP.md) for database creation, sample data import, environment configuration and startup instructions.\n