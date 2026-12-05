-- =====================================================================
-- Tugas 2 DWBI (BBK3BAB3) - Validasi data warehouse di PostgreSQL Aiven
-- Basis data: defaultdb, skema: public
-- Semua kueri bersifat baca-saja.
-- =====================================================================

-- Kueri 01. Basis data dan skema aktif
SELECT current_database() AS database_aktif,
       current_schema()   AS skema_aktif;

-- Kueri 02. Jumlah baris aktual dan sumber
SELECT 'fact_sales' AS tabel, COUNT(*) AS jumlah_aktual, 3454 AS jumlah_sumber FROM public.fact_sales
UNION ALL SELECT 'dim_date',     COUNT(*), 730  FROM public.dim_date
UNION ALL SELECT 'dim_location', COUNT(*), 359  FROM public.dim_location
UNION ALL SELECT 'dim_product',  COUNT(*), 1539 FROM public.dim_product;

-- Kueri 03. Kunci primer dan kunci asing
SELECT c.conrelid::regclass AS tabel,
       pg_get_constraintdef(c.oid) AS definisi,
       c.convalidated AS tervalidasi
FROM pg_constraint AS c
WHERE c.conrelid IN (
        'public.fact_sales'::regclass,
        'public.dim_date'::regclass,
        'public.dim_location'::regclass,
        'public.dim_product'::regclass)
  AND c.contype IN ('p', 'f')
ORDER BY tabel, definisi;

-- Kueri 04. Kelengkapan nilai (baris yang mengandung NULL)
SELECT 'fact_sales: baris dengan NULL' AS pemeriksaan, COUNT(*) AS jumlah
FROM public.fact_sales AS f WHERE NOT (ROW(f.*) IS NOT NULL)
UNION ALL SELECT 'dim_date: baris dengan NULL', COUNT(*)
FROM public.dim_date AS d WHERE NOT (ROW(d.*) IS NOT NULL)
UNION ALL SELECT 'dim_location: baris dengan NULL', COUNT(*)
FROM public.dim_location AS l WHERE NOT (ROW(l.*) IS NOT NULL)
UNION ALL SELECT 'dim_product: baris dengan NULL', COUNT(*)
FROM public.dim_product AS p WHERE NOT (ROW(p.*) IS NOT NULL);

-- Kueri 05. Rentang transaksi dan pesanan unik
SELECT MIN(order_date) AS tanggal_awal,
       MAX(order_date) AS tanggal_akhir,
       COUNT(DISTINCT order_id) AS jumlah_pesanan
FROM public.fact_sales;

-- Kueri 06. Konsistensi penjualan dan diskon
SELECT 'Kuantitas nol atau negatif' AS pemeriksaan, COUNT(*) AS jumlah
FROM public.fact_sales WHERE quantity <= 0
UNION ALL SELECT 'Rasio diskon di luar 0-1', COUNT(*)
FROM public.fact_sales WHERE discount NOT BETWEEN 0 AND 1
UNION ALL SELECT 'Nilai penjualan negatif', COUNT(*)
FROM public.fact_sales WHERE sales < 0 OR gross_sales < 0
UNION ALL SELECT 'Sales melebihi gross_sales', COUNT(*)
FROM public.fact_sales WHERE sales >= 0 AND gross_sales >= 0 AND sales > gross_sales
UNION ALL SELECT 'Nominal diskon tidak sesuai selisih', COUNT(*)
FROM public.fact_sales WHERE discount_amount <> gross_sales - sales;

-- Kueri 07. Relasi fakta ke dimensi
SELECT 'Tanggal tanpa pasangan' AS pemeriksaan, COUNT(*) AS jumlah
FROM public.fact_sales AS f
LEFT JOIN public.dim_date AS d ON d.order_date = f.order_date
WHERE d.order_date IS NULL
UNION ALL SELECT 'Lokasi tanpa pasangan', COUNT(*)
FROM public.fact_sales AS f
LEFT JOIN public.dim_location AS l ON l.city_id = f.city_id
WHERE l.city_id IS NULL
UNION ALL SELECT 'Produk tanpa pasangan', COUNT(*)
FROM public.fact_sales AS f
LEFT JOIN public.dim_product AS p ON p.product_id = f.product_id
WHERE p.product_id IS NULL;

-- Kueri 08. Cakupan periode dan dimensi
SELECT 'Jumlah region' AS profil, COUNT(DISTINCT region) AS nilai FROM public.dim_location
UNION ALL SELECT 'Jumlah negara bagian', COUNT(DISTINCT state) FROM public.dim_location
UNION ALL SELECT 'Jumlah kota', COUNT(DISTINCT city) FROM public.dim_location
UNION ALL SELECT 'Jumlah kategori', COUNT(DISTINCT category) FROM public.dim_product
UNION ALL SELECT 'Jumlah subkategori', COUNT(DISTINCT sub_category) FROM public.dim_product
UNION ALL SELECT 'Jumlah produk', COUNT(*) FROM public.dim_product
UNION ALL SELECT 'Bulan dengan transaksi', COUNT(DISTINCT d.period)
FROM public.fact_sales AS f JOIN public.dim_date AS d ON d.order_date = f.order_date;

-- Kueri 09. Rentang dan total ukuran penjualan
SELECT 'quantity' AS kolom, MIN(quantity) AS minimum, MAX(quantity) AS maksimum, SUM(quantity) AS total FROM public.fact_sales
UNION ALL SELECT 'discount', MIN(discount), MAX(discount), NULL FROM public.fact_sales
UNION ALL SELECT 'gross_sales', MIN(gross_sales), MAX(gross_sales), SUM(gross_sales) FROM public.fact_sales
UNION ALL SELECT 'discount_amount', MIN(discount_amount), MAX(discount_amount), SUM(discount_amount) FROM public.fact_sales
UNION ALL SELECT 'sales', MIN(sales), MAX(sales), SUM(sales) FROM public.fact_sales;
