"""AHAM - dependency-light WSGI e-commerce application.

Python 3.10+; MySQL 8.0+ via PyMySQL. All writes use parameterized SQL,
customer/admin roles, signed sessions and CSRF protection.
"""
from __future__ import annotations

import base64
import hashlib
import hmac
import html
import json
import mimetypes
import os
import re
import secrets
import pymysql
from pymysql.cursors import DictCursor
import uuid
from datetime import datetime, timezone
from email import policy
from email.parser import BytesParser
from pathlib import Path
from urllib.parse import parse_qs, quote, unquote, urlencode
from wsgiref.util import FileWrapper

from jinja2 import Environment, FileSystemLoader, select_autoescape

BASE_DIR = Path(__file__).resolve().parent
PROJECT_DIR = BASE_DIR.parent

def load_env_file(path: Path) -> None:
    if not path.exists():
        return
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        os.environ.setdefault(key.strip(), value.strip().strip('"').strip("'"))

load_env_file(PROJECT_DIR / ".env")
TEMPLATE_DIR = BASE_DIR / "templates"
STATIC_DIR = BASE_DIR / "static"
UPLOAD_DIR = STATIC_DIR / "uploads" / "products"
DB_NAME = os.environ.get("DB_NAME", "aham")
DB_HOST = os.environ.get("DB_HOST", "127.0.0.1")
DB_PORT = int(os.environ.get("DB_PORT", "3306"))
DB_USER = os.environ.get("DB_USER", "root")
DB_PASSWORD = os.environ.get("DB_PASSWORD", "")

SECRET_KEY = os.environ.get("SECRET_KEY", "development-only-change-this-secret-before-deployment").encode()
MAX_UPLOAD_BYTES = 5 * 1024 * 1024

JINJA = Environment(
    loader=FileSystemLoader(str(TEMPLATE_DIR)),
    autoescape=select_autoescape(["html", "xml"]),
    trim_blocks=True,
    lstrip_blocks=True,
)

