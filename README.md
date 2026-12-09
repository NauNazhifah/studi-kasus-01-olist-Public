# Studi Kasus 01 — Di Mana Uang Bocor?

Analisis SQL atas dataset marketplace Olist. Tujuh hari, satu pertanyaan: **di mana kebocoran uangnya?**

## Isi folder

| File | Isi |
|---|---|
| `INSTRUKSI-STUDI-KASUS-01.pdf` | Brief lengkap: kasus, 10 pertanyaan, alur 7 hari, rubrik |
| `schema.sql` | View DuckDB untuk 9 tabel CSV |
| `queries.sql` | Kerangka jawaban — tulis query-mu di sini |
| `findings.md` | Template laporan temuan |
| `data/` | Petunjuk download dataset + sample sintetis untuk uji pipeline |

## Mulai

1. Baca PDF sampai halaman terakhir.
2. Download dataset Olist dari Kaggle, taruh 9 CSV-nya di `data/`.
3. Install DuckDB:
   ```bash
   brew install duckdb
   ```
4. Dari folder ini:
   ```bash
   duckdb olist.duckdb
   ```
   lalu di prompt DuckDB:
   ```sql
   .read schema.sql
   ```
5. Uji: `SELECT COUNT(*) FROM orders;`
6. Buka `queries.sql`, jawab Q1.

## Uji cepat dengan data sample

Sebelum dataset asli siap, jalankan pipeline dengan data sintetis:

1. Buka `schema.sql`, ganti semua `data/` menjadi `data/sample/`.
2. Jalankan:
   ```bash
   duckdb sample.duckdb
   .read schema.sql
   ```

Data sample hanya untuk memastikan query berjalan. **Temuan akhir wajib dari dataset asli.**

## Penilaian

Rubrik ada di PDF (100 poin, lulus 70). Yang dinilai bukan cuma query benar, tapi apakah kamu bisa menjelaskan **kenapa** dan **jadi apa**.
