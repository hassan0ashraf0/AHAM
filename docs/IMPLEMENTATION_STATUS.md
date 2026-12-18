# Implementation status

Legend: **Implemented** = code exists; **Tested** = covered by an executed automated test; **Pending** = requires additional integration, live-network verification or production setup.

| Requirement | Status | Notes |
|---|---|---|
| A1 Product create/edit/deactivate | Implemented / Tested | Product editor includes bilingual fields, price basis, source attribution, editable Stock Quantity and images |
| A2 Stock tracking and low-stock view | Implemented | Stock movements and low-stock dashboard |
| A3 Supplier orders and receipt | Implemented / Tested | Receipt is all-or-nothing and rejects aggregate stock above 10 |
| A4 Promo code management | Implemented / Tested | Percentage/fixed, minimum order, date range, usage limit and activation |
| A5 Sales/customer/bestseller/supplier/promo reports | Implemented / Tested | Best sellers use paid, non-cancelled orders |
| C1 Registration/login/logout/profile | Implemented / Tested | Password change and revocable sessions included |
| C2 Search and browse | Implemented / Tested | Product search is available to customers and admins |
| C3 Cart | Implemented / Tested | Guest cart and post-login merge; stock-aware quantities |
| C4 Checkout | Implemented / Tested | Cash on delivery or simulated card; transaction rollback |
| C5 Order history | Implemented | Customer history and order details |
| D1 3NF | Implemented / Documented | See database design and ERD |
| D2 Constraints/triggers | Implemented / Tested | Includes aggregate max-10 stock trigger |
| D3 Transactions | Implemented / Tested | Checkout and supplier receipt use explicit transactions |
| 13 team jerseys | Implemented / Tested | 13 distinct club jerseys with home and away selections where found; Zamalek named 2026 Home Jersey per cited listing |
| Nike / Adidas / Puma sample catalog | Implemented | 21 non-jersey product records cover all requested subcategories |
| Distinct real product-photo references | Implemented / Tested | 34 actual source-attributed local WebP photographs; every seeded image is bundled |
| Local image upload and preview | Implemented / Tested | JPEG/PNG/WebP, 5 MB cap; admin can add gallery URLs and clear secondary gallery images |
| Arabic/English and RTL/LTR | Implemented / Tested | Core storefront and admin labels, bilingual product content and RTL/LTR direction are implemented; a small amount of technical helper copy remains English |
| Responsive storefront/admin UI | Implemented / Tested | Chromium desktop and mobile viewports tested; verify on physical target devices before production |
| Real card payment | Pending | Only safe simulation; no payment provider integration |
| Courier/shipping integration | Pending | Delivery address captured; shipping charge/API not integrated |
| Commercial image licensing | Pending | Bundled sample photos; confirm publishing rights before launch |
| Production deployment, HTTPS and monitoring | Pending | Local WSGI server is for development only |

## Known constraints

- SQLite is intentionally selected for local zero-server operation. For a multi-server/high-volume deployment, migrate to PostgreSQL or MySQL and port the trigger/transaction logic.
- Supplier receiving currently rejects the complete delivery if any line would exceed the 10-unit cap. Partial receipt is not implemented.
- Seed inventory and all non-verified prices are demonstrations, not live availability.
