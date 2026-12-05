# Dashboard KPI Penjualan — Perspektif Finansial

Tugas 2 mata kuliah **Data Warehouse dan Business Intelligence (BBK3BAB3)**, Program Studi S1 Sistem Informasi, Universitas Telkom (2026).

Repositori ini adalah backup kueri SQL dan dokumentasi dashboard. Dashboard sendiri dibuat di Looker Studio (Data Studio) dan membaca data langsung dari PostgreSQL di Aiven.

🔗 **Dashboard:** https://datastudio.google.com/reporting/3c535e3a-5a70-4f55-87ed-622a200c3aa7

## Data warehouse

| Komponen | Keterangan |
|---|---|
| Basis data | PostgreSQL 18.7 di Aiven (paket Free-1-1gb), basis data `defaultdb`, skema `public` |
| Skema | Star schema: `fact_sales` + `dim_date`, `dim_location`, `dim_product` |
| Periode transaksi | 3 Januari 2022 – 31 Oktober 2023 (22 bulan) |
| Volume | 3.454 baris fakta, 1.688 pesanan unik |
| Total | Net sales 839.429,30 · Gross sales 1.072.274,44 · Diskon 232.845,14 |

Nilai moneter ditulis tanpa simbol mata uang karena berkas sumber tidak menyebutkan satuannya.

## Enam KPI

| No | KPI | Rumus | Target |
|---|---|---|---|
| 1 | Total Net Sales Revenue | `SUM(sales)` | ≥ 38.155,88 / bulan |
| 2 | Monthly Sales Growth (MoM) | `(Net bulan ini − Net bulan lalu) / Net bulan lalu` | ≥ 5% / bulan |
| 3 | Average Order Value (AOV) | `SUM(sales) / COUNT(DISTINCT order_id)` | ≥ 492,93 / pesanan |
| 4 | Total Orders | `COUNT(DISTINCT order_id)` | ≥ 77 / bulan |
| 5 | Effective Discount Rate | `SUM(discount_amount) / SUM(gross_sales)` | ≤ 20% / bulan |
| 6 | Gross Sales Volume | `SUM(gross_sales)` | ≥ 48.739,75 / bulan |

Target diambil dari rata-rata bulanan historis selama 22 bulan, kecuali MoM (5%) dan diskon (batas atas 20%).

## Isi repositori

```
sql/
├── 01_validasi_data.sql                  # Kueri 01–09: jumlah baris, relasi, NULL, konsistensi, profil
├── 02_kpi_bulanan.sql                    # Perhitungan 6 KPI per bulan + dasar penentuan target
└── 03_looker_kueri_khusus_mom_bulanan.sql # Kueri khusus sumber "MoM Bulanan" di Looker Studio
```

## Susunan dashboard

**Header:** judul, periode data, dan sumber.

**Filter:**
- *Kontrol rentang tanggal* (`order_date`), default 1–31 Okt 2023
- *Wilayah* (`region`)
- *Kategori Produk* (`category`)

**Baris KPI (6 kartu):** mengikuti kontrol tanggal, sehingga memilih satu bulan menampilkan KPI bulan tersebut.
- Total Net Sales, AOV, Total Pesanan, Rasio Diskon Efektif, Gross Sales → sumber `PostgreSQL - defaultdb`
- MoM Growth → sumber `PostgreSQL - MoM Bulanan` (metrik `pertumbuhan_mom`, dimensi tanggal `bulan`)

**Grafik tren (rentang tetap 1 Jan 2022 – 31 Okt 2023, dengan garis target):**
- Pendapatan Bersih per bulan (garis)
- Rata-rata Nilai Pesanan per bulan (garis)
- Jumlah Pesanan per bulan (batang)
- Penjualan Kotor per bulan (batang)
- Pertumbuhan MoM (%) per bulan (garis)

**Grafik pendukung (ikut semua filter):**
- Meteran Rasio Diskon Efektif (target maks. 20%)
- Pendapatan Bersih per wilayah (batang)
- Kontribusi Pendapatan Bersih per kategori (donat)
- Tabel subkategori: Rasio Diskon dan Pendapatan Bersih

## Catatan penting

- **Kartu MoM tidak ikut filter Wilayah/Kategori**, karena sumber MoM Bulanan dihitung untuk total perusahaan per bulan.
- Kartu MoM sengaja memakai sumber terpisah, bukan fitur "Periode sebelumnya". Fitur itu membandingkan dengan jumlah hari yang sama ke belakang, sehingga untuk Oktober hasilnya −41,9%, bukan −39,55% seperti di SQL.
- Kredensial database tidak disimpan di repositori ini.

## Cara membangun ulang (ringkas)

1. Di Looker Studio: **Tambahkan data → PostgreSQL**, isi koneksi Aiven (SSL *require*), lalu pilih tabel/kueri gabungan fakta + dimensi sebagai sumber `defaultdb`.
2. Tambahkan sumber kedua dengan **Kueri khusus** dari `sql/03_looker_kueri_khusus_mom_bulanan.sql`, lalu set tipe `pertumbuhan_mom` ke **Persen**.
3. Buat kolom kalkulasi: `AOV = SUM(sales)/COUNT_DISTINCT(order_id)`, `Effective Discount Rate = SUM(discount_amount)/SUM(gross_sales)`.
4. Susun komponen sesuai bagian *Susunan dashboard*. Untuk semua kartu, set dimensi rentang tanggal ke `order_date`/`bulan` dan filter tanggal ke *Otomatis*.
5. Di **Kredensial data**, pakai *Kredensial pemilik* supaya dashboard bisa dibuka publik.
