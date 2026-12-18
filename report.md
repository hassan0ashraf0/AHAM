# AHAM — Project Report

**Project:** Full-Stack Sports E-Commerce Store  
**Date:** 17 December 2026  
**Technology:** Python WSGI, Jinja2, MySQL 8.0+, HTML, CSS and JavaScript

## 1. Project overview

AHAM is a locally runnable sports e-commerce application for sports clothing, shoes, equipment, accessories, gloves and football team jerseys. The application implements the required E-Commerce Order Processing System business functions and adds bilingual storefront/admin screens, image management, product variants, a strict product-level stock ceiling and supplier workflows.

The supplied PDF requires Admin functions A1–A5, Customer functions C1–C5, database normalization to 3NF, database constraints/triggers and transactions (D1–D3). These requirements are mapped to the implementation and tests in this repository.

## 2. Technology and architecture

- Python 3.10+ WSGI application for HTTP routing and business logic.
- Jinja2 for autoescaped server-side HTML templates.
- MySQL 8.0+ relational database with foreign keys, CHECK constraints, indexes and explicit transactions.
- HTML5, CSS3 and JavaScript for responsive customer and admin interfaces.
- PBKDF2-HMAC-SHA256 password hashing, signed/revocable sessions and CSRF protection.

MySQL is used as the persistent relational database and requires a running MySQL Server. The database is not a static mock: customer accounts, product variants, stock, carts, orders, promotions, supplier orders and reports are stored and queried from SQLite.

## 3. Catalog and business scope

Main categories: T-Shirts, Shoes, Shorts & Pants, Accessories and Gloves. Subcategories cover lifestyle T-shirts, team jerseys, running shoes, football shoes, shorts, pants, bags, socks, footballs, boxing gloves and goalkeeper gloves.

The seeded catalog contains 35 product records: 13 separately identified football team jerseys and 21 products across Nike, Adidas and Puma sports categories. Each record has a distinct local 1000 × 1000 WebP primary photograph and a source-page attribution. Verified prices are distinguished from demonstration prices. All stock is sample inventory, not live supplier availability.

The AHAM update also includes a photographic homepage hero, server-rendered active navigation and a one-time catalog migration for existing databases.

## 4. Database design and 3NF

The schema includes a migration tracking table, and separates users, brands, categories, subcategories, suppliers, products, product variants, product images, cart items, promo codes, orders, order items, promo redemptions, supplier orders, supplier-order items, stock movements and web sessions.

1NF is achieved by storing atomic values and using separate rows for product variants, images and transaction lines. 2NF is supported by single-column primary keys and unique natural constraints. 3NF is achieved by storing brand, category, subcategory and supplier details in their own tables and referencing them from products, rather than duplicating descriptive parent data.

Historical order item name, variant and unit-price snapshots are intentional so catalog edits do not alter previous purchases. See `docs/ERD.md` and `docs/DATABASE_DESIGN.md` for the full model and normalization discussion.

## 5. Stock integrity and transactions

Administrators can set any non-negative whole-number stock quantity for each size/colour variant. No artificial 10-unit cap is applied. MySQL column constraints prevent negative stock quantities.

Checkout starts `BEGIN IMMEDIATE`, reloads and validates the cart, validates the promo code, inserts the order and order items, deducts stock, writes stock movements, increments promo usage and clears the cart. It commits only after every operation succeeds; exceptions roll back the complete transaction.

Supplier receipt uses the same atomic transaction pattern and updates all accepted order lines together.

## 6. Implemented screens

| Screen | Main functionality |
|---|---|
| Home | Hero, category navigation, featured products, new arrivals and team jerseys |
| Catalog | Search, filters, combined sorting and stock status |
| Product detail | Main image, gallery, product description, size/colour selection and stock |
| Cart | Guest/member cart, quantity update, removal and subtotal |
| Checkout | Delivery data, promo code and simulated payment choice |
| Login / Registration | Customer and admin authentication |
| Account | Profile editing and password change |
| Order history / Detail | Customer's previous orders and item snapshots |
| Contact / About | Contact message storage and project information |
| Admin dashboard | KPIs, recent orders, low-stock products and catalog list |
| Product editor | Bilingual fields, pricing, image upload/preview, gallery and editable whole-number stock by variant |
| Supplier management | Suppliers, purchase orders, inventory reference and receiving |
| Promo management | Discount creation, date range, usage limit and activation |
| Catalog setup | Category, subcategory and brand creation/renaming |
| Reports | Paid sales, top customers, best sellers, pending supplier orders and promo use |

The language switcher persists the selected language and switches page direction between LTR and RTL. Product names and descriptions have Arabic and English fields.

## 7. Security

The application uses salted PBKDF2 password hashes, HMAC-signed HttpOnly/SameSite cookies, a server-side session registry with expiry/revocation, session rotation, CSRF validation on POST routes, role checks for admin routes, parameterized SQL, template autoescaping and validated local image uploads. The demo card-payment path never collects card details.

## 8. Testing

The recorded automated test run completed with **portable MySQL schema contract tests plus an opt-in MySQL integration test (including a 50-unit stock check)**. Coverage includes storefront rendering, the 13 jersey records, search/filter composition, admin protection, registration/login/logout, guest-cart migration, promo checkout, failed-checkout rollback, database stock triggers, supplier receipt and over-cap rejection, Arabic RTL, database-backed reports, product creation, taxonomy and promo administration, image-upload validation, session revocation and concurrent stock decrements.

MySQL transactions provide database-level consistency; it is not a full browser-level load test. All seeded images were downloaded and inspected, with local file existence checked by automated tests. Arbitrary custom image URLs still depend on the external host.

## 9. Limitations and production work

Payment is simulated, shipping/courier fees are not integrated, and supplier receipt is all-or-nothing. All 34 seeded product photos and the athletic hero are bundled locally. Original source-page attribution is retained. Confirm permission to use retailer and brand photography commercially before launching. The included WSGI server is for local development; public deployment requires HTTPS, a production WSGI server, backups, monitoring, rate limiting and a strong secret key.
