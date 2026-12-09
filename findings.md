# Temuan — Studi Kasus 01: Di Mana Uang Bocor?

**Nama:**
**Tanggal:**
**Dataset:** Olist — Brazilian E-Commerce Public Dataset
**Periode data:**
**Definisi revenue yang kupakai:** (tulis di sini, konsisten dengan queries.sql)

---

## Ringkasan Eksekutif

Tulis 3–5 kalimat. Wajib menjawab: kebocoran terbesar apa, berapa nilainya, dan apa tindakan yang kamu usulkan. Tanpa tabel, tanpa query — ini bagian yang dibaca CEO.

---

## Q1. Tren revenue per bulan

**Pertanyaan:** Naik atau turun?
**Query:** `queries.sql` — Q1
**Definisi Revenue:** Total harga barang (`price`) tanpa biaya pengiriman (`freight_value`).
**Hasil:** Revenue naik dari R$ 49.508 (Okt 2016) ke puncak **R$ 1.010.271** (Nov 2017). Setelah itu mendatar di kisaran R$ 0,84–1,00 juta/bulan dan turun tipis sampai R$ 854.686 (Agu 2018). Bulan pinggir tidak lengkap: Sep 2016 (3 order), Des 2016 (1 order), Sep 2018 (1 order); Nov 2016 kosong.
**Jadi apa:** Tren jangka panjangnya naik, tetapi pertumbuhan berhenti setelah puncak Nov 2017 — sepanjang 2018 cenderung mendatar lalu menurun tipis, bukan terus naik. Perlu dicek apakah lonjakan akhir 2017 musiman (Black Friday) atau permintaan memang melemah.
**Keterbatasan:** Revenue = `price` tanpa `freight_value`. Data 2016-09 s.d. 2018-10; Sep–Des 2016 dan Sep 2018 tidak lengkap, Nov 2016 tidak ada, jadi jangan dipakai menyimpulkan tren. Belum ada penyesuaian musiman.

---

## Q2. Kategori produk penyumbang revenue terbesar

**Query:** `queries.sql` — Q2
**Hasil:** Top 3: `health_beauty` R$ 1.258.681,34 (9.670 item); `watches_gifts` R$ 1.205.005,68 (5.991 item); `bed_bath_table` R$ 1.036.988,68 (11.115 item). JOIN aman: 112.650 baris sebelum dan sesudah JOIN; 623 produk tanpa terjemahan tetap terhitung lewat `COALESCE`.
**Jadi apa:** Health_beauty memimpin revenue, tetapi keunggulannya rapuh: hanya ~4% di atas watches_gifts padahal jumlah itemnya 61% lebih banyak. Ini menunjukkan watches_gifts jauh lebih padat nilai (~R$201/item vs ~R$130/item), sehingga pertumbuhan di watches_gifts lebih efisien untuk menaikkan revenue tanpa menambah beban item/logistik sebesar health_beauty.
**Keterbatasan:** Revenue = `price` (tanpa `freight_value`), bukan profit/margin. Jumlah item bukan jumlah order. 623 produk tanpa terjemahan dikelompokkan memakai nama Portugis atau `NULL`. Kategori mengikuti klasifikasi Olist (satu produk satu kategori); periode data 2016-09 s.d. 2018-10.

---

## Q3. State dengan revenue besar tapi ongkir mahal

**Query:** `queries.sql` — Q3
**Hasil:** `BA` (Bahia): revenue R$ 511.349,99 (masuk 10 state revenue terbesar; top 10 mencakup ~88% revenue nasional) dengan rasio ongkir **19,59%** — tertinggi di antara 10 state revenue terbesar. Pembanding: ES 18,09%, RS 18,06%, GO 18,03%, nasional 16,57%, SP 13,81% (total ongkir R$ 718.723,07 tapi volume ordernya terbesar).
**Jadi apa:** BA adalah prioritas negosiasi ongkir: revenue-nya besar, tetapi beban ongkir ~19,6% — sekitar 3 poin di atas rata-rata nasional dan ~42% lebih tinggi dari SP. Setiap penurunan rasio di BA berdampak material karena basis revenue-nya besar; state timur laut lain (PE, CE, MA) rasionya bahkan lebih tinggi, tapi revenue-nya belum sebesar BA.
**Keterbatasan:** Rasio dihitung di level agregat; "revenue besar" = top 10 (ambang subjektif). `freight_value` tidak dinormalisasi terhadap jarak/berat, jadi rasio tinggi bisa struktural (geografi), bukan otomatis inefisiensi. Revenue = `price` (bukan profit). State berasal dari alamat customer; periode 2016-09 s.d. 2018-10.

---

## Q4. Persentase order telat

**Query:** `queries.sql` — Q4
**Hasil:** **8,11%**: dari 96.470 order delivered yang punya tanggal sampai, 7.826 di antaranya telat. Di luar itu ada 2.965 order tanpa tanggal delivered (8 di antaranya berstatus delivered), tidak masuk perhitungan.
**Jadi apa:** Sekitar 1 dari 12 order sampai terlambat — cukup besar untuk merusak pengalaman pelanggan, dan kandidat utama penyebab review rendah (diuji di Q5).
**Keterbatasan:** Hanya order delivered dengan tanggal sampai; 2.965 order tanpa tanggal (termasuk 8 berstatus delivered) tidak dihitung. "Telat" diukur terhadap estimasi sistem Olist, bukan SLA kontraktual; tidak ada penyesuaian zona waktu/definisi tanggal.

---

## Q5. Keterlambatan vs skor review

**Query:** `queries.sql` — Q5
**Hasil:** Order telat: `n = 7.661`, rata-rata review **2,57**. Order tepat waktu: `n = 88.163`, rata-rata **4,29**. Selisih **1,72 poin** — skor order telat sekitar **40% lebih rendah**.
**Jadi apa:** Keterlambatan berhubungan kuat dengan review buruk. Memperbaiki ketepatan pengiriman berpotensi langsung menaikkan kepuasan pelanggan dan rating marketplace/seller.
**Keterbatasan:** Hanya order delivered yang punya review (95.824 dari 96.470 order delivered); review ganda diringkas jadi rata-rata per order. Ini korelasi, bukan bukti kausal — faktor lain (harga, produk, seller) belum dikontrol. Skor 1–5; "telat" diukur terhadap estimasi sistem Olist.

---

## Q6. Seller revenue tinggi, rating jeblok

**Query:** `queries.sql` — Q6
**Hasil:**
**Jadi apa:**
**Keterbatasan:**

---

## Q7. Pelanggan yang belanja lebih dari sekali

**Query:** `queries.sql` — Q7
**Hasil:**
**Jadi apa:**
**Keterbatasan:**

---

## Q8. Metode pembayaran dominan

**Query:** `queries.sql` — Q8
**Hasil:**
**Jadi apa:**
**Keterbatasan:**

---

## Q9. Kategori dengan ongkir > 30% harga

**Query:** `queries.sql` — Q9
**Hasil:**
**Jadi apa:**
**Keterbatasan:**

---

## Q10. Nilai order yang di-cancel

**Query:** `queries.sql` — Q10
**Hasil:**
**Jadi apa:**
**Keterbatasan:**

---

## Tiga Rekomendasi

1. **...** — dasar: Q..., dampak yang diharapkan: ...
2. **...**
3. **...**

## Yang Belum Terjawab

- (pertanyaan baru yang muncul dari data — ini nilai tambah, bukan kekurangan)
