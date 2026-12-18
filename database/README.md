# Database scripts

- `mysql_schema.sql`: canonical, non-destructive MySQL 8.0 schema.
- `mysql_seed.sql`: MySQL sample catalog and demo data.
- `aham_catalog_upgrade.sql`: MySQL incremental catalog/photo upgrade.
- `migrations/001_initial_schema.sql`: MySQL initial schema migration.
- `migrate_sqlite_to_mysql.py`: copies existing SQLite rows into an empty MySQL database without changing the source file.
- Files ending in `.sqlite_reference.sql` are preserved historical SQLite references only; do not run them in MySQL Workbench.
