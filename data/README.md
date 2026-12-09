# Data

## Dataset asli

**Brazilian E-Commerce Public Dataset by Olist** — Kaggle
https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

Perlu akun Kaggle gratis. Download dan taruh 9 CSV ini langsung di folder `data/`:

- `olist_customers_dataset.csv`
- `olist_geolocation_dataset.csv`
- `olist_order_items_dataset.csv`
- `olist_order_payments_dataset.csv`
- `olist_order_reviews_dataset.csv`
- `olist_orders_dataset.csv`
- `olist_products_dataset.csv`
- `olist_sellers_dataset.csv`
- `product_category_name_translation.csv`

Lisensi: CC BY-NC-SA 4.0. Sumber: Olist + Kaggle.

## Data sample (sintetis)

`data/sample/` berisi 9 CSV dengan skema identik, dibuat sintetis untuk menguji pipeline sebelum dataset asli siap.

- **Jangan** memakai temuan dari data sample sebagai hasil akhir.
- Angka di sample tidak mencerminkan marketplace nyata.
- Setelah dataset asli ada, ubah path di `schema.sql` dari `data/sample/` ke `data/`.