TRANSLATIONS = {
    "en": {
        "stock_quantity": "Stock Quantity", "add_variant": "Add size / color", "remove_variant": "Remove variant", "stock_total": "Total product stock",
        "home": "Home", "shop": "Shop", "tshirts": "T-Shirts", "shoes": "Shoes",
        "shorts_pants": "Shorts & Pants", "accessories": "Accessories", "gloves": "Gloves",
        "jerseys": "Football Jerseys", "contact": "Contact", "about": "About",
        "account": "Account", "cart": "Cart", "search": "Search products, brands or teams...",
        "search_btn": "Search", "shop_now": "Shop now", "featured": "Featured products",
        "new_arrivals": "New arrivals", "best_sellers": "Best sellers", "view_all": "View all",
        "add_to_cart": "Add to cart", "view_details": "View details", "price": "Price",
        "brand": "Brand", "category": "Category", "subcategory": "Subcategory", "size": "Size",
        "color": "Color", "stock": "Available stock", "quantity": "Quantity", "sort": "Sort by",
        "filter": "Filters", "all": "All", "low_high": "Price: low to high", "high_low": "Price: high to low",
        "newest": "Newest", "popular": "Best sellers", "availability": "Availability",
        "in_stock": "In stock", "out_stock": "Out of stock", "apply": "Apply filters", "clear": "Clear",
        "cart_title": "Your shopping cart", "subtotal": "Subtotal", "checkout": "Checkout",
        "continue": "Continue shopping", "remove": "Remove", "update": "Update",
        "login": "Log in", "register": "Create account", "logout": "Log out", "email": "Email",
        "password": "Password", "full_name": "Full name", "phone": "Phone", "address": "Address",
        "city": "City", "save": "Save changes", "orders": "Order history", "profile": "My profile",
        "order_number": "Order number", "order_status": "Order status", "payment_status": "Payment status",
        "admin": "Admin dashboard", "products": "Products", "suppliers": "Suppliers & stock",
        "promos": "Promo codes", "reports": "Reports", "total_sales": "Total sales",
        "top_customers": "Top customers", "pending_supplier": "Pending supplier orders",
        "promo_usage": "Promo code usage", "create": "Create", "edit": "Edit", "delete": "Deactivate",
        "description": "Description", "main_image": "Main product image URL", "upload_image": "Or upload an image",
        "variants_help": "One variant per line: size | color | stock (enter any non-negative whole-number quantity).",
        "demo_price": "Demonstration price", "verified_price": "Verified source price", "source": "Product source",
        "promo_code": "Promo code", "discount": "Discount", "payment_method": "Payment method",
        "cash_delivery": "Cash on delivery", "simulated_card": "Simulated card payment (demo only)",
        "place_order": "Place order", "order_success": "Your order was placed successfully.",
        "no_products": "No products match these filters.", "empty_cart": "Your cart is empty.",
        "welcome": "Built for movement.", "hero_sub": "Performance gear, everyday essentials and club colours.",
        "shop_jerseys": "Explore team jerseys", "categories": "Shop by category", "footer_note": "Sample inventory and demonstration prices. Not a live store.",
        "admin_only": "Admin access only.", "csrf_error": "The form expired. Please try again.",
        "explore": "Explore", "support": "Support", "your_account": "Your account", "made_for_movement": "Made for movement.",
        "sports_edit": "The sports edit / 2026", "own_game": "Own your game.", "find_field": "Find your field", "curated": "Curated for you",
        "club_collection": "The club collection", "your_colours": "Your colours. Your club.", "just_landed": "Just landed",
        "find_gear": "Find the right gear. Filter by category, fit, brand and price.", "products_count": "Products", "your_selection": "Your selection",
        "order_summary": "Order summary", "shipping": "Shipping", "calculated_delivery": "Calculated at delivery", "delivery_details": "Delivery details",
        "payment": "Payment", "secure_checkout": "Secure checkout demo", "stock_cap_note": "Stock quantity is set by the administrator",
        "delivery_collected": "Delivery details collected at checkout", "member_area": "Member area", "personal_information": "Personal information",
        "new_here": "New here?", "already_registered": "Already registered?", "welcome_back": "Welcome back", "join_store": "Join the store",
        "confirm_password": "Confirm password", "overview": "Overview", "catalog_setup": "Catalog setup", "control_room": "Control room / 2026",
        "stock_watch": "Stock watch", "low_stock_products": "Low-stock products", "latest_activity": "Latest activity", "recent_orders": "Recent orders",
        "catalog_management": "Catalog management", "inventory": "Inventory", "add_supplier": "Add supplier", "supplier_name": "Supplier name",
        "create_supplier_order": "Create supplier order", "supplier": "Supplier", "order_lines": "Order lines", "notes": "Notes",
        "create_purchase_order": "Create purchase order", "inventory_reference": "Inventory reference", "variants_stock": "Product variants & stock",
        "purchase_orders": "Purchase orders", "confirm_received": "Confirm received", "marketing_offers": "Marketing / offers",
        "create_promo": "Create promo code", "discount_type": "Discount type", "discount_value": "Discount value", "minimum_order": "Minimum order (EGP)",
        "usage_limit": "Usage limit", "checkout_rules": "Checkout rules", "active_campaigns": "Active campaigns", "promo_list": "Promo code list",
        "business_intelligence": "Business intelligence", "metrics_database": "All metrics are calculated from stored orders and redemptions.",
        "customer_value": "Customer value", "product_performance": "Product performance", "supply_chain": "Supply chain", "promotion_performance": "Promotion performance",
        "catalog_taxonomy": "Catalog / taxonomy", "manage_taxonomy": "Manage the categories, subcategories and brands used by the product catalog.",
        "add_category": "Add category", "add_subcategory": "Add subcategory", "add_brand": "Add brand", "parent_category": "Parent category",
        "current_structure": "Current structure", "brand_directory": "Brand directory", "save_names": "Save names", "product_information": "Product information",
        "pricing_imagery": "Pricing & imagery", "variants_inventory": "Sizes, colours & inventory", "product_sku": "Product SKU", "team_name": "Team name (optional)",
        "english_name": "Product name (English)", "arabic_name": "Product name (Arabic)", "source_page": "Image source page", "main_preview": "Main image preview",
        "gallery_urls": "Additional gallery image URLs", "remove_gallery": "Remove all secondary gallery images", "save_product": "Save product",
        "change_password": "Change password", "current_password": "Current password", "new_password": "New password", "confirm_new_password": "Confirm new password", "update_password": "Update password",
        "the_idea": "The idea", "built_around": "Built around movement, team identity and the gear that keeps you going.", "gear_game": "Gear for every kind of game.",
        "about_description": "AHAM is a full-stack demonstration store covering sportswear, footwear, equipment and football team jerseys.", "about_sample_note": "Product records, local inventory, demo prices and example orders are sample data. They do not represent live retail availability or current offers.", "explore_store": "Explore the store",
        "your_game": "Your game. Your account.", "keep_details": "Keep your details, cart and orders in one place.", "operational_view": "Inventory, customers and orders — one operational view.",
        "add_product": "Add product", "active_products": "Active products", "catalog_records": "Catalog records", "registered_accounts": "Registered accounts", "paid_orders_only": "Paid orders only", "awaiting_delivery": "Awaiting delivery", "all_products_above": "All products are above the low-stock threshold.",
        "manage": "Manage", "no_orders": "No orders yet.", "product": "Product", "action": "Action", "edit": "Edit", "date": "Date", "details": "Details", "start_shopping": "Start shopping",
        "min_egp": "Minimum EGP", "max_egp": "Maximum EGP", "size_example": "e.g. M, 42", "color_example": "e.g. Black", "store_egypt": "AHAM / EGYPT",
        "review_items": "Review your items and delivery information before placing the order.", "payment_courier": "Payment is collected by the courier.", "no_card": "No card number is collected or stored. This is a local demo simulation.", "promo_validation": "Promo discounts are validated on the server. Inventory is deducted only when the transaction succeeds.",
        "help": "We're here to help", "contact_questions": "Questions about a product, an order or the store? Send us a message.", "get_in_touch": "Get in touch", "lets_talk": "Let's talk sports.", "message_saved": "Messages are stored in the local project database for the store team to review.", "subject": "Subject", "message": "Message", "send_message": "Send message",
        "club_jerseys": "Club jerseys", "sports_brands": "Sports brands", "max_units_sku": "Max units / SKU", "move_purpose": "Move with purpose.", "train_play_repeat": "Train hard / play smart / repeat", "from_madrid": "From Madrid to Alexandria — wear the badge that means something.", "more_clubs": "+ 7 clubs", "three_icons": "Three icons. One playground.",
        "order_confirmation": "Order confirmation", "variant": "Variant", "qty": "Qty", "unit_price": "Unit price", "delivery": "Delivery", "you_may_like": "You may also like", "related_products": "Related products", "image_product_source": "View image/product source", "verify_price": "Verify listed price",
        "inventory_validation": "All inventory quantities must be non-negative whole numbers.", "back_dashboard": "Back to dashboard", "description_en": "Description (English)", "description_ar": "Description (Arabic)", "no_brand": "No brand / club", "price_egp": "Price (EGP)", "compare_price": "Compare-at price (EGP)", "demo_price_option": "Demonstration price", "verified_price_option": "Verified source price", "price_source_page": "Price source page", "upload_rules": "JPEG, PNG or WebP · 5 MB maximum. Uploaded image replaces the main image.", "gallery_placeholder": "One HTTPS image URL per line", "existing_secondary": "Existing secondary images are retained unless you choose to clear them.", "current_gallery": "Current gallery images", "stock_rule": "Enter any non-negative whole-number quantity for each size and colour.", "cancel": "Cancel", "deactivate_product": "Deactivate product",
        "promo_intro": "Create and manage discounts used during checkout.", "percentage": "Percentage (%)", "fixed_amount": "Fixed amount (EGP)", "starts_at": "Starts at", "expires_at": "Expires at", "create_promo": "Create promo", "discount_guard": "Discounts are capped at the order subtotal. Fixed discounts are entered in EGP and stored as piasters.", "start_expiry": "Start and expiry timestamps", "minimum_threshold": "Minimum order threshold", "global_usage": "Global usage limit", "active_switch": "Active / inactive switch", "used": "Used", "expires": "Expires", "status": "Status", "no_promos": "No promo codes yet.",
        "supplier_intro": "Manage suppliers, create purchase orders and receive stock.", "email": "Email", "phone": "Phone", "address": "Address", "variant_line_hint": "variant_id | quantity | unit_cost_EGP", "variant_line_help": "Use the variant ID shown in the inventory selector below. One item per line.", "variant_id": "Variant ID", "product_variant": "Product", "size_color": "Size / Color", "total_product_stock": "Total product stock", "po_number": "PO number", "created": "Created", "no_supplier_orders": "No supplier orders.",
        "customer": "Customer", "orders_count": "Orders", "sales": "Sales", "no_paid_sales": "No paid sales yet.", "no_pending_orders": "No pending supplier orders.", "no_promos_created": "No promo codes created.", "paid_orders_excluded": "Paid orders, excluding cancelled", "customers_with_paid": "Customers with paid orders", "products_with_sales": "Products with recorded sales",
        "total": "Total", "empty_cart_prompt": "Explore the store and find your next kit.", "name_english": "Name (English)", "name_arabic": "Name (Arabic)", "website_url": "Website URL", "price_basis": "Price basis", "remove_item": "Remove item", "order_summary": "Order summary", "current_gallery": "Current gallery images",
        "brands": "Brands", "categories_subcategories": "Categories & subcategories", "brand_name": "Brand name", "price": "Price", "stock_label": "Stock quantity", "pending_supplier_orders": "Pending supplier orders", "awaiting_confirmation": "Awaiting confirmation", "discount_control": "Discounts that stay controlled.", "store": "The store", "final_step": "Final step", "performance_street_football": "Performance / street / football", "egypt": "Egypt", "save": "Save", "back": "Back", "upload_gallery": "Upload gallery images", "supplier_directory": "Supplier directory", "stock_audit": "Stock audit trail", "recent_movements": "Recent stock movements", "movement": "Movement", "change": "Change", "reference": "Reference", "no_suppliers": "No suppliers.", "received": "Received", "activate": "Activate", "deactivate": "Deactivate", "no_stock_movements": "No stock movements recorded.",
    },
    "ar": {
        "stock_quantity": "كمية المخزون", "add_variant": "إضافة مقاس / لون", "remove_variant": "حذف الاختيار", "stock_total": "إجمالي المخزون",
        "home": "الرئيسية", "shop": "تسوق", "tshirts": "تيشيرتات", "shoes": "أحذية",
        "shorts_pants": "شورتات وبناطيل", "accessories": "إكسسوارات", "gloves": "قفازات",
        "jerseys": "قمصان الأندية", "contact": "تواصل معنا", "about": "من نحن",
        "account": "حسابي", "cart": "السلة", "search": "ابحث عن منتج أو ماركة أو فريق...",
        "search_btn": "بحث", "shop_now": "تسوق الآن", "featured": "منتجات مميزة",
        "new_arrivals": "وصل حديثًا", "best_sellers": "الأكثر مبيعًا", "view_all": "عرض الكل",
        "add_to_cart": "أضف للسلة", "view_details": "التفاصيل", "price": "السعر",
        "brand": "الماركة", "category": "القسم", "subcategory": "القسم الفرعي", "size": "المقاس",
        "color": "اللون", "stock": "المتاح بالمخزون", "quantity": "الكمية", "sort": "ترتيب حسب",
        "filter": "تصفية", "all": "الكل", "low_high": "السعر: من الأقل للأعلى", "high_low": "السعر: من الأعلى للأقل",
        "newest": "الأحدث", "popular": "الأكثر مبيعًا", "availability": "التوفر",
        "in_stock": "متوفر", "out_stock": "غير متوفر", "apply": "تطبيق التصفية", "clear": "مسح",
        "cart_title": "سلة المشتريات", "subtotal": "الإجمالي الفرعي", "checkout": "إتمام الطلب",
        "continue": "متابعة التسوق", "remove": "حذف", "update": "تحديث",
        "login": "تسجيل الدخول", "register": "إنشاء حساب", "logout": "تسجيل الخروج", "email": "البريد الإلكتروني",
        "password": "كلمة المرور", "full_name": "الاسم بالكامل", "phone": "رقم الهاتف", "address": "العنوان",
        "city": "المدينة", "save": "حفظ التعديلات", "orders": "طلباتي", "profile": "ملفي الشخصي",
        "order_number": "رقم الطلب", "order_status": "حالة الطلب", "payment_status": "حالة الدفع",
        "admin": "لوحة الإدارة", "products": "المنتجات", "suppliers": "الموردون والمخزون",
        "promos": "أكواد الخصم", "reports": "التقارير", "total_sales": "إجمالي المبيعات",
        "top_customers": "أفضل العملاء", "pending_supplier": "طلبات الموردين المعلقة",
        "promo_usage": "استخدام أكواد الخصم", "create": "إضافة", "edit": "تعديل", "delete": "إيقاف",
        "description": "الوصف", "main_image": "رابط صورة المنتج الرئيسية", "upload_image": "أو ارفع صورة",
        "variants_help": "كل مقاس/لون في سطر: المقاس | اللون | الكمية (إجمالي مخزون المنتج لا يتجاوز 10).",
        "demo_price": "سعر تجريبي", "verified_price": "سعر موثق بالمصدر", "source": "مصدر المنتج",
        "promo_code": "كود الخصم", "discount": "الخصم", "payment_method": "طريقة الدفع",
        "cash_delivery": "الدفع عند الاستلام", "simulated_card": "دفع تجريبي بالبطاقة (للتجربة فقط)",
        "place_order": "تأكيد الطلب", "order_success": "تم تسجيل طلبك بنجاح.",
        "no_products": "لا توجد منتجات مطابقة لخيارات التصفية.", "empty_cart": "سلة المشتريات فارغة.",
        "welcome": "جاهز لحركتك.", "hero_sub": "ملابس وأحذية رياضية ومستلزمات يومية وألوان أنديتك المفضلة.",
        "shop_jerseys": "اكتشف قمصان الأندية", "categories": "تسوق حسب القسم", "footer_note": "مخزون وأسعار تجريبية، وليست بيانات متجر يعمل فعليًا.",
        "admin_only": "هذه الصفحة مخصصة للمسؤولين فقط.", "csrf_error": "انتهت صلاحية النموذج. حاول مرة أخرى.",
        "explore": "اكتشف", "support": "الدعم", "your_account": "حسابك", "made_for_movement": "مصمم للحركة.",
        "sports_edit": "اختيارات رياضية / 2026", "own_game": "اصنع لعبتك.", "find_field": "اختر مجالك", "curated": "اختيارات مختارة لك",
        "club_collection": "مجموعة الأندية", "your_colours": "ألوانك. ناديك.", "just_landed": "وصل حديثًا",
        "find_gear": "اعثر على معداتك المناسبة. صفِّ حسب القسم والمقاس والماركة والسعر.", "products_count": "منتج", "your_selection": "اختياراتك",
        "order_summary": "ملخص الطلب", "shipping": "الشحن", "calculated_delivery": "يُحدد عند التوصيل", "delivery_details": "بيانات التوصيل",
        "payment": "الدفع", "secure_checkout": "تجربة إتمام طلب آمنة", "stock_cap_note": "يحدد المسؤول كمية المخزون",
        "delivery_collected": "يتم إدخال بيانات التوصيل عند إتمام الطلب", "member_area": "منطقة الأعضاء", "personal_information": "البيانات الشخصية",
        "new_here": "مستخدم جديد؟", "already_registered": "لديك حساب بالفعل؟", "welcome_back": "مرحبًا بعودتك", "join_store": "انضم للمتجر",
        "confirm_password": "تأكيد كلمة المرور", "overview": "نظرة عامة", "catalog_setup": "إعداد الكتالوج", "control_room": "لوحة التحكم / 2026",
        "stock_watch": "متابعة المخزون", "low_stock_products": "منتجات منخفضة المخزون", "latest_activity": "آخر النشاطات", "recent_orders": "أحدث الطلبات",
        "catalog_management": "إدارة الكتالوج", "inventory": "المخزون", "add_supplier": "إضافة مورد", "supplier_name": "اسم المورد",
        "create_supplier_order": "إنشاء طلب توريد", "supplier": "المورد", "order_lines": "بنود الطلب", "notes": "ملاحظات",
        "create_purchase_order": "إنشاء أمر شراء", "inventory_reference": "مرجع المخزون", "variants_stock": "مقاسات وألوان ومخزون المنتجات",
        "purchase_orders": "أوامر الشراء", "confirm_received": "تأكيد الاستلام", "marketing_offers": "التسويق / العروض",
        "create_promo": "إنشاء كود خصم", "discount_type": "نوع الخصم", "discount_value": "قيمة الخصم", "minimum_order": "الحد الأدنى للطلب (جنيه)",
        "usage_limit": "حد الاستخدام", "checkout_rules": "قواعد الخصم", "active_campaigns": "العروض النشطة", "promo_list": "قائمة أكواد الخصم",
        "business_intelligence": "ذكاء الأعمال", "metrics_database": "يتم حساب كل المؤشرات من الطلبات وعمليات الخصم المسجلة في قاعدة البيانات.",
        "customer_value": "قيمة العملاء", "product_performance": "أداء المنتجات", "supply_chain": "سلسلة الإمداد", "promotion_performance": "أداء العروض",
        "catalog_taxonomy": "الكتالوج / التصنيفات", "manage_taxonomy": "إدارة الأقسام والأقسام الفرعية والماركات المستخدمة في المتجر.",
        "add_category": "إضافة قسم", "add_subcategory": "إضافة قسم فرعي", "add_brand": "إضافة ماركة", "parent_category": "القسم الرئيسي",
        "current_structure": "التصنيفات الحالية", "brand_directory": "قائمة الماركات", "save_names": "حفظ الأسماء", "product_information": "بيانات المنتج",
        "pricing_imagery": "السعر والصور", "variants_inventory": "المقاسات والألوان والمخزون", "product_sku": "كود المنتج", "team_name": "اسم الفريق (اختياري)",
        "english_name": "اسم المنتج (إنجليزي)", "arabic_name": "اسم المنتج (عربي)", "source_page": "صفحة مصدر الصورة", "main_preview": "معاينة الصورة الرئيسية",
        "gallery_urls": "روابط صور المعرض الإضافية", "remove_gallery": "حذف كل صور المعرض الثانوية", "save_product": "حفظ المنتج",
        "change_password": "تغيير كلمة المرور", "current_password": "كلمة المرور الحالية", "new_password": "كلمة المرور الجديدة", "confirm_new_password": "تأكيد كلمة المرور الجديدة", "update_password": "تحديث كلمة المرور",
        "the_idea": "الفكرة", "built_around": "متجر يجمع بين الحركة وروح الفريق والمعدات التي تساعدك على الاستمرار.", "gear_game": "معدات تناسب كل لعبة.",
        "about_description": "AHAM متجر تجريبي متكامل للملابس والأحذية والمعدات الرياضية وقمصان أندية كرة القدم.", "about_sample_note": "بيانات المنتجات والمخزون والأسعار والطلبات بيانات تجريبية، ولا تمثل توافرًا أو عروضًا حقيقية.", "explore_store": "اكتشف المتجر",
        "your_game": "لعبتك. حسابك.", "keep_details": "احتفظ ببياناتك وسلتك وطلباتك في مكان واحد.", "operational_view": "إدارة المخزون والعملاء والطلبات من لوحة واحدة.",
        "add_product": "إضافة منتج", "active_products": "المنتجات النشطة", "catalog_records": "سجلات الكتالوج", "registered_accounts": "الحسابات المسجلة", "paid_orders_only": "الطلبات المدفوعة فقط", "awaiting_delivery": "في انتظار التوريد", "all_products_above": "كل المنتجات أعلى من حد المخزون المنخفض.",
        "manage": "إدارة", "no_orders": "لا توجد طلبات حتى الآن.", "product": "المنتج", "action": "الإجراء", "edit": "تعديل", "date": "التاريخ", "details": "التفاصيل", "start_shopping": "ابدأ التسوق",
        "min_egp": "الحد الأدنى بالجنيه", "max_egp": "الحد الأقصى بالجنيه", "size_example": "مثال: M أو 42", "color_example": "مثال: أسود", "store_egypt": "AHAM / مصر",
        "review_items": "راجع المنتجات وبيانات التوصيل قبل تأكيد الطلب.", "payment_courier": "يتم تحصيل المبلغ بواسطة مندوب التوصيل.", "no_card": "لا يتم جمع أو تخزين بيانات البطاقة. هذه محاكاة محلية للتجربة فقط.", "promo_validation": "يتم التحقق من كود الخصم على الخادم، ولا يُخصم المخزون إلا بعد نجاح المعاملة.",
        "help": "نحن هنا لمساعدتك", "contact_questions": "هل لديك سؤال عن منتج أو طلب أو المتجر؟ أرسل لنا رسالة.", "get_in_touch": "تواصل معنا", "lets_talk": "لنتحدث عن الرياضة.", "message_saved": "يتم حفظ الرسائل في قاعدة بيانات المشروع لمراجعتها من فريق المتجر.", "subject": "الموضوع", "message": "الرسالة", "send_message": "إرسال الرسالة",
        "club_jerseys": "قمصان الأندية", "sports_brands": "ماركات رياضية", "max_units_sku": "الحد الأقصى لكل منتج", "move_purpose": "تحرك بهدف.", "train_play_repeat": "تدرب بقوة / العب بذكاء / كرر", "from_madrid": "من مدريد إلى الإسكندرية — ارتدِ شعار النادي الذي يعني لك الكثير.", "more_clubs": "+ 7 أندية", "three_icons": "ثلاث علامات. مساحة واحدة للعب.",
        "order_confirmation": "تأكيد الطلب", "variant": "الاختيار", "qty": "الكمية", "unit_price": "سعر الوحدة", "delivery": "التوصيل", "you_may_like": "قد يعجبك أيضًا", "related_products": "منتجات ذات صلة", "image_product_source": "عرض مصدر الصورة أو المنتج", "verify_price": "التحقق من السعر المدرج",
        "inventory_validation": "يجب أن تكون كميات المخزون أعدادًا صحيحة غير سالبة.", "back_dashboard": "العودة للوحة التحكم", "description_en": "الوصف (إنجليزي)", "description_ar": "الوصف (عربي)", "no_brand": "بدون ماركة / نادي", "price_egp": "السعر (جنيه)", "compare_price": "السعر قبل الخصم (جنيه)", "demo_price_option": "سعر تجريبي", "verified_price_option": "سعر موثق بالمصدر", "price_source_page": "صفحة مصدر السعر", "upload_rules": "JPEG أو PNG أو WebP · بحد أقصى 5 ميجابايت. الصورة المرفوعة تستبدل الصورة الرئيسية.", "gallery_placeholder": "رابط صورة HTTPS واحد في كل سطر", "existing_secondary": "تظل صور المعرض الحالية كما هي إلا إذا اخترت حذفها.", "current_gallery": "صور المعرض الحالية", "stock_rule": "أدخل أي كمية صحيحة غير سالبة لكل مقاس ولون.", "cancel": "إلغاء", "deactivate_product": "إيقاف المنتج",
        "promo_intro": "إنشاء وإدارة الخصومات المستخدمة عند إتمام الطلب.", "percentage": "نسبة مئوية (%)", "fixed_amount": "مبلغ ثابت (جنيه)", "starts_at": "يبدأ في", "expires_at": "ينتهي في", "create_promo": "إنشاء كود خصم", "discount_guard": "لا يتجاوز الخصم إجمالي الطلب. يتم إدخال الخصم الثابت بالجنيه وتخزينه بالقروش.", "start_expiry": "تاريخ بداية وانتهاء الكود", "minimum_threshold": "الحد الأدنى للطلب", "global_usage": "حد الاستخدام الإجمالي", "active_switch": "تفعيل / إيقاف", "used": "مرات الاستخدام", "expires": "الانتهاء", "status": "الحالة", "no_promos": "لا توجد أكواد خصم حتى الآن.",
        "supplier_intro": "إدارة الموردين وإنشاء أوامر الشراء واستلام المخزون.", "email": "البريد الإلكتروني", "phone": "الهاتف", "address": "العنوان", "variant_line_hint": "رقم الاختيار | الكمية | تكلفة الوحدة بالجنيه", "variant_line_help": "استخدم رقم الاختيار الظاهر في جدول المخزون أدناه. كل منتج في سطر مستقل.", "variant_id": "رقم الاختيار", "product_variant": "المنتج", "size_color": "المقاس / اللون", "total_product_stock": "إجمالي مخزون المنتج", "po_number": "رقم أمر الشراء", "created": "تاريخ الإنشاء", "no_supplier_orders": "لا توجد أوامر توريد.",
        "customer": "العميل", "orders_count": "عدد الطلبات", "sales": "المبيعات", "no_paid_sales": "لا توجد مبيعات مدفوعة حتى الآن.", "no_pending_orders": "لا توجد أوامر توريد معلقة.", "no_promos_created": "لم يتم إنشاء أكواد خصم.", "paid_orders_excluded": "الطلبات المدفوعة بعد استبعاد الملغاة", "customers_with_paid": "عملاء لديهم طلبات مدفوعة", "products_with_sales": "منتجات لها مبيعات مسجلة",
        "total": "الإجمالي", "empty_cart_prompt": "استكشف المتجر واختر تجهيزاتك القادمة.", "name_english": "الاسم (إنجليزي)", "name_arabic": "الاسم (عربي)", "website_url": "رابط الموقع", "price_basis": "مصدر السعر", "remove_item": "حذف المنتج", "order_summary": "ملخص الطلب", "current_gallery": "صور المعرض الحالية",
        "brands": "الماركات", "categories_subcategories": "الأقسام والأقسام الفرعية", "brand_name": "اسم الماركة", "price": "السعر", "stock_label": "كمية المخزون", "pending_supplier_orders": "أوامر التوريد المعلقة", "awaiting_confirmation": "في انتظار التأكيد", "discount_control": "خصومات بضوابط واضحة.", "store": "المتجر", "final_step": "الخطوة الأخيرة", "performance_street_football": "الأداء / الشارع / كرة القدم", "egypt": "مصر", "save": "حفظ", "back": "رجوع", "upload_gallery": "رفع صور المعرض", "supplier_directory": "دليل الموردين", "stock_audit": "سجل حركة المخزون", "recent_movements": "أحدث حركات المخزون", "movement": "الحركة", "change": "التغيير", "reference": "المرجع", "no_suppliers": "لا يوجد موردون.", "received": "تم الاستلام", "activate": "تفعيل", "deactivate": "إيقاف", "no_stock_movements": "لا توجد حركات مخزون مسجلة.",
    },
}


