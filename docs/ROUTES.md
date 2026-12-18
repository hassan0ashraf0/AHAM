# Application routes

## Public/customer

| Method | Route | Function |
|---|---|---|
| GET | `/` | Home page |
| GET | `/catalog` | Search, filter and sort products |
| GET | `/product/<id>` | Product details and gallery |
| POST | `/cart/add` | Add selected variant |
| GET | `/cart` | View cart |
| POST | `/cart/update` | Update quantity or remove with quantity 0 |
| POST | `/cart/remove` | Remove a cart line |
| GET/POST | `/register` | Create customer account |
| GET/POST | `/login` | Authenticate customer/admin |
| POST | `/logout` | Revoke current session |
| GET/POST | `/account` | View/update profile |
| POST | `/account/password` | Change password and rotate session |
| GET | `/checkout` | Review delivery and payment details |
| POST | `/checkout` | Atomic order placement |
| GET | `/orders` | Customer order history |
| GET | `/orders/<id>` | Customer order details |
| GET/POST | `/contact` | Contact form |
| GET | `/about` | About page |
| GET | `/lang/en`, `/lang/ar` | Switch language and layout direction |

## Admin (role protected)

| Method | Route | Function |
|---|---|---|
| GET | `/admin` | Dashboard, KPIs, low stock and product list |
| GET/POST | `/admin/products/new` | Create product |
| GET/POST | `/admin/products/<id>/edit` | Edit product, images and variants |
| POST | `/admin/products/<id>/deactivate` | Deactivate product |
| GET/POST | `/admin/categories` | Create/rename categories, subcategories and brands |
| GET/POST | `/admin/suppliers` | Supplier directory and supplier creation |
| POST | `/admin/suppliers/<id>/edit` | Edit supplier details |
| POST | `/admin/supplier-orders/new` | Create supplier purchase order |
| POST | `/admin/supplier-orders/<id>/receive` | Confirm receipt and update stock |
| GET/POST | `/admin/promos` | List/create promo codes |
| POST | `/admin/promos/<id>/edit` | Edit promo terms and limits |
| POST | `/admin/promos/<id>/toggle` | Activate/deactivate promo code |
| GET | `/admin/reports` | Sales, customer, product, supplier and promo reports |
