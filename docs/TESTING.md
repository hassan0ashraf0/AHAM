# Test report

Command executed from the repository root:

```bash
pytest -q
```

Latest recorded run: **40 passed**.

| Test | Verified behavior |
|---|---|
| `test_home_catalog_and_product_pages_render` | Home, catalog, product, about, contact, login and registration render |
| `test_seed_contains_13_jerseys_and_unique_images` | Exactly 13 jersey entries; distinct primary image URLs |
| `test_admin_routes_are_protected_and_dashboard_renders` | Admin protection and admin screens |
| `test_register_profile_and_logout` | Registration, account access and logout |
| `test_search_sort_and_filter_work_together` | Search and category/subcategory filters compose |
| `test_guest_cart_and_paid_checkout_with_promo_deduct_stock_atomically` | Guest cart merge, promo validation, paid demo checkout and stock deduction |
| `test_failed_checkout_rolls_back_order_and_keeps_cart` | Failed stock validation creates no order, retains cart and leaves stock unchanged |
| `test_database_trigger_enforces_aggregate_stock_limit` | SQLite aggregate stock trigger aborts over-cap variant insert |
| `test_supplier_receipt_updates_stock_and_rejects_over_cap` | Receipt updates inventory; over-cap receipt rolls back |
| `test_language_switch_changes_direction_and_content` | Arabic translation and RTL document direction |
| `test_reports_are_database_backed_and_render` | Report page uses stored orders and product sales |
| `test_admin_can_create_product_and_database_rejects_overstock_form` | Product creation and server-side aggregate stock validation |
| `test_catalog_taxonomy_and_promo_admin_work` | Subcategory and promo-code administration |
| `test_uploaded_image_validation_and_storage` | Allowed image signature, generated local path and invalid-type rejection |
| `test_revoked_session_cookie_cannot_reopen_customer_account` | Revoked cookie cannot restore an authenticated account |
| `test_concurrent_stock_decrements_are_serialized_by_immediate_transactions` | Two concurrent SQLite writers cannot both decrement the final unit |

| `test_customer_can_change_password_and_old_session_is_revoked` | Password change and session rotation |
| `test_update_trigger_also_enforces_aggregate_stock_limit` | Aggregate stock trigger protects updates as well as inserts |
| `test_database_rejects_product_category_subcategory_mismatch` | Database prevents category/subcategory inconsistency |
| `test_startup_does_not_overwrite_existing_admin_catalog_edits` | Sample data is seeded only on an empty catalog |
| `test_sample_order_header_matches_order_item_totals` | Seeded order totals reconcile to order lines |

| `test_all_seeded_products_have_unique_primary_image_and_attributed_source` | All 34 products have distinct primary image URLs and source attribution |
| `test_seeded_stock_movement_ledger_reconciles_to_variant_stock` | Seeded stock movement ledger reconciles with every variant stock balance |

| `test_multipart_parser_accepts_multiple_gallery_uploads` | Multipart parser supports multiple gallery image uploads |

| `test_supplier_directory_can_be_edited_and_stock_audit_renders` | Supplier updates and stock movement audit page |

| `test_admin_product_form_saves_main_and_multiple_gallery_uploads` | Main image plus multiple secondary gallery files are uploaded and stored |

| `test_catalog_expanded_and_all_images_local` | All 11 subcategories contain at least two distinct products, all seeded primary assets are local |
| `test_active_navigation_server_rendered` (10 cases) | Direct URLs, refresh, category/subcategory and product details activate the correct navigation |
| `test_stock_inputs_add_edit_zero_and_invalid` | Blank new quantity, stock edit, invalid value rejection, zero-stock state and restock |
| `test_database_rejects_fractional_stock` | Direct database insert and update reject fractional stock |
| `test_upgrade_existing_database_preserves_records` | One-time migration preserves existing stock, custom images and orders |

## Test boundaries

- The concurrency test exercises the database transaction/locking primitive with two threads; it is not a full browser-level two-customer load test.
- All 34 seed photographs were successfully downloaded, decoded, reviewed and bundled; arbitrary administrator-provided external URLs remain outside this guarantee.
- No real payment provider, courier API or supplier API is connected.

## Real browser smoke tests (AHAM update)

Chromium 151 headless was used with a 1440 × 900 desktop viewport and a 390 × 844 touch/mobile viewport. Both passed:

- Homepage renders the AHAM brand and real sports photograph without horizontal overflow.
- All 34 seeded product images decode successfully in the complete catalog, without fallbacks.
- Correct navigation underline on direct category and subcategory URLs, after refresh, and on product pages.
- Language switch retains the selected category and changes RTL/LTR.
- Product detail and add-to-cart work on both viewport sizes.
- Admin form starts with blank stock, saves two variants (3 + 2 = 5), edits both to zero, disables Add to Cart and marks Out of Stock, then restores inventory on mobile.

See `docs/screenshots/` for captured browser views. Hardware-specific behavior on real phones and external custom URLs should still be checked before production launch.