def t(key: str, lang: str = "en") -> str:
    return TRANSLATIONS.get(lang, TRANSLATIONS["en"]).get(key, TRANSLATIONS["en"].get(key, key))



class HybridRow(dict):
    """Dictionary row with numeric indexing for legacy query call sites."""
    def __getitem__(self, key):
        if isinstance(key, int):
            return list(self.values())[key]
        return super().__getitem__(key)


class MySQLCursor:
    def __init__(self, cursor):
        self.cursor = cursor
        self.lastrowid = cursor.lastrowid
        self.rowcount = cursor.rowcount

    def fetchone(self):
        row = self.cursor.fetchone()
        return HybridRow(row) if row is not None else None

    def fetchall(self):
        return [HybridRow(row) for row in self.cursor.fetchall()]


class MySQLConnection:
    def __init__(self, connection):
        self.connection = connection
        self._in_transaction = False

    @property
    def in_transaction(self):
        return self._in_transaction

    def execute(self, sql, params=()):
        sql = sql.replace("INSERT OR IGNORE INTO", "INSERT IGNORE INTO")
        sql = sql.replace("BEGIN IMMEDIATE", "START TRANSACTION")
        sql = sql.replace("?", "%s")
        command = sql.strip().split(None, 1)[0].upper() if sql.strip() else ""
        cursor = self.connection.cursor()
        cursor.execute(sql, params)
        if command in ("START", "BEGIN"):
            self._in_transaction = True
        elif command in ("COMMIT", "ROLLBACK"):
            self._in_transaction = False
        return MySQLCursor(cursor)

    def executescript(self, script):
        cursor = self.connection.cursor()
        script = re.sub(r"(?m)^\s*--.*$", "", script)
        script = script.replace("INSERT OR IGNORE INTO", "INSERT IGNORE INTO")
        script = script.replace("BEGIN IMMEDIATE", "START TRANSACTION")
        for statement in script.split(";"):
            statement = statement.strip()
            if statement:
                try:
                    cursor.execute(statement)
                except pymysql.err.OperationalError as error:
                    # MySQL reports duplicate index names when init_db runs again.
                    if not (len(error.args) > 0 and error.args[0] == 1061):
                        raise
        cursor.close()

    def commit(self):
        self.connection.commit()
        self._in_transaction = False

    def rollback(self):
        self.connection.rollback()
        self._in_transaction = False

    def close(self):
        self.connection.close()


def connect_db():
    connection = pymysql.connect(
        host=DB_HOST, port=DB_PORT, user=DB_USER, password=DB_PASSWORD,
        database=DB_NAME, charset="utf8mb4", cursorclass=DictCursor,
        autocommit=True, connect_timeout=10
    )
    return MySQLConnection(connection)


def init_db():
    """Create the configured schema idempotently and seed only an empty catalog.

    This function never drops tables or existing customer/order/inventory data.
    """
    if not re.fullmatch(r"[A-Za-z0-9_]+", DB_NAME):
        raise ValueError("DB_NAME may contain only letters, numbers and underscores.")
    schema_file = PROJECT_DIR / "database" / "mysql_schema.sql"
    seed_file = PROJECT_DIR / "database" / "mysql_seed.sql"
    server = pymysql.connect(
        host=DB_HOST, port=DB_PORT, user=DB_USER, password=DB_PASSWORD,
        charset="utf8mb4", autocommit=True, connect_timeout=10
    )
    try:
        with server.cursor() as cursor:
            cursor.execute(f"CREATE DATABASE IF NOT EXISTS `{DB_NAME}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci")
    finally:
        server.close()
    db = connect_db()
    try:
        schema = schema_file.read_text(encoding="utf-8")
        schema = re.sub(r"(?im)^\s*CREATE DATABASE IF NOT EXISTS[^;]+;\s*$", "", schema)
        schema = re.sub(r"(?im)^\s*USE\s+[^;]+;\s*$", "", schema)
        db.executescript(schema)
        seeded = db.execute("SELECT COUNT(*) FROM products").fetchone()[0]
        if seeded == 0:
            db.executescript(seed_file.read_text(encoding="utf-8"))
    finally:
        db.close()


def _b64e(raw: bytes) -> str:
    return base64.urlsafe_b64encode(raw).decode().rstrip("=")


def _b64d(value: str) -> bytes:
    return base64.urlsafe_b64decode(value + "=" * (-len(value) % 4))


def load_session(environ) -> dict:
    raw_cookie = environ.get("HTTP_COOKIE", "")
    token = None
    for part in raw_cookie.split(";"):
        if part.strip().startswith("ss_session="):
            token = part.strip().split("=", 1)[1]
            break
    if token:
        try:
            payload, signature = token.split(".", 1)
            expected = hmac.new(SECRET_KEY, payload.encode(), hashlib.sha256).hexdigest()
            if hmac.compare_digest(signature, expected):
                data = json.loads(_b64d(payload))
                if isinstance(data, dict) and data.get("sid") and data.get("csrf"):
                    data.setdefault("lang", "en")
                    data.setdefault("flashes", [])
                    return data
        except Exception:
            pass
    return {"sid": uuid.uuid4().hex, "csrf": secrets.token_urlsafe(24), "lang": "en", "user_id": None, "flashes": []}


def session_cookie(session: dict, environ) -> str:
    payload = _b64e(json.dumps(session, separators=(",", ":")).encode())
    signature = hmac.new(SECRET_KEY, payload.encode(), hashlib.sha256).hexdigest()
    secure = "; Secure" if environ.get("wsgi.url_scheme") == "https" else ""
    return f"ss_session={payload}.{signature}; Path=/; HttpOnly; SameSite=Lax; Max-Age=1209600{secure}"


