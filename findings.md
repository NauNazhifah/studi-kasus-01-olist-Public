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
**Hasil:** Dengan filter revenue ≥ R$ 100.000, rata-rata review < 4,0, dan minimal 20 review, ada **3 seller** yang lolos:
- `4a3ca9315b744ce9f8e9374361493884` — revenue R$ 200.472,92; 1.806 order; 1.753 review; rata-rata **3,85**
- `7c67e1448b00f6e969d365cea6b010ab` — revenue R$ 187.923,89; 982 order; 967 review; rata-rata **3,50**
- `6560211a19b47992c3666cc44a7e94c0` — revenue R$ 123.304,83; 1.854 order; 1.805 review; rata-rata **3,98**

Rata-rata review seluruh dataset adalah **4,09**, jadi ketiganya jelas di bawah rata-rata. Total revenue ketiga seller ± R$ 511.701.
**Jadi apa:** `7c67e...` prioritas utama: rating terendah (3,50) padahal omzetnya hampir R$ 188 ribu — masalah kualitas paling akut. `4a3ca...` omzet terbesar di daftar (R$ 200 ribu) dengan rating 3,85, jadi dampak finansial terbesar bila pelanggan kabur. `65602...` rating 3,98 hanya sedikit di bawah 4,0, tetapi volumenya besar (1.805 review) sehingga perbaikan kecil pun menyentuh banyak pelanggan. Ketiganya wajib diaudit kualitas: cek review negatif, waktu kirim, dan apakah masalahnya keterlambatan (bandingkan dengan pola Q4–Q5).
**Keterbatasan:** Ambang 100.000 / 4,0 / 20 bersifat subjektif dan mengubah daftar bila digeser. Sebanyak 1.278 order melibatkan lebih dari satu seller, jadi satu order bisa dihitung untuk beberapa seller; hitungan di sini unik per pasangan seller–order, bukan per order global. Review melekat pada level order, bukan item/seller, sehingga seller lain dalam order yang sama ikut terkena nilai yang sama. Revenue = `price` tanpa `freight_value`, bukan profit; hanya order `delivered` yang punya tanggal sampai; periode 2016-09 s.d. 2018-10.

---

## Q7. Pelanggan yang belanja lebih dari sekali

**Query:** `queries.sql` — Q7
**Hasil:** Dari **96.096 pelanggan unik**, hanya **2.997 (3,12%)** yang belanja lebih dari sekali; **93.099 (96,88%)** hanya sekali. Catatan penting: `customer_id` ada 99.441 (satu per pesanan), jadi menghitung "pelanggan" wajib memakai `customer_unique_id` — kalau pakai `customer_id`, semua dianggap beli sekali (0% repeat).
**Jadi apa:** Retensi sangat rendah — hampir seluruh pelanggan adalah pembeli sekali. Ini peluang besar untuk program pembelian ulang/loyalitas, tetapi juga wajar untuk marketplace: banyak orang datang lewat pencarian untuk satu kebutuhan. Fokus awal sebaiknya pada pembeli yang sudah puas (review tinggi) agar mau kembali, karena biaya menarik pelanggan baru jauh lebih mahal daripada mempertahankan yang ada.
**Keterbatasan:** `customer_unique_id` adalah identitas buatan Olist; bisa keliru bila ada data pelanggan yang sama tercatat berbeda (atau sebaliknya). Definisi "belanja" = punya pesanan apa pun di tabel orders; order yang di-cancel tetap terhitung. Periode 2016-09 s.d. 2018-10, dan bagian awal/akhir periode tidak lengkap sehingga angka repeat cenderung bias turun.

---

## Q8. Metode pembayaran dominan

**Query:** `queries.sql` — Q8
**Hasil:** Metode pembayaran paling dominan adalah `Credit_card` dengan 76.505 order (rata-rata R$ 163,32). Berikutnya boleto (19.784 order, rata-rata R$ 145,03), lalu voucher (3.866 order, rata-rata R$ 65,70). Debit card memiliki 1.528 order (R$ 142,57), sedangkan not_defined hanya 3 order (R$ 0,00).

**Jadi apa:** `Credit_card` memimpin baik dari jumlah order maupun rata-rata nilai pembayaran, artinya metode ini menjadi pilihan utama pelanggan Olist dan memiliki nilai pembayaran rata-rata tertinggi. Sementara voucher punya rata-rata paling kecil (R$ 65,70), kemungkinan karena voucher digunakan untuk pembayaran bernilai lebih kecil atau sebagai bagian dari pembayaran. Jadi Olist sebaiknya menjaga kemudahan dan keandalan pembayaran menggunakan `Credit_card`, tetap menyediakan boleto sebagai alternatif penting, serta mengevaluasi penggunaan voucher agar manfaatnya bagi transaksi lebih jelas.

**Keterbatasan:**
- Satu order dapat menggunakan lebih dari satu metode pembayaran, sehingga order yang sama bisa terhitung dalam beberapa kelompok.
- `AVG(payment_value)` menghitung rata-rata per baris pembayaran, bukan total pembayaran per order.
- Metode not_defined hanya memiliki 3 order dengan rata-rata R$ 0,00, sehingga datanya terlalu sedikit untuk dijadikan dasar kesimpulan.
- Periode data hanya mencakup September 2016 hingga Oktober 2018, sehingga hasil analisis belum tentu mencerminkan pola pembayaran pelanggan pada periode setelahnya dan tidak dapat langsung menggambarkan kondisi Olist saat ini.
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
