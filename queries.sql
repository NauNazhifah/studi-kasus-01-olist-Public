-- ============================================================
-- STUDI KASUS 01 — DI MANA UANG BOCOR?
-- queries.sql
--
-- Aturan:
-- 1. Satu query per pertanyaan. Akhiri dengan titik koma.
-- 2. Tulis asumsimu sebagai komentar di atas query.
-- 3. Jangan hapus komentar pertanyaan — penilai membaca alur berpikirmu.
-- 4. Sebelum percaya hasil JOIN, bandingkan COUNT(*) sebelum dan sesudah.
-- ============================================================
-- naik,turun,naik,naik,turun

-- ============================================================
-- Q1. Tren revenue per bulan — naik atau turun?
-- Tabel : orders, order_items
-- Konsep: JOIN, DATE_TRUNC, SUM, GROUP BY, ORDER BY
-- Petunjuk: tentukan dulu definisi "revenue" (price saja? + freight?).
--           Tulis definisimu, lalu konsisten memakainya di semua query.
-- ============================================================

-- Definisi revenue: total harga barang (price), tanpa biaya pengiriman (freight).
-- Catatan: dataset asli (archive) memakai kolom order_items.order_id.
SELECT
    date_trunc('month', order_purchase_timestamp) AS bulan,
    sum(price) AS revenue
FROM orders
JOIN order_items
    ON orders.order_id = order_items.order_id
GROUP BY 1
ORDER BY 1 ASC;


-- ============================================================
-- Q2. Kategori produk mana penyumbang revenue terbesar?
-- Tabel : order_items, products, category_translation
-- Konsep: JOIN 3 tabel, GROUP BY, SUM, ORDER BY, LIMIT
-- Petunjuk: kategori aslinya bahasa Portugis. Pakai tabel terjemahan.
-- ============================================================

SELECT
    COALESCE(ct.product_category_name_english, p.product_category_name) AS kategori,
    SUM(oi.price) AS revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10;


-- ============================================================
-- Q3. State mana yang revenue-nya besar tapi ongkirnya paling mahal?
-- Tabel : orders, order_items, customers
-- Konsep: JOIN, GROUP BY, SUM, rasio (freight / price)
-- Petunjuk: "paling mahal" bisa berarti total atau persentase. Pilih satu,
--           sebutkan alasannya.
-- ============================================================

-- "Paling mahal" = rasio ongkir (SUM freight / SUM price), karena mengukur beban relatif.
-- "Revenue besar" = 10 state dengan revenue terbesar (mencakup ~88% total revenue).
WITH per_state AS (
    SELECT
        c.customer_state AS state,
        SUM(oi.price) AS revenue,
        SUM(oi.freight_value) AS total_ongkir,
        SUM(oi.freight_value) / SUM(oi.price) AS rasio_ongkir
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN customers c    ON o.customer_id = c.customer_id
    GROUP BY 1
),
top_revenue AS (
    SELECT * FROM per_state ORDER BY revenue DESC LIMIT 10
)
SELECT
    state,
    ROUND(revenue, 2) AS revenue,
    ROUND(total_ongkir, 2) AS total_ongkir,
    ROUND(100.0 * rasio_ongkir, 2) AS rasio_persen
FROM top_revenue
ORDER BY rasio_ongkir DESC;


-- ============================================================
-- Q4. Berapa persen order yang telat sampai dibanding estimasi?
-- Tabel : orders
-- Konsep: perbandingan dua kolom tanggal, CASE WHEN, agregasi
-- Petunjuk: hanya hitung order yang benar-benar delivered. Order tanpa
--           tanggal delivered itu pertanyaan tersendiri — catat jumlahnya.
-- ============================================================

-- Telat = order_delivered_customer_date > order_estimated_delivery_date.
-- Hanya order berstatus delivered yang punya tanggal sampai.
-- Order tanpa tanggal delivered: 2.965 (semua status); 8 di antaranya berstatus delivered.
SELECT
    COUNT(*) AS total_delivered,
    SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date
             THEN 1 ELSE 0 END) AS n_telat,
    ROUND(100.0 * SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date
                           THEN 1 ELSE 0 END) / COUNT(*), 2) AS persen_telat
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;


-- ============================================================
-- Q5. Order yang telat itu review-nya lebih jelek? Buktikan dengan angka.
-- Tabel : orders, reviews
-- Konsep: JOIN, CASE WHEN, AVG, COUNT, GROUP BY
-- Petunjuk: bandingkan rata-rata skor telat vs tepat waktu. Sertakan
--           jumlah order tiap kelompok — rata-rata tanpa n tidak berarti.
-- ============================================================