def ensure_session(db, session: dict) -> None:
    now = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    row = db.execute("SELECT * FROM web_sessions WHERE session_key=?", (session["sid"],)).fetchone()
    if row and (row["revoked_at"] or row["expires_at"] < now or row["user_id"] != session.get("user_id")):
        session["sid"] = uuid.uuid4().hex
        session["csrf"] = secrets.token_urlsafe(24)
        session["user_id"] = None
        row = None
    expires = (datetime.now() + __import__("datetime").timedelta(days=14)).strftime("%Y-%m-%d %H:%M:%S")
    if row is None:
        db.execute("INSERT INTO web_sessions(session_key,user_id,csrf_token,language,expires_at) VALUES (?,?,?,?,?)", (session["sid"], session.get("user_id"), session["csrf"], session.get("lang", "en"), expires))
    else:
        db.execute("UPDATE web_sessions SET csrf_token=?,language=?,expires_at=?,last_seen_at=CURRENT_TIMESTAMP WHERE session_key=?", (session["csrf"], session.get("lang", "en"), expires, session["sid"]))


def revoke_session(db, session_key: str) -> None:
    db.execute("UPDATE web_sessions SET revoked_at=CURRENT_TIMESTAMP WHERE session_key=? AND revoked_at IS NULL", (session_key,))


def password_hash(password: str) -> str:
    salt = secrets.token_hex(16)
    rounds = 260000
    digest = hashlib.pbkdf2_hmac("sha256", password.encode(), salt.encode(), rounds).hex()
    return f"pbkdf2_sha256${rounds}${salt}${digest}"


def verify_password(password: str, stored: str) -> bool:
    try:
        algo, rounds, salt, digest = stored.split("$", 3)
        if algo != "pbkdf2_sha256":
            return False
        actual = hashlib.pbkdf2_hmac("sha256", password.encode(), salt.encode(), int(rounds)).hex()
        return hmac.compare_digest(actual, digest)
    except Exception:
        return False


def parse_request(environ):
    method = environ.get("REQUEST_METHOD", "GET").upper()
    if method != "POST":
        return {}, {}
    try:
        length = int(environ.get("CONTENT_LENGTH") or 0)
    except ValueError:
        length = 0
    if length > 8 * 1024 * 1024:
        raise ValueError("Request is too large.")
    body = environ["wsgi.input"].read(length) if length else b""
    ctype = environ.get("CONTENT_TYPE", "")
    fields, files = {}, {}
    if ctype.startswith("multipart/form-data"):
        message = BytesParser(policy=policy.default).parsebytes(
            (f"Content-Type: {ctype}\r\nMIME-Version: 1.0\r\n\r\n".encode() + body)
        )
        for part in message.iter_parts():
            name = part.get_param("name", header="content-disposition")
            if not name:
                continue
            payload = part.get_payload(decode=True) or b""
            filename = part.get_filename()
            if filename:
                upload = {"filename": Path(filename).name, "content_type": part.get_content_type(), "data": payload}
                if name in files:
                    if not isinstance(files[name], list): files[name] = [files[name]]
                    files[name].append(upload)
                else:
                    files[name] = upload
            else:
                charset = part.get_content_charset() or "utf-8"
                fields[name] = payload.decode(charset, errors="replace")
    else:
        parsed = parse_qs(body.decode("utf-8", errors="replace"), keep_blank_values=True)
        fields = {k: v[-1] for k, v in parsed.items()}
    return fields, files


def money(piasters) -> str:
    try:
        value = int(piasters or 0) / 100
        return f"EGP {value:,.2f}"
    except Exception:
        return "EGP 0.00"


def int_or_none(value):
    try:
        return int(value) if value not in (None, "") else None
    except (TypeError, ValueError):
        return None


def egp_to_piasters(value: str) -> int:
    number = float(str(value).replace(",", "").strip())
    if number <= 0:
        raise ValueError("Price must be greater than zero.")
    return int(round(number * 100))


def fetch_user(db, session):
    user_id = session.get("user_id")
    if not user_id:
        return None
    return db.execute("SELECT * FROM users WHERE user_id=? AND is_active=1", (user_id,)).fetchone()


def flash(session, message: str, kind: str = "info"):
    session.setdefault("flashes", []).append({"message": message, "kind": kind})


def get_cart_items(db, session, user):
    if user:
        where, params = "ci.user_id=?", (user["user_id"],)
    else:
        where, params = "ci.user_id IS NULL AND ci.session_key=?", (session["sid"],)
    return db.execute(f"""
        SELECT ci.cart_item_id, ci.quantity, pv.variant_id, pv.size, pv.color, pv.stock_qty,
               p.product_id, p.sku, p.name_en, p.name_ar, p.price_piasters, p.is_active,
               (SELECT image_url FROM product_images pi WHERE pi.product_id=p.product_id ORDER BY pi.is_primary DESC,pi.sort_order LIMIT 1) AS image_url
        FROM cart_items ci JOIN product_variants pv ON pv.variant_id=ci.variant_id
        JOIN products p ON p.product_id=pv.product_id WHERE {where} ORDER BY ci.created_at DESC
    """, params).fetchall()


def cart_count(db, session, user) -> int:
    if user:
        row = db.execute("SELECT COALESCE(SUM(quantity),0) n FROM cart_items WHERE user_id=?", (user["user_id"],)).fetchone()
    else:
        row = db.execute("SELECT COALESCE(SUM(quantity),0) n FROM cart_items WHERE user_id IS NULL AND session_key=?", (session["sid"],)).fetchone()
    return int(row["n"] or 0)


def cart_total(items) -> int:
    return sum(int(i["price_piasters"]) * int(i["quantity"]) for i in items)


def migrate_guest_cart(db, session, user_id):
    guest_items = db.execute("SELECT * FROM cart_items WHERE user_id IS NULL AND session_key=?", (session["sid"],)).fetchall()
    for item in guest_items:
        existing = db.execute("SELECT cart_item_id,quantity FROM cart_items WHERE user_id=? AND variant_id=?", (user_id, item["variant_id"])).fetchone()
        stock = db.execute("SELECT stock_qty FROM product_variants WHERE variant_id=?", (item["variant_id"],)).fetchone()
        if existing:
            available = int(stock["stock_qty"] if stock else 0)
            qty = min(available, int(existing["quantity"]) + int(item["quantity"]))
            if qty > 0:
                db.execute("UPDATE cart_items SET quantity=?,updated_at=CURRENT_TIMESTAMP WHERE cart_item_id=?", (qty, existing["cart_item_id"]))
            db.execute("DELETE FROM cart_items WHERE cart_item_id=?", (item["cart_item_id"],))
        else:
            db.execute("UPDATE cart_items SET user_id=? WHERE cart_item_id=?", (user_id, item["cart_item_id"]))


def product_query(db, filters=None, limit=None):
    f = filters or {}
    sql = """
        SELECT p.*, b.name AS brand_name, c.name_en AS category_name, c.name_ar AS category_name_ar,
               sc.name_en AS subcategory_name, sc.name_ar AS subcategory_name_ar,
               COALESCE((SELECT SUM(v.stock_qty) FROM product_variants v WHERE v.product_id=p.product_id),0) AS total_stock,
               COALESCE((SELECT SUM(oi.quantity) FROM order_items oi JOIN orders o ON o.order_id=oi.order_id
                         WHERE oi.product_id=p.product_id AND o.payment_status='paid' AND o.status<>'cancelled'),0) AS sold_qty,
               (SELECT image_url FROM product_images pi WHERE pi.product_id=p.product_id ORDER BY pi.is_primary DESC,pi.sort_order,pi.image_id LIMIT 1) AS image_url,
               (SELECT source_page FROM product_images pi WHERE pi.product_id=p.product_id ORDER BY pi.is_primary DESC,pi.sort_order,pi.image_id LIMIT 1) AS source_page,
               (SELECT variant_id FROM product_variants pv WHERE pv.product_id=p.product_id AND pv.stock_qty>0 ORDER BY pv.variant_id LIMIT 1) AS first_variant_id
        FROM products p LEFT JOIN brands b ON b.brand_id=p.brand_id
        JOIN categories c ON c.category_id=p.category_id JOIN subcategories sc ON sc.subcategory_id=p.subcategory_id
        WHERE p.is_active=1
    """
    params = []
    q = (f.get("q") or "").strip()
    if q:
        sql += " AND (p.name_en LIKE ? OR p.name_ar LIKE ? OR p.description_en LIKE ? OR p.description_ar LIKE ? OR p.team_name LIKE ? OR b.name LIKE ?)"
        pattern = f"%{q}%"
        params.extend([pattern] * 6)
    for key, column in (("category", "p.category_id"), ("subcategory", "p.subcategory_id"), ("brand", "p.brand_id")):
        if f.get(key):
            value = int_or_none(f.get(key))
            if value:
                sql += f" AND {column}=?"
                params.append(value)
    for key, operator in (("min_price", ">="), ("max_price", "<=")):
        if f.get(key):
            try:
                value = int(round(float(f[key]) * 100))
                sql += f" AND p.price_piasters {operator} ?"
                params.append(value)
            except ValueError:
                pass
    if f.get("size"):
        sql += " AND EXISTS(SELECT 1 FROM product_variants vx WHERE vx.product_id=p.product_id AND vx.size=? AND vx.stock_qty>0)"
        params.append(f["size"])
    if f.get("color"):
        sql += " AND EXISTS(SELECT 1 FROM product_variants vx WHERE vx.product_id=p.product_id AND vx.color LIKE ? AND vx.stock_qty>0)"
        params.append(f"%{f['color']}%")
    if f.get("availability") == "in_stock":
        sql += " AND EXISTS(SELECT 1 FROM product_variants vx WHERE vx.product_id=p.product_id AND vx.stock_qty>0)"
    elif f.get("availability") == "out_stock":
        sql += " AND NOT EXISTS(SELECT 1 FROM product_variants vx WHERE vx.product_id=p.product_id AND vx.stock_qty>0)"
    sort = f.get("sort", "newest")
    sort_sql = {
        "price_asc": "p.price_piasters ASC",
        "price_desc": "p.price_piasters DESC",
        "newest": "p.created_at DESC, p.product_id DESC",
        "best_sellers": "sold_qty DESC, p.created_at DESC",
    }.get(sort, "p.created_at DESC")
    sql += f" ORDER BY {sort_sql}"
    if limit:
        sql += " LIMIT ?"
        params.append(int(limit))
    return db.execute(sql, params).fetchall()


def get_product(db, product_id):
    rows = product_query(db, {"q": ""})
    return next((p for p in rows if int(p["product_id"]) == int(product_id)), None)


def safe_local_path(relative: str) -> Path | None:
    candidate = (STATIC_DIR / relative).resolve()
    try:
        candidate.relative_to(STATIC_DIR.resolve())
        return candidate
    except ValueError:
        return None


def static_response(path: str, start_response):
    relative = path[len("/static/"):] if path.startswith("/static/") else ""
    target = safe_local_path(relative)
    if not target or not target.is_file():
        start_response("404 Not Found", [("Content-Type", "text/plain; charset=utf-8")])
        return [b"Not found"]
    content_type = mimetypes.guess_type(str(target))[0] or "application/octet-stream"
    headers = [("Content-Type", content_type), ("Cache-Control", "public, max-age=3600"), ("X-Content-Type-Options", "nosniff")]
    start_response("200 OK", headers)
    return FileWrapper(open(target, "rb"))


def save_uploaded_image(file_info):
    if not file_info or not file_info.get("data"):
        return None
    data = file_info["data"]
    if len(data) > MAX_UPLOAD_BYTES:
        raise ValueError("Image must be 5 MB or smaller.")
    content_type = file_info.get("content_type", "")
    signatures = {
        "image/jpeg": (b"\xff\xd8\xff", ".jpg"),
        "image/png": (b"\x89PNG\r\n\x1a\n", ".png"),
        "image/webp": (b"RIFF", ".webp"),
    }
    if content_type not in signatures:
        raise ValueError("Only JPEG, PNG and WebP images are accepted.")
    signature, ext = signatures[content_type]
    if not data.startswith(signature) or (content_type == "image/webp" and data[8:12] != b"WEBP"):
        raise ValueError("The uploaded file does not match its image type.")
    UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
    filename = f"{uuid.uuid4().hex}{ext}"
    (UPLOAD_DIR / filename).write_bytes(data)
    return f"/static/uploads/products/{filename}"


