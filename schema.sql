-- ============================================================
-- Skema Olist untuk DuckDB
--
-- Jalankan dari folder utama project:
--   duckdb olist.duckdb
--   .read schema.sql
--
-- Untuk data sample, ubah semua 'data/' menjadi 'archive/'.
-- ============================================================

CREATE OR REPLACE VIEW customers AS
SELECT * FROM read_csv_auto('archive/olist_customers_dataset.csv', header=true);

CREATE OR REPLACE VIEW geolocation AS
SELECT * FROM read_csv_auto('archive/olist_geolocation_dataset.csv', header=true);

CREATE OR REPLACE VIEW order_items AS
SELECT * FROM read_csv_auto('archive/olist_order_items_dataset.csv', header=true);

CREATE OR REPLACE VIEW payments AS
SELECT * FROM read_csv_auto('archive/olist_order_payments_dataset.csv', header=true);

CREATE OR REPLACE VIEW reviews AS
SELECT * FROM read_csv_auto('archive/olist_order_reviews_dataset.csv', header=true);

CREATE OR REPLACE VIEW orders AS
SELECT * FROM read_csv_auto('archive/olist_orders_dataset.csv', header=true);

CREATE OR REPLACE VIEW products AS
SELECT * FROM read_csv_auto('archive/olist_products_dataset.csv', header=true);

CREATE OR REPLACE VIEW sellers AS
SELECT * FROM read_csv_auto('archive/olist_sellers_dataset.csv', header=true);

CREATE OR REPLACE VIEW category_translation AS
SELECT * FROM read_csv_auto('archive/product_category_name_translation.csv', header=true);