-- Satu order bisa punya lebih dari satu review (99.224 baris vs 98.673 order),
-- jadi review diringkas dulu menjadi satu baris per order agar tidak menggandakan hasil.
-- Telat/tepat memakai definisi Q4: hanya order delivered yang punya tanggal sampai.
WITH review_per_order AS (
    SELECT order_id, AVG(review_score) AS review_score
    FROM reviews
    GROUP BY order_id
)
SELECT
    CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
         THEN 'telat' ELSE 'tepat' END AS status,
    COUNT(*) AS n,
    ROUND(AVG(r.review_score), 2) AS avg_review
FROM orders o
JOIN review_per_order r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1
ORDER BY 1;


-- ============================================================
-- Q6. Seller mana yang revenue tinggi tapi rating-nya jeblok?
-- Tabel : order_items, sellers, orders, reviews
-- Konsep: JOIN 4 tabel, GROUP BY, HAVING, agregasi ganda
-- Petunjuk: ini JOIN paling rawan menggandakan baris. Satu order bisa
--           punya banyak item DAN satu review. Cek COUNT(*) di tiap langkah.
-- ============================================================

WITH seller_revenue AS (
    SELECT seller_id, SUM(price) AS revenue, COUNT(DISTINCT order_id) AS n_orders
    FROM order_items
    GROUP BY seller_id
),
seller_orders AS (
    SELECT seller_id, order_id
    FROM order_items
    GROUP BY seller_id, order_id
),
review_per_order AS (
    SELECT order_id, AVG(review_score) AS review_score
    FROM reviews
    GROUP BY order_id
),
seller_rating AS (
    SELECT so.seller_id,
           COUNT(*) AS n_reviews,
           AVG(r.review_score) AS avg_review
    FROM seller_orders so
    JOIN orders o           ON so.order_id = o.order_id
    JOIN review_per_order r ON so.order_id = r.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
    GROUP BY 1
)
SELECT
    sr.seller_id,
    ROUND(sr.revenue, 2) AS revenue,
    sr.n_orders,
    sra.n_reviews,
    ROUND(sra.avg_review, 2) AS avg_review
FROM seller_revenue sr
JOIN seller_rating sra ON sr.seller_id = sra.seller_id
WHERE sr.revenue >= 100000
  AND sra.avg_review < 4.0
  AND sra.n_reviews >= 20
ORDER BY sr.revenue DESC;

-- ============================================================
-- Q7. Berapa persen pelanggan yang belanja lebih dari sekali?
-- Tabel : orders, customers
-- Konsep: COUNT DISTINCT, subquery/CTE
-- Petunjuk: ada dua kolom mirip: customer_id dan customer_unique_id.
--           Baca dokumentasi dataset. Salah pilih = jawaban salah total.
-- ============================================================

-- customer_id dibuat per pesanan (99441 unik = jumlah baris), sedangkan
-- customer_unique_id adalah identitas orangnya (96096 unik). Jadi hitung
-- pelanggan memakai customer_unique_id. Tiap baris customers = satu pesanan.
WITH per_customer AS (
    SELECT customer_unique_id,
           COUNT(*) AS n_orders
    FROM customers
    GROUP BY customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN n_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(100.0 * SUM(CASE WHEN n_orders > 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS pct_repeat
FROM per_customer;


-- ============================================================
-- Q8. Metode pembayaran mana yang dominan, dan nilai rata-ratanya?
-- Tabel : payments
-- Konsep: GROUP BY, COUNT, AVG, SUM
-- Petunjuk: satu order bisa punya beberapa baris pembayaran (payment_sequential).
-- ============================================================

-- Dominan diukur dari jumlah order unik per metode. COUNT(*) akan menghitung
-- baris (bisa dobel bila satu order bayar beberapa kali), jadi dipakai
-- COUNT(DISTINCT order_id). Catatan: satu order bisa punya >1 payment_type.
SELECT
    payment_type,
    COUNT(DISTINCT order_id),
    AVG(payment_value)
FROM payments
GROUP BY payment_type
ORDER BY COUNT(DISTINCT order_id) DESC;


-- ============================================================
-- Q9. Kategori mana yang ongkirnya > 30% dari harga produk?
-- Tabel : order_items, products, category_translation
-- Konsep: agregasi per kategori, rasio, HAVING/filter
-- Petunjuk: hitung rasio di level agregat (SUM freight / SUM price),
--           bukan rata-rata rasio per baris. Bedanya besar.
-- ============================================================


-- ============================================================
-- Q10. Order yang di-cancel: berapa nilai uang yang hilang?
-- Tabel : orders, order_items, payments
-- Konsep: filter status, JOIN, SUM
-- Petunjuk: "hilang" bisa dihitung dari nilai item atau nilai pembayaran.
--           Coba dua-duanya, jelaskan selisihnya.
-- ============================================================