def render_page(template_name, context, session, environ, start_response, status="200 OK"):
    user = context.get("user")
    items = context.get("cart_items")
    if items is None:
        # Context may pass db/session to avoid duplicate query; caller supplies cart_count instead.
        items = []
    lang = session.get("lang", "en")
    flashes = session.pop("flashes", [])
    path = environ.get("PATH_INFO", "/")
    active_nav = ""
    if path == "/":
        active_nav = "home"
    elif path == "/catalog":
        filters = context.get("filters", {})
        subcat_id = int_or_none(filters.get("subcategory"))
        category_id = int_or_none(filters.get("category"))
        if subcat_id == 2:
            active_nav = "jerseys"
        else:
            if subcat_id:
                category_id = next((row["category_id"] for row in context.get("subcategories", []) if row["subcategory_id"] == subcat_id), category_id)
            active_nav = f"category-{category_id}" if category_id in range(1, 6) else "shop"
    elif path.startswith("/product/") and context.get("product"):
        product = context["product"]
        active_nav = "jerseys" if product["subcategory_id"] == 2 else f"category-{product['category_id']}"
    base = {
        "active_nav": active_nav,
        "current_url": path + ("?" + environ["QUERY_STRING"] if environ.get("QUERY_STRING") else ""),
        "user": user,
        "lang": lang,
        "dir": "rtl" if lang == "ar" else "ltr",
        "csrf": session["csrf"],
        "t": lambda key: t(key, lang),
        "flashes": flashes,
        "cart_count": context.get("cart_count", 0),
        "money": money,
        "current_path": environ.get("PATH_INFO", "/"),
    }
    base.update(context)
    body = JINJA.get_template(template_name).render(**base).encode("utf-8")
    headers = [
        ("Content-Type", "text/html; charset=utf-8"),
        ("Content-Length", str(len(body))),
        ("Set-Cookie", session_cookie(session, environ)),
        ("X-Content-Type-Options", "nosniff"),
        ("X-Frame-Options", "SAMEORIGIN"),
        ("Referrer-Policy", "strict-origin-when-cross-origin"),
        ("Permissions-Policy", "camera=(), microphone=(), geolocation=()"),
    ]
    start_response(status, headers)
    return [body]


def redirect(location, session, environ, start_response, status="303 See Other"):
    headers = [("Location", location), ("Set-Cookie", session_cookie(session, environ)), ("Content-Length", "0")]
    start_response(status, headers)
    return [b""]


def require_admin(user):
    return bool(user and user["role"] == "admin")


