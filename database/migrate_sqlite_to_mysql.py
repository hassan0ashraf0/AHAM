#!/usr/bin/env python3
"""Copy an existing AHAM SQLite database into an empty MySQL database.

Usage (from project root):
  py database/migrate_sqlite_to_mysql.py website/sports_store.db
The source SQLite file is opened read-only and is never modified or deleted.
"""
from __future__ import annotations
import argparse, os, sqlite3, sys, re
from pathlib import Path
import pymysql
from pymysql.cursors import DictCursor

ROOT = Path(__file__).resolve().parents[1]
# Read project .env values for standalone command-line use.
env_file = ROOT / ".env"
if env_file.exists():
    for line in env_file.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            key, value = line.split("=", 1)
            os.environ.setdefault(key.strip(), value.strip().strip('"').strip("'"))
ORDER = [
    "users", "web_sessions", "brands", "categories", "subcategories", "suppliers",
    "products", "product_variants", "product_images", "cart_items", "promo_codes",
    "orders", "order_items", "promo_redemptions", "supplier_orders",
    "supplier_order_items", "stock_movements", "contact_messages", "schema_migrations",
]

def main():
    parser = argparse.ArgumentParser(description="Migrate AHAM SQLite data to MySQL without deleting the source.")
    parser.add_argument("sqlite_file", nargs="?", default="website/sports_store.db")
    args = parser.parse_args()
    source = (ROOT / args.sqlite_file).resolve()
    if not source.is_file():
        raise SystemExit(f"SQLite source file not found: {source}")
    host=os.getenv("DB_HOST","127.0.0.1"); port=int(os.getenv("DB_PORT","3306"))
    user=os.getenv("DB_USER","root"); password=os.getenv("DB_PASSWORD",""); name=os.getenv("DB_NAME","aham")
    if not name.replace("_", "").isalnum():
        raise SystemExit("DB_NAME may contain only letters, numbers and underscores.")
    sqlite=sqlite3.connect(f"file:{source.as_posix()}?mode=ro", uri=True)
    sqlite.row_factory=sqlite3.Row
    server=pymysql.connect(host=host,port=port,user=user,password=password,charset="utf8mb4",autocommit=True)
    try:
        with server.cursor() as cur:
            cur.execute(f"CREATE DATABASE IF NOT EXISTS `{name}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci")
    finally:
        server.close()
    mysql=pymysql.connect(host=host,port=port,user=user,password=password,database=name,charset="utf8mb4",cursorclass=DictCursor,autocommit=False)
    try:
        # Create the target tables without loading demo rows or dropping existing tables.
        schema=(ROOT / "database" / "mysql_schema.sql").read_text(encoding="utf-8")
        schema=re.sub(r"(?im)^\s*CREATE DATABASE IF NOT EXISTS[^;]+;\s*$", "", schema)
        schema=re.sub(r"(?im)^\s*USE\s+[^;]+;\s*$", "", schema)
        # Remove whole-line SQL comments BEFORE splitting on semicolons.
        # A semicolon inside a -- comment otherwise breaks the preceding statement
        # and sends comment text to MySQL as invalid SQL (error 1064).
        schema=re.sub(r"(?m)^\s*--[^\r\n]*(?:\r?\n|$)", "", schema)
        with mysql.cursor() as cur:
            for statement in schema.split(";"):
                statement=statement.strip()
                if statement:
                    try: cur.execute(statement)
                    except pymysql.err.OperationalError as exc:
                        if not (exc.args and exc.args[0] == 1061): raise
        with mysql.cursor() as cur:
            cur.execute("SET FOREIGN_KEY_CHECKS=0")
            for table in ORDER:
                exists=sqlite.execute("SELECT 1 FROM sqlite_master WHERE type='table' AND name=?",(table,)).fetchone()
                if not exists: continue
                cur.execute(f"SELECT COUNT(*) AS n FROM `{table}`")
                if cur.fetchone()["n"]:
                    raise RuntimeError(f"Target table `{table}` is not empty. Use a new empty MySQL database; refusing to mix data.")
            for table in ORDER:
                exists=sqlite.execute("SELECT 1 FROM sqlite_master WHERE type='table' AND name=?",(table,)).fetchone()
                if not exists: continue
                rows=sqlite.execute(f'SELECT * FROM "{table}"').fetchall()
                if not rows: continue
                cols=[d[1] for d in sqlite.execute(f'PRAGMA table_info("{table}")').fetchall()]
                col_sql=", ".join(f"`{c}`" for c in cols)
                marks=", ".join(["%s"]*len(cols))
                sql=f"INSERT INTO `{table}` ({col_sql}) VALUES ({marks})"
                cur.executemany(sql,[tuple(row[c] for c in cols) for row in rows])
                print(f"{table}: {len(rows)} rows copied")
            cur.execute("SET FOREIGN_KEY_CHECKS=1")
        mysql.commit()
        print("Migration completed. SQLite source remains unchanged:", source)
    except Exception:
        mysql.rollback()
        raise
    finally:
        sqlite.close(); mysql.close()

if __name__ == "__main__": main()
