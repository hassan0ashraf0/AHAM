# AHAM — MySQL 8.0 Setup (Windows)

## A. Configure MySQL
1. Install and start MySQL Server 8.0+. Open MySQL Workbench and connect to `Local instance MySQL80`.
2. In the project root, copy `.env.example` to `.env` (only once). Open `.env` in VS Code and replace the placeholder `DB_PASSWORD=replace-with-your-mysql-password` with the exact password you use for the MySQL `root` account (or set a MySQL user/password you created). Do not leave the placeholder unchanged. Keep `DB_HOST=127.0.0.1`, `DB_PORT=3306`, `DB_NAME=aham`, and set a long random `SECRET_KEY`. Save the file. The `.env` file must be beside `requirements.txt`, not inside `website` or `database`.
3. Open VS Code Terminal in the project root and install packages:
   ```powershell
   py -m pip install -r requirements.txt
   ```

## B. Create tables and load the supplied demo catalog
Run the application once; `website/run.py` calls the idempotent initializer. It creates the configured database and tables, then loads sample data only when the products table is empty:
```powershell
py website\run.py
```
Alternatively, run `database/mysql_schema.sql` and then `database/mysql_seed.sql` in MySQL Workbench. Do not run the schema against a database containing data unless you have a backup: the schema is designed not to drop existing tables.

## C. Migrate your existing SQLite data (recommended if you have real orders/stock)
1. Stop the website. Keep `website/sports_store.db` unchanged as your backup.
2. Do not start the website yet; that would load demo seed rows into an empty database.
3. After saving `.env`, from the project root, run:
   ```powershell
   py database\migrate_sqlite_to_mysql.py website\sports_store.db
   ```
   The script creates the database/tables, then copies existing rows and IDs in foreign-key order. It refuses to mix data into non-empty target tables and never modifies or deletes the SQLite source. If the target tables already contain data, use a fresh empty database before migrating.
4. Start the website with `py website\run.py`.

## D. Start the website
```powershell
py website\run.py
```
Open http://127.0.0.1:5000. Demo accounts (only when using the supplied sample seed):
- Admin: `admin@sportsstore.local` / `Admin@123`
- Customer: `customer@sportsstore.local` / `Customer@123`

## Important
- The application uses PyMySQL and MySQL 8.0+.
- Stock quantities accept any non-negative whole number; there is no 10-unit product or variant cap. Cart/order quantities remain positive integers.
- Prices are stored as integer piasters.
- `website/sports_store.db` is retained as the original SQLite backup until you choose to archive it yourself.
- Live MySQL verification must be performed on the Windows machine where MySQL Server is installed; this package cannot certify a connection to a local server on another computer.