def application(environ, start_response):
    path = unquote(environ.get("PATH_INFO", "/"))
    method = environ.get("REQUEST_METHOD", "GET").upper()
    if path.startswith("/static/"):
        return static_response(path, start_response)
    session = load_session(environ)
    db = connect_db()
    try:
        ensure_session(db, session)
        fields, files = parse_request(environ)
        user = fetch_user(db, session)
        if method == "POST":
            submitted = fields.get("csrf_token", "")
            if not hmac.compare_digest(str(submitted), str(session.get("csrf", ""))):
                flash(session, t("csrf_error", session.get("lang", "en")), "error")
                return redirect(environ.get("HTTP_REFERER", "/"), session, environ, start_response)

        # Language switch is intentionally a GET action; it only changes the signed preference cookie.
        if path in ("/lang/en", "/lang/ar") and method == "GET":
            session["lang"] = path.rsplit("/", 1)[1]
            if user:
                db.execute("UPDATE users SET preferred_language=?,updated_at=CURRENT_TIMESTAMP WHERE user_id=?", (session["lang"], user["user_id"]))
            ref = parse_qs(environ.get("QUERY_STRING", "")).get("next", ["/"])[0]
            if not ref.startswith("/") or ref.startswith("//"):
                ref = "/"
            return redirect(ref, session, environ, start_response)

        current_cart = get_cart_items(db, session, user)
        count = cart_count(db, session, user)
        lang = session.get("lang", "en")

        if path == "/" and method == "GET":
            featured = product_query(db, {"sort": "best_sellers"}, 8)
            newest = product_query(db, {"sort": "newest"}, 8)
            jerseys = product_query(db, {"subcategory": "2", "sort": "newest"})
            categories = db.execute("SELECT * FROM categories ORDER BY category_id").fetchall()
            return render_page("home.html", {"user": user, "cart_count": count, "featured": featured, "newest": newest, "jerseys": jerseys, "categories": categories}, session, environ, start_response)

        if path == "/catalog" and method == "GET":
            query = {k: v[-1] for k, v in parse_qs(environ.get("QUERY_STRING", ""), keep_blank_values=True).items()}
            products = product_query(db, query)
            categories = db.execute("SELECT * FROM categories ORDER BY category_id").fetchall()
            subcategories = db.execute("SELECT * FROM subcategories ORDER BY category_id,subcategory_id").fetchall()
            brands = db.execute("SELECT * FROM brands ORDER BY name").fetchall()
            return render_page("catalog.html", {"user": user, "cart_count": count, "products": products, "categories": categories, "subcategories": subcategories, "brands": brands, "filters": query}, session, environ, start_response)

        match = re.fullmatch(r"/product/(\d+)", path)
        if match and method == "GET":
            product = get_product(db, int(match.group(1)))
            if not product:
                flash(session, "Product not found.", "error")
                return redirect("/catalog", session, environ, start_response)
            variants = db.execute("SELECT * FROM product_variants WHERE product_id=? ORDER BY size,color", (product["product_id"],)).fetchall()
            images = db.execute("SELECT * FROM product_images WHERE product_id=? ORDER BY is_primary DESC,sort_order,image_id", (product["product_id"],)).fetchall()
            related = product_query(db, {"subcategory": str(product["subcategory_id"]), "sort": "best_sellers"}, 4)
            related = [p for p in related if p["product_id"] != product["product_id"]]
            return render_page("product.html", {"user": user, "cart_count": count, "product": product, "variants": variants, "images": images, "related": related}, session, environ, start_response)

        if path == "/cart" and method == "GET":
            return render_page("cart.html", {"user": user, "cart_count": count, "items": current_cart, "subtotal": cart_total(current_cart)}, session, environ, start_response)

        if path == "/cart/add" and method == "POST":
            variant_id = int_or_none(fields.get("variant_id"))
            qty = int_or_none(fields.get("quantity")) or 1
            variant = db.execute("SELECT pv.*,p.is_active,p.name_en FROM product_variants pv JOIN products p ON p.product_id=pv.product_id WHERE pv.variant_id=?", (variant_id,)).fetchone() if variant_id else None
            if not variant or not variant["is_active"]:
                flash(session, "Please choose a valid product option.", "error")
            elif qty < 1 or qty > int(variant["stock_qty"]):
                flash(session, f"Only {variant['stock_qty']} unit(s) are currently available.", "error")
            else:
                if user:
                    existing = db.execute("SELECT * FROM cart_items WHERE user_id=? AND variant_id=?", (user["user_id"], variant_id)).fetchone()
                else:
                    existing = db.execute("SELECT * FROM cart_items WHERE user_id IS NULL AND session_key=? AND variant_id=?", (session["sid"], variant_id)).fetchone()
                new_qty = qty + int(existing["quantity"]) if existing else qty
                if new_qty > int(variant["stock_qty"]):
                    flash(session, f"Your cart quantity would exceed available stock ({variant['stock_qty']}).", "error")
                elif existing:
                    db.execute("UPDATE cart_items SET quantity=?,updated_at=CURRENT_TIMESTAMP WHERE cart_item_id=?", (new_qty, existing["cart_item_id"]))
                    flash(session, "Cart updated.", "success")
                else:
                    db.execute("INSERT INTO cart_items(session_key,user_id,variant_id,quantity) VALUES (?,?,?,?)", (session["sid"], user["user_id"] if user else None, variant_id, qty))
                    flash(session, "Added to cart.", "success")
            return redirect(environ.get("HTTP_REFERER", "/catalog"), session, environ, start_response)

        if path == "/cart/update" and method == "POST":
            item_id = int_or_none(fields.get("cart_item_id")); qty = int_or_none(fields.get("quantity"))
            if item_id:
                if user:
                    item = db.execute("SELECT ci.*,pv.stock_qty FROM cart_items ci JOIN product_variants pv ON pv.variant_id=ci.variant_id WHERE ci.cart_item_id=? AND ci.user_id=?", (item_id, user["user_id"])).fetchone()
                else:
                    item = db.execute("SELECT ci.*,pv.stock_qty FROM cart_items ci JOIN product_variants pv ON pv.variant_id=ci.variant_id WHERE ci.cart_item_id=? AND ci.user_id IS NULL AND ci.session_key=?", (item_id, session["sid"])).fetchone()
                if item:
                    if qty is None or qty <= 0:
                        db.execute("DELETE FROM cart_items WHERE cart_item_id=?", (item_id,))
                        flash(session, "Item removed.", "success")
                    elif qty > item["stock_qty"]:
                        flash(session, f"Only {item['stock_qty']} unit(s) are available.", "error")
                    else:
                        db.execute("UPDATE cart_items SET quantity=?,updated_at=CURRENT_TIMESTAMP WHERE cart_item_id=?", (qty, item_id))
                        flash(session, "Cart quantity updated.", "success")
            return redirect("/cart", session, environ, start_response)

        if path == "/cart/remove" and method == "POST":
            item_id = int_or_none(fields.get("cart_item_id"))
            if item_id:
                if user:
                    db.execute("DELETE FROM cart_items WHERE cart_item_id=? AND user_id=?", (item_id, user["user_id"]))
                else:
                    db.execute("DELETE FROM cart_items WHERE cart_item_id=? AND user_id IS NULL AND session_key=?", (item_id, session["sid"]))
            flash(session, "Item removed from cart.", "success")
            return redirect("/cart", session, environ, start_response)

        if path == "/register":
            if method == "POST":
                name = fields.get("full_name", "").strip(); email = fields.get("email", "").strip().lower()
                phone = fields.get("phone", "").strip(); password = fields.get("password", ""); confirm = fields.get("confirm_password", "")
                if len(name) < 2 or not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email):
                    flash(session, "Enter a valid name and email address.", "error")
                elif len(password) < 8:
                    flash(session, "Password must contain at least 8 characters.", "error")
                elif password != confirm:
                    flash(session, "Passwords do not match.", "error")
                else:
                    try:
                        cursor = db.execute("INSERT INTO users(full_name,email,phone,password_hash,role,preferred_language) VALUES (?,?,?,?, 'customer',?)", (name,email,phone,password_hash(password),lang))
                        old_sid = session["sid"]
                        session["user_id"] = cursor.lastrowid
                        migrate_guest_cart(db, session, cursor.lastrowid)
                        revoke_session(db, old_sid)
                        session["sid"] = uuid.uuid4().hex
                        session["csrf"] = secrets.token_urlsafe(24)
                        flash(session, "Account created. You are now signed in.", "success")
                        return redirect("/account", session, environ, start_response)
                    except pymysql.err.IntegrityError:
                        flash(session, "An account with this email already exists.", "error")
            return render_page("auth.html", {"user": user, "cart_count": count, "mode": "register"}, session, environ, start_response)

        if path == "/login":
            if method == "POST":
                email = fields.get("email", "").strip().lower(); password = fields.get("password", "")
                account = db.execute("SELECT * FROM users WHERE email=? AND is_active=1", (email,)).fetchone()
                if not account or not verify_password(password, account["password_hash"]):
                    flash(session, "Email or password is incorrect.", "error")
                else:
                    old_sid = session["sid"]
                    session["user_id"] = account["user_id"]
                    session["lang"] = account["preferred_language"] or lang
                    migrate_guest_cart(db, session, account["user_id"])
                    revoke_session(db, old_sid)
                    session["sid"] = uuid.uuid4().hex
                    session["csrf"] = secrets.token_urlsafe(24)
                    flash(session, "Welcome back.", "success")
                    nxt = fields.get("next", "/account")
                    if not nxt.startswith("/") or nxt.startswith("//"):
                        nxt = "/account"
                    return redirect(nxt, session, environ, start_response)
            return render_page("auth.html", {"user": user, "cart_count": count, "mode": "login", "next": parse_qs(environ.get("QUERY_STRING", "")).get("next", [""])[-1]}, session, environ, start_response)

        if path == "/logout" and method == "POST":
            revoke_session(db, session["sid"])
            session["sid"] = uuid.uuid4().hex
            session["user_id"] = None
            session["csrf"] = secrets.token_urlsafe(24)
            flash(session, "You have been logged out.", "success")
            return redirect("/", session, environ, start_response)

        if path in ("/account", "/profile"):
            if not user:
                return redirect("/login?next=%2Faccount", session, environ, start_response)
            if method == "POST":
                name = fields.get("full_name", "").strip(); phone = fields.get("phone", "").strip()
                address = fields.get("address", "").strip(); city = fields.get("city", "").strip()
                if len(name) < 2:
                    flash(session, "Please enter your full name.", "error")
                else:
                    db.execute("UPDATE users SET full_name=?,phone=?,address=?,city=?,updated_at=CURRENT_TIMESTAMP WHERE user_id=?", (name,phone,address,city,user["user_id"]))
                    flash(session, "Profile saved.", "success")
                    return redirect("/account", session, environ, start_response)
            user = fetch_user(db, session)
            return render_page("account.html", {"user": user, "cart_count": count}, session, environ, start_response)

        if path == "/account/password" and method == "POST":
            if not user:
                return redirect("/login", session, environ, start_response)
            current_password=fields.get("current_password", "")
            new_password=fields.get("new_password", "")
            confirm_password=fields.get("confirm_password", "")
            if not verify_password(current_password, user["password_hash"]):
                flash(session, "Current password is incorrect.", "error")
            elif len(new_password) < 8:
                flash(session, "New password must contain at least 8 characters.", "error")
            elif new_password != confirm_password:
                flash(session, "New passwords do not match.", "error")
            else:
                old_sid=session["sid"]
                db.execute("UPDATE users SET password_hash=?,updated_at=CURRENT_TIMESTAMP WHERE user_id=?", (password_hash(new_password), user["user_id"]))
                revoke_session(db, old_sid)
                session["sid"]=uuid.uuid4().hex
                session["csrf"]=secrets.token_urlsafe(24)
                flash(session, "Password updated. Your previous session has been rotated.", "success")
            return redirect("/account", session, environ, start_response)

        if path == "/orders" and method == "GET":
            if not user:
                return redirect("/login?next=%2Forders", session, environ, start_response)
            orders = db.execute("SELECT * FROM orders WHERE user_id=? ORDER BY created_at DESC", (user["user_id"],)).fetchall()
            return render_page("orders.html", {"user": user, "cart_count": count, "orders": orders}, session, environ, start_response)

        match = re.fullmatch(r"/orders/(\d+)", path)
        if match and method == "GET":
            if not user:
                return redirect("/login", session, environ, start_response)
            order = db.execute("SELECT * FROM orders WHERE order_id=? AND user_id=?", (int(match.group(1)), user["user_id"])).fetchone()
            if not order:
                flash(session, "Order not found.", "error")
                return redirect("/orders", session, environ, start_response)
            items = db.execute("SELECT * FROM order_items WHERE order_id=?", (order["order_id"],)).fetchall()
            return render_page("order_detail.html", {"user": user, "cart_count": count, "order": order, "items": items}, session, environ, start_response)

        if path == "/checkout":
            if not user:
                return redirect("/login?next=%2Fcheckout", session, environ, start_response)
            if method == "GET":
                items = get_cart_items(db, session, user)
                return render_page("checkout.html", {"user": user, "cart_count": count, "items": items, "subtotal": cart_total(items)}, session, environ, start_response)
            # Atomic checkout: inventory, order, order lines, promo redemption and cart clearing commit together.
            try:
                name = fields.get("full_name", user["full_name"]).strip()
                phone = fields.get("phone", user["phone"] or "").strip()
                address = fields.get("address", user["address"] or "").strip()
                city = fields.get("city", user["city"] or "").strip()
                payment_method = fields.get("payment_method", "cash_on_delivery")
                promo_text = fields.get("promo_code", "").strip().upper()
                if not all([name, phone, address, city]):
                    raise ValueError("Name, phone, delivery address and city are required.")
                if payment_method not in ("cash_on_delivery", "simulated_card"):
                    raise ValueError("Invalid payment method.")
                db.execute("BEGIN IMMEDIATE")
                items = get_cart_items(db, session, user)
                if not items:
                    raise ValueError("Your cart is empty.")
                subtotal = 0
                for item in items:
                    if not item["is_active"] or item["stock_qty"] < item["quantity"]:
                        raise ValueError(f"Insufficient stock for {item['name_en']}. Please update your cart.")
                    subtotal += int(item["price_piasters"]) * int(item["quantity"])
                promo = None; discount = 0
                if promo_text:
                    promo = db.execute("SELECT * FROM promo_codes WHERE code=? AND is_active=1", (promo_text,)).fetchone()
                    if not promo:
                        raise ValueError("Promo code is invalid or inactive.")
                    now = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
                    if promo["starts_at"] and promo["starts_at"] > now:
                        raise ValueError("This promo code is not active yet.")
                    if promo["expires_at"] and promo["expires_at"] < now:
                        raise ValueError("This promo code has expired.")
                    if promo["usage_limit"] is not None and promo["used_count"] >= promo["usage_limit"]:
                        raise ValueError("This promo code has reached its usage limit.")
                    if subtotal < promo["minimum_order_piasters"]:
                        raise ValueError(f"Minimum order for this code is {money(promo['minimum_order_piasters'])}.")
                    discount = int(subtotal * promo["discount_value"] / 100) if promo["discount_type"] == "percentage" else int(promo["discount_value"])
                    discount = min(discount, subtotal)
                total = subtotal - discount
                order_number = f"AHAM-{datetime.now().strftime('%Y%m%d')}-{secrets.token_hex(3).upper()}"
                payment_status = "paid" if payment_method == "simulated_card" else "pending"
                cur = db.execute("""INSERT INTO orders(order_number,user_id,customer_name,customer_email,customer_phone,shipping_address,shipping_city,subtotal_piasters,discount_piasters,total_piasters,promo_code_id,status,payment_method,payment_status)
                    VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)""", (order_number,user["user_id"],name,user["email"],phone,address,city,subtotal,discount,total,promo["promo_code_id"] if promo else None,"confirmed" if payment_status=="paid" else "processing",payment_method,payment_status))
                order_id = cur.lastrowid
                for item in items:
                    line_total = int(item["price_piasters"]) * int(item["quantity"])
                    variant_label = f"{item['size']} / {item['color']}"
                    db.execute("INSERT INTO order_items(order_id,product_id,variant_id,product_name_snapshot,variant_snapshot,quantity,unit_price_piasters,line_total_piasters) VALUES (?,?,?,?,?,?,?,?)", (order_id,item["product_id"],item["variant_id"],item["name_en"],variant_label,item["quantity"],item["price_piasters"],line_total))
                    db.execute("UPDATE product_variants SET stock_qty=stock_qty-? WHERE variant_id=?", (item["quantity"],item["variant_id"]))
                    db.execute("INSERT INTO stock_movements(variant_id,movement_type,quantity_change,reference_type,reference_id,note) VALUES (?,?,?,?,?,?)", (item["variant_id"],"sale",-int(item["quantity"]),"order",order_id,"Checkout stock deduction"))
                if promo:
                    db.execute("UPDATE promo_codes SET used_count=used_count+1 WHERE promo_code_id=?", (promo["promo_code_id"],))
                    db.execute("INSERT INTO promo_redemptions(promo_code_id,user_id,order_id) VALUES (?,?,?)", (promo["promo_code_id"],user["user_id"],order_id))
                db.execute("DELETE FROM cart_items WHERE user_id=?", (user["user_id"],))
                db.execute("COMMIT")
                flash(session, t("order_success", lang), "success")
                return redirect(f"/orders/{order_id}", session, environ, start_response)
            except Exception as exc:
                if db.in_transaction:
                    db.execute("ROLLBACK")
                flash(session, str(exc), "error")
                return redirect("/checkout", session, environ, start_response)

        if path == "/contact":
            if method == "POST":
                name=fields.get("name","").strip(); email=fields.get("email","").strip(); subject=fields.get("subject","").strip(); message=fields.get("message","").strip()
                if not all([name,email,subject,message]) or not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email):
                    flash(session, "Complete all fields with a valid email address.", "error")
                else:
                    db.execute("INSERT INTO contact_messages(name,email,subject,message) VALUES (?,?,?,?)", (name,email,subject,message))
                    flash(session, "Your message has been received.", "success")
                    return redirect("/contact", session, environ, start_response)
            return render_page("contact.html", {"user": user, "cart_count": count}, session, environ, start_response)

        if path == "/about" and method == "GET":
            return render_page("about.html", {"user": user, "cart_count": count}, session, environ, start_response)

        # Admin routes
        if path.startswith("/admin"):
            if not require_admin(user):
                flash(session, t("admin_only", lang), "error")
                return redirect("/login", session, environ, start_response)
            if path == "/admin" and method == "GET":
                metrics = {
                    "products": db.execute("SELECT COUNT(*) n FROM products WHERE is_active=1").fetchone()["n"],
                    "customers": db.execute("SELECT COUNT(*) n FROM users WHERE role='customer'").fetchone()["n"],
                    "sales": db.execute("SELECT COALESCE(SUM(total_piasters),0) n FROM orders WHERE payment_status='paid' AND status<>'cancelled'").fetchone()["n"],
                    "pending_suppliers": db.execute("SELECT COUNT(*) n FROM supplier_orders WHERE status='pending'").fetchone()["n"],
                }
                low_stock = db.execute("SELECT p.product_id,p.name_en,COALESCE(SUM(v.stock_qty),0) stock FROM products p LEFT JOIN product_variants v ON v.product_id=p.product_id WHERE p.is_active=1 GROUP BY p.product_id HAVING stock<=2 ORDER BY stock,p.name_en LIMIT 8").fetchall()
                recent_orders = db.execute("SELECT order_id,order_number,customer_name,total_piasters,status,payment_status,created_at FROM orders ORDER BY created_at DESC LIMIT 8").fetchall()
                products = product_query(db, {"sort":"newest"}, 12)
                return render_page("admin.html", {"user":user,"cart_count":count,"metrics":metrics,"low_stock":low_stock,"recent_orders":recent_orders,"products":products}, session,environ,start_response)

            if path == "/admin/products/new" and method == "GET":
                return admin_product_form(db, None, user, count, session, environ, start_response)
            match = re.fullmatch(r"/admin/products/(\d+)/edit", path)
            if match and method == "GET":
                return admin_product_form(db, int(match.group(1)), user, count, session, environ, start_response)
            if path in ("/admin/products/new",) or re.fullmatch(r"/admin/products/\d+/edit", path):
                if method == "POST":
                    return save_product(db, fields, files, user, count, session, environ, start_response, path)
            match = re.fullmatch(r"/admin/products/(\d+)/deactivate", path)
            if match and method == "POST":
                db.execute("UPDATE products SET is_active=0,updated_at=CURRENT_TIMESTAMP WHERE product_id=?", (int(match.group(1)),))
                flash(session, "Product deactivated.", "success")
                return redirect("/admin", session, environ, start_response)

            if path == "/admin/categories" and method == "GET":
                categories = db.execute("SELECT * FROM categories ORDER BY category_id").fetchall()
                subcategories = db.execute("SELECT sc.*,c.name_en AS category_name FROM subcategories sc JOIN categories c ON c.category_id=sc.category_id ORDER BY c.category_id,sc.subcategory_id").fetchall()
                brands = db.execute("SELECT * FROM brands ORDER BY name").fetchall()
                return render_page("categories.html", {"user":user,"cart_count":count,"categories":categories,"subcategories":subcategories,"brands":brands}, session,environ,start_response)
            if path == "/admin/categories" and method == "POST":
                try:
                    action = fields.get("action", "")
                    if action == "add_category":
                        name_en=fields.get("name_en","").strip(); name_ar=fields.get("name_ar","").strip()
                        if not name_en or not name_ar: raise ValueError("Category names are required in both languages.")
                        db.execute("INSERT INTO categories(name_en,name_ar) VALUES (?,?)", (name_en, name_ar))
                    elif action == "add_subcategory":
                        name_en=fields.get("name_en","").strip(); name_ar=fields.get("name_ar","").strip()
                        if not name_en or not name_ar: raise ValueError("Subcategory names are required in both languages.")
                        db.execute("INSERT INTO subcategories(category_id,name_en,name_ar) VALUES (?,?,?)", (int(fields.get("category_id","0")), name_en, name_ar))
                    elif action == "add_brand":
                        brand_name=fields.get("brand_name","").strip()
                        if not brand_name: raise ValueError("Brand name is required.")
                        db.execute("INSERT INTO brands(name,website_url) VALUES (?,?)", (brand_name, fields.get("website_url","").strip() or None))
                    elif action == "edit_category":
                        db.execute("UPDATE categories SET name_en=?,name_ar=? WHERE category_id=?", (fields.get("name_en","").strip(), fields.get("name_ar","").strip(), int(fields.get("category_id","0"))))
                    elif action == "edit_subcategory":
                        db.execute("UPDATE subcategories SET category_id=?,name_en=?,name_ar=? WHERE subcategory_id=?", (int(fields.get("category_id","0")), fields.get("name_en","").strip(), fields.get("name_ar","").strip(), int(fields.get("subcategory_id","0"))))
                    elif action == "edit_brand":
                        db.execute("UPDATE brands SET name=?,website_url=? WHERE brand_id=?", (fields.get("brand_name","").strip(), fields.get("website_url","").strip() or None, int(fields.get("brand_id","0"))))
                    else:
                        raise ValueError("Choose a valid category-management action.")
                    flash(session, "Catalog taxonomy saved.", "success")
                except Exception as exc:
                    flash(session, str(exc), "error")
                return redirect("/admin/categories",session,environ,start_response)

            if path == "/admin/suppliers" and method == "GET":
                suppliers = db.execute("SELECT * FROM suppliers ORDER BY supplier_name").fetchall()
                supplier_orders = db.execute("SELECT so.*,s.supplier_name FROM supplier_orders so JOIN suppliers s ON s.supplier_id=so.supplier_id ORDER BY so.created_at DESC").fetchall()
                variants = db.execute("SELECT pv.variant_id,pv.size,pv.color,p.sku,p.name_en,COALESCE((SELECT SUM(stock_qty) FROM product_variants vv WHERE vv.product_id=p.product_id),0) total_stock FROM product_variants pv JOIN products p ON p.product_id=pv.product_id WHERE p.is_active=1 ORDER BY p.name_en,pv.size").fetchall()
                movements = db.execute("SELECT sm.*,pv.size,pv.color,pv.sku,p.name_en FROM stock_movements sm JOIN product_variants pv ON pv.variant_id=sm.variant_id JOIN products p ON p.product_id=pv.product_id ORDER BY sm.created_at DESC,sm.stock_movement_id DESC LIMIT 40").fetchall()
                return render_page("suppliers.html", {"user":user,"cart_count":count,"suppliers":suppliers,"supplier_orders":supplier_orders,"variants":variants,"movements":movements}, session,environ,start_response)
            if path == "/admin/suppliers" and method == "POST":
                name=fields.get("supplier_name","").strip(); email=fields.get("email","").strip(); phone=fields.get("phone","").strip(); address=fields.get("address","").strip()
                if len(name)<2:
                    flash(session,"Supplier name is required.","error")
                else:
                    db.execute("INSERT INTO suppliers(supplier_name,email,phone,address) VALUES (?,?,?,?)",(name,email,phone,address))
                    flash(session,"Supplier added.","success")
                return redirect("/admin/suppliers",session,environ,start_response)
            match=re.fullmatch(r"/admin/suppliers/(\d+)/edit",path)
            if match and method == "POST":
                supplier_id=int(match.group(1))
                name=fields.get("supplier_name", "").strip()
                if len(name)<2:
                    flash(session,"Supplier name is required.","error")
                else:
                    db.execute("UPDATE suppliers SET supplier_name=?,email=?,phone=?,address=? WHERE supplier_id=?",(name,fields.get("email","").strip(),fields.get("phone","").strip(),fields.get("address","").strip(),supplier_id))
                    flash(session,"Supplier details updated.","success")
                return redirect("/admin/suppliers",session,environ,start_response)

            if path == "/admin/supplier-orders/new" and method == "POST":
                try:
                    supplier_id=int(fields.get("supplier_id","")); lines=[]
                    for line in fields.get("items","1|1|0").splitlines():
                        if not line.strip(): continue
                        parts=[x.strip() for x in line.split("|")]
                        if len(parts)!=3: raise ValueError("Each supplier line must be variant_id | quantity | unit_cost_EGP.")
                        variant_id,qty=int(parts[0]),int(parts[1]); cost=egp_to_piasters(parts[2]) if parts[2] else 0
                        if qty<1: raise ValueError("Supplier quantities must be positive.")
                        lines.append((variant_id,qty,cost))
                    if not lines: raise ValueError("Add at least one supplier order line.")
                    db.execute("BEGIN IMMEDIATE")
                    po_number=f"PO-{datetime.now().strftime('%Y%m%d')}-{secrets.token_hex(3).upper()}"
                    cur=db.execute("INSERT INTO supplier_orders(supplier_order_number,supplier_id,status,notes) VALUES (?,?, 'pending',?)",(po_number,supplier_id,fields.get("notes","")))
                    for variant_id,qty,cost in lines:
                        if not db.execute("SELECT 1 FROM product_variants WHERE variant_id=?",(variant_id,)).fetchone(): raise ValueError(f"Variant {variant_id} does not exist.")
                        db.execute("INSERT INTO supplier_order_items(supplier_order_id,variant_id,quantity_ordered,unit_cost_piasters) VALUES (?,?,?,?)",(cur.lastrowid,variant_id,qty,cost))
                    db.execute("COMMIT")
                    flash(session,"Supplier order created.","success")
                except Exception as exc:
                    if db.in_transaction: db.execute("ROLLBACK")
                    flash(session,str(exc),"error")
                return redirect("/admin/suppliers",session,environ,start_response)
            match=re.fullmatch(r"/admin/supplier-orders/(\d+)/receive",path)
            if match and method=="POST":
                order_id=int(match.group(1))
                try:
                    db.execute("BEGIN IMMEDIATE")
                    po=db.execute("SELECT * FROM supplier_orders WHERE supplier_order_id=?",(order_id,)).fetchone()
                    if not po or po["status"]!="pending": raise ValueError("Only pending supplier orders can be received.")
                    lines=db.execute("SELECT * FROM supplier_order_items WHERE supplier_order_id=?",(order_id,)).fetchall()
                    for line in lines:
                        variant=db.execute("SELECT * FROM product_variants WHERE variant_id=?",(line["variant_id"],)).fetchone()
                        if not variant or int(line["quantity_ordered"]) < 1:
                            raise ValueError("Supplier order contains an invalid variant or quantity.")
                    for line in lines:
                        db.execute("UPDATE product_variants SET stock_qty=stock_qty+? WHERE variant_id=?",(line["quantity_ordered"],line["variant_id"]))
                        db.execute("INSERT INTO stock_movements(variant_id,movement_type,quantity_change,reference_type,reference_id,note) VALUES (?,?,?,?,?,?)",(line["variant_id"],"supplier_receipt",line["quantity_ordered"],"supplier_order",order_id,"Supplier delivery received"))
                    db.execute("UPDATE supplier_orders SET status='received',received_at=CURRENT_TIMESTAMP WHERE supplier_order_id=?",(order_id,))
                    db.execute("COMMIT")
                    flash(session,"Supplier order received and stock updated.","success")
                except Exception as exc:
                    if db.in_transaction: db.execute("ROLLBACK")
                    flash(session,str(exc),"error")
                return redirect("/admin/suppliers",session,environ,start_response)

            if path == "/admin/promos" and method == "GET":
                promos=db.execute("SELECT * FROM promo_codes ORDER BY created_at DESC").fetchall()
                return render_page("promos.html",{"user":user,"cart_count":count,"promos":promos},session,environ,start_response)
            if path == "/admin/promos" and method == "POST":
                try:
                    code=fields.get("code","").strip().upper(); dtype=fields.get("discount_type","percentage"); val=int(fields.get("discount_value","0")); minimum=egp_to_piasters(fields.get("minimum_order","0.01")) if float(fields.get("minimum_order","0") or 0)>0 else 0
                    usage=int(fields.get("usage_limit")) if fields.get("usage_limit") else None
                    if not re.fullmatch(r"[A-Z0-9_-]{3,24}",code): raise ValueError("Promo code must be 3–24 letters, numbers, _ or -.")
                    if dtype not in ("percentage","fixed") or val<=0 or (dtype=="percentage" and val>100): raise ValueError("Invalid discount value.")
                    if dtype=="fixed": val*=100  # form value is EGP; DB fixed value is piasters
                    starts_at=(fields.get("starts_at") or "").replace("T", " ") or None
                    expires_at=(fields.get("expires_at") or "").replace("T", " ") or None
                    db.execute("INSERT INTO promo_codes(code,discount_type,discount_value,minimum_order_piasters,starts_at,expires_at,usage_limit,is_active) VALUES (?,?,?,?,?,?,?,1)",(code,dtype,val,minimum,starts_at,expires_at,usage))
                    flash(session,"Promo code created.","success")
                except Exception as exc:
                    flash(session,str(exc),"error")
                return redirect("/admin/promos",session,environ,start_response)
            match=re.fullmatch(r"/admin/promos/(\d+)/edit",path)
            if match and method == "POST":
                promo_id=int(match.group(1))
                try:
                    existing=db.execute("SELECT * FROM promo_codes WHERE promo_code_id=?",(promo_id,)).fetchone()
                    if not existing: raise ValueError("Promo code was not found.")
                    code=fields.get("code","").strip().upper(); dtype=fields.get("discount_type","percentage"); val=int(fields.get("discount_value","0"))
                    minimum=egp_to_piasters(fields.get("minimum_order","0.01")) if float(fields.get("minimum_order","0") or 0)>0 else 0
                    usage=int(fields.get("usage_limit")) if fields.get("usage_limit") else None
                    if not re.fullmatch(r"[A-Z0-9_-]{3,24}",code): raise ValueError("Promo code must be 3–24 letters, numbers, _ or -.")
                    if dtype not in ("percentage","fixed") or val<=0 or (dtype=="percentage" and val>100): raise ValueError("Invalid discount value.")
                    if dtype=="fixed": val*=100
                    if usage is not None and usage<existing["used_count"]: raise ValueError("Usage limit cannot be lower than the number of times this code has already been used.")
                    starts_at=(fields.get("starts_at") or "").replace("T"," ").strip() or None
                    expires_at=(fields.get("expires_at") or "").replace("T"," ").strip() or None
                    if starts_at and expires_at and starts_at>=expires_at: raise ValueError("Expiry must be later than the start date.")
                    db.execute("UPDATE promo_codes SET code=?,discount_type=?,discount_value=?,minimum_order_piasters=?,starts_at=?,expires_at=?,usage_limit=? WHERE promo_code_id=?",(code,dtype,val,minimum,starts_at,expires_at,usage,promo_id))
                    flash(session,"Promo code updated.","success")
                except Exception as exc:
                    flash(session,str(exc),"error")
                return redirect("/admin/promos",session,environ,start_response)

            match=re.fullmatch(r"/admin/promos/(\d+)/toggle",path)
            if match and method=="POST":
                db.execute("UPDATE promo_codes SET is_active=CASE WHEN is_active=1 THEN 0 ELSE 1 END WHERE promo_code_id=?",(int(match.group(1)),))
                flash(session,"Promo code status updated.","success")
                return redirect("/admin/promos",session,environ,start_response)

            if path == "/admin/reports" and method == "GET":
                total_sales=db.execute("SELECT COALESCE(SUM(total_piasters),0) n FROM orders WHERE payment_status='paid' AND status<>'cancelled'").fetchone()["n"]
                top_customers=db.execute("SELECT u.full_name,u.email,COUNT(o.order_id) orders_count,COALESCE(SUM(o.total_piasters),0) total FROM users u JOIN orders o ON o.user_id=u.user_id WHERE o.payment_status='paid' AND o.status<>'cancelled' GROUP BY u.user_id ORDER BY total DESC LIMIT 8").fetchall()
                best_sellers=db.execute("SELECT p.name_en,p.name_ar,SUM(oi.quantity) units, SUM(oi.line_total_piasters) revenue FROM order_items oi JOIN products p ON p.product_id=oi.product_id JOIN orders o ON o.order_id=oi.order_id WHERE o.payment_status='paid' AND o.status<>'cancelled' GROUP BY p.product_id ORDER BY units DESC LIMIT 8").fetchall()
                pending=db.execute("SELECT so.supplier_order_number,s.supplier_name,so.created_at FROM supplier_orders so JOIN suppliers s ON s.supplier_id=so.supplier_id WHERE so.status='pending' ORDER BY so.created_at").fetchall()
                promo_usage=db.execute("SELECT code,used_count,usage_limit,is_active FROM promo_codes ORDER BY used_count DESC").fetchall()
                return render_page("reports.html",{"user":user,"cart_count":count,"total_sales":total_sales,"top_customers":top_customers,"best_sellers":best_sellers,"pending":pending,"promo_usage":promo_usage},session,environ,start_response)

        flash(session, "Page not found.", "error")
        return redirect("/", session, environ, start_response, "302 Found")
    except ValueError as exc:
        flash(session, str(exc), "error")
        return redirect(environ.get("HTTP_REFERER", "/"), session, environ, start_response)
    except Exception as exc:
        # Log server-side details; do not expose stack traces or credentials to visitors.
        print(f"[SPORTS_STORE_ERROR] {type(exc).__name__}: {exc}")
        flash(session, "Something went wrong. Please try again.", "error")
        return redirect("/", session, environ, start_response, "302 Found")
    finally:
        db.close()


def admin_product_form(db, product_id, user, count, session, environ, start_response):
    product = None
    variant_rows = [{"size": "One Size", "color": "Default", "stock_qty": ""}]
    image_url = ""
    gallery_images = []
    if product_id:
        product = db.execute("SELECT p.*, (SELECT image_url FROM product_images pi WHERE pi.product_id=p.product_id ORDER BY pi.is_primary DESC,pi.image_id LIMIT 1) image_url, (SELECT source_page FROM product_images pi WHERE pi.product_id=p.product_id ORDER BY pi.is_primary DESC,pi.image_id LIMIT 1) source_page FROM products p WHERE p.product_id=?", (product_id,)).fetchone()
        if not product:
            flash(session, "Product not found.", "error")
            return redirect("/admin", session, environ, start_response)
        variants = db.execute("SELECT size,color,stock_qty FROM product_variants WHERE product_id=? ORDER BY size,color", (product_id,)).fetchall()
        variant_rows = variants
        image_url = product["image_url"] or ""
        gallery_images = db.execute("SELECT * FROM product_images WHERE product_id=? AND is_primary=0 ORDER BY sort_order,image_id", (product_id,)).fetchall()
    categories = db.execute("SELECT * FROM categories ORDER BY category_id").fetchall()
    subcategories = db.execute("SELECT * FROM subcategories ORDER BY category_id,subcategory_id").fetchall()
    brands = db.execute("SELECT * FROM brands ORDER BY name").fetchall()
    suppliers = db.execute("SELECT * FROM suppliers ORDER BY supplier_name").fetchall()
    return render_page("product_form.html", {"user":user,"cart_count":count,"product":product,"categories":categories,"subcategories":subcategories,"brands":brands,"suppliers":suppliers,"variant_rows":variant_rows,"image_url":image_url,"gallery_images":gallery_images}, session,environ,start_response)


def save_product(db, fields, files, user, count, session, environ, start_response, path):
    match = re.fullmatch(r"/admin/products/(\d+)/edit", path)
    product_id = int(match.group(1)) if match else None
    try:
        name_en=fields.get("name_en","").strip(); name_ar=fields.get("name_ar","").strip()
        if len(name_en)<2 or len(name_ar)<2: raise ValueError("Product name is required in English and Arabic.")
        sku=fields.get("sku","").strip().upper() or f"AHAM-{secrets.token_hex(4).upper()}"
        if not re.fullmatch(r"[A-Z0-9_-]{3,40}", sku): raise ValueError("SKU must contain 3–40 letters, numbers, hyphens or underscores.")
        category_id=int(fields.get("category_id","0")); subcategory_id=int(fields.get("subcategory_id","0"))
        subcat=db.execute("SELECT category_id FROM subcategories WHERE subcategory_id=?",(subcategory_id,)).fetchone()
        if not subcat or subcat["category_id"]!=category_id: raise ValueError("Choose a subcategory belonging to the selected category.")
        brand_id=int_or_none(fields.get("brand_id")); supplier_id=int_or_none(fields.get("supplier_id"))
        price=egp_to_piasters(fields.get("price_egp","0"))
        compare=egp_to_piasters(fields.get("compare_at_egp","")) if fields.get("compare_at_egp","").strip() else None
        if compare is not None and compare < price: raise ValueError("Compare-at price must be greater than or equal to the selling price.")
        basis=fields.get("price_basis","demonstration")
        if basis not in ("demonstration","verified"): raise ValueError("Invalid price basis.")
        variants=[]; seen=set()
        row_ids = sorted(key.removeprefix("variant_stock_") for key in fields if re.fullmatch(r"variant_stock_\d+", key))
        if row_ids:
            rows = [[fields.get(f"variant_size_{i}", ""), fields.get(f"variant_color_{i}", ""), fields.get(f"variant_stock_{i}", "")] for i in row_ids]
        else:
            # Backward-compatible API for the original variant text submission.
            rows = [line.split("|") for line in fields.get("variants", "").splitlines() if line.strip()]
        for row in rows:
            parts = [x.strip() for x in row]
            if len(parts) != 3: raise ValueError("Each variant must include size, color and Stock Quantity.")
            if not re.fullmatch(r"[0-9]+", parts[2]): raise ValueError("Stock Quantity must be a non-negative whole number.")
            size,color=parts[0],parts[1]; stock=int(parts[2])
            if not size or not color or stock<0: raise ValueError("Variant size/color are required and stock must be a non-negative whole number.")
            key=(size.lower(),color.lower())
            if key in seen: raise ValueError("Duplicate size/color variant.")
            seen.add(key); variants.append((size,color,stock))
        if not variants: raise ValueError("Add at least one size/color variant.")
        image_path=save_uploaded_image(files.get("image")) if files.get("image") else None
        image_url=image_path or fields.get("image_url","").strip()
        gallery_urls=[line.strip() for line in fields.get("gallery_urls","").splitlines() if line.strip()]
        gallery_uploads=files.get("gallery_images", [])
        if isinstance(gallery_uploads, dict): gallery_uploads=[gallery_uploads]
        gallery_paths=[save_uploaded_image(upload) for upload in gallery_uploads]
        if any(not (u.startswith("https://") or u.startswith("http://")) for u in gallery_urls):
            raise ValueError("Gallery image URLs must start with http:// or https://.")
        if not image_url and not product_id: raise ValueError("A product image URL or uploaded image is required.")
        if image_url and not (image_url.startswith("https://") or image_url.startswith("http://") or image_url.startswith("/static/uploads/products/")):
            raise ValueError("Main image must be an HTTP(S) URL or a locally uploaded product image.")
        source_page=fields.get("source_page","").strip()
        price_source_url=fields.get("price_source_url","").strip()
        if source_page and not (source_page.startswith("https://") or source_page.startswith("http://")):
            raise ValueError("Image source page must be an HTTP(S) URL.")
        if price_source_url and not (price_source_url.startswith("https://") or price_source_url.startswith("http://")):
            raise ValueError("Price source page must be an HTTP(S) URL.")
        db.execute("BEGIN IMMEDIATE")
        if product_id:
            db.execute("UPDATE products SET sku=?,name_en=?,name_ar=?,description_en=?,description_ar=?,brand_id=?,category_id=?,subcategory_id=?,team_name=?,price_piasters=?,compare_at_piasters=?,price_basis=?,price_source_url=?,supplier_id=?,updated_at=CURRENT_TIMESTAMP WHERE product_id=?",(sku,name_en,name_ar,fields.get("description_en",""),fields.get("description_ar",""),brand_id,category_id,subcategory_id,fields.get("team_name") or None,price,compare,basis,fields.get("price_source_url","").strip() or None,supplier_id,product_id))
            old_variants=db.execute("SELECT * FROM product_variants WHERE product_id=?",(product_id,)).fetchall()
            for old in old_variants:
                db.execute("UPDATE product_variants SET stock_qty=0 WHERE variant_id=?",(old["variant_id"],))
        else:
            cur=db.execute("INSERT INTO products(sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,compare_at_piasters,price_basis,price_source_url,supplier_id) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)",(sku,name_en,name_ar,fields.get("description_en",""),fields.get("description_ar",""),brand_id,category_id,subcategory_id,fields.get("team_name") or None,price,compare,basis,fields.get("price_source_url","").strip() or None,supplier_id))
            product_id=cur.lastrowid
            old_variants=[]
        old_by_key={(v["size"].lower(),v["color"].lower()):v for v in old_variants}
        for size,color,stock in variants:
            key=(size.lower(),color.lower())
            if key in old_by_key:
                variant_id=old_by_key[key]["variant_id"]
                previous=int(old_by_key[key]["stock_qty"])
                db.execute("UPDATE product_variants SET stock_qty=? WHERE variant_id=?",(stock,variant_id))
                change=stock-previous
                if change:
                    db.execute("INSERT INTO stock_movements(variant_id,movement_type,quantity_change,reference_type,reference_id,note) VALUES (?,?,?,?,?,?)",(variant_id,"admin_adjustment",change,"product",product_id,"Admin stock adjustment"))
            else:
                variant_sku=f"{sku}-{re.sub('[^A-Za-z0-9]','',size)}-{secrets.token_hex(2).upper()}"
                cur=db.execute("INSERT INTO product_variants(product_id,size,color,sku,stock_qty) VALUES (?,?,?,?,?)",(product_id,size,color,variant_sku,stock))
                if stock:
                    db.execute("INSERT INTO stock_movements(variant_id,movement_type,quantity_change,reference_type,reference_id,note) VALUES (?,?,?,?,?,?)",(cur.lastrowid,"admin_adjustment",stock,"product",product_id,"Initial stock"))
        # Existing variants omitted from the submitted list stay at zero, preserving order history.
        submitted_keys={(a.lower(),b.lower()) for a,b,_ in variants}
        for old in old_variants:
            if (old["size"].lower(),old["color"].lower()) not in submitted_keys and old["stock_qty"]:
                db.execute("INSERT INTO stock_movements(variant_id,movement_type,quantity_change,reference_type,reference_id,note) VALUES (?,?,?,?,?,?)",(old["variant_id"],"admin_adjustment",-int(old["stock_qty"]),"product",product_id,"Variant omitted from admin edit"))
        if fields.get("clear_gallery") == "1":
            db.execute("DELETE FROM product_images WHERE product_id=? AND is_primary=0", (product_id,))
        if image_url:
            current_primary=db.execute("SELECT image_url FROM product_images WHERE product_id=? AND is_primary=1 ORDER BY image_id DESC LIMIT 1",(product_id,)).fetchone()
            if not current_primary or current_primary["image_url"] != image_url:
                db.execute("UPDATE product_images SET is_primary=0 WHERE product_id=?",(product_id,))
                db.execute("INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (?,?,?,?,1,0)",(product_id,image_url,name_en,source_page or None))
        existing_gallery={r[0] for r in db.execute("SELECT image_url FROM product_images WHERE product_id=?",(product_id,)).fetchall()}
        gallery_candidates=gallery_urls+gallery_paths
        for idx, url in enumerate(gallery_candidates, start=1):
            if url not in existing_gallery:
                db.execute("INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (?,?,?,?,0,?)",(product_id,url,name_en,source_page or None,idx))
        db.execute("COMMIT")
        flash(session,"Product saved.","success")
        return redirect("/admin",session,environ,start_response)
    except Exception as exc:
        if db.in_transaction: db.execute("ROLLBACK")
        flash(session,str(exc),"error")
        return redirect(path,session,environ,start_response)


if __name__ == "__main__":
    init_db()
    from wsgiref.simple_server import make_server
    host = os.environ.get("HOST", "127.0.0.1")
    port = int(os.environ.get("PORT", "5000"))
    print(f"AHAM running at http://{host}:{port}")
    print("Demo admin: admin@sportsstore.local / Admin@123")
    with make_server(host, port, application) as server:
        server.serve_forever()
