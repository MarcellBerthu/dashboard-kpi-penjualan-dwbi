-- =====================================================================
-- Kueri khusus untuk sumber data "PostgreSQL - MoM Bulanan" di Looker Studio
-- Dipakai oleh: kartu "MoM Growth Net Sales" dan grafik "Pertumbuhan MoM (%)"
--
-- Kolom yang dihasilkan:
--   bulan            DATE    -> Dimensi rentang tanggal (ikut kontrol tanggal)
--   periode          TEXT    -> Dimensi sumbu X grafik (YYYY-MM)
--   pertumbuhan_mom  NUMERIC -> Rasio (0,05 = 5%); set tipe "Persen" di Looker
--
-- Catatan: kueri ini setara dengan yang dipasang di dashboard. Sumber ini
-- tidak punya kolom region/category, jadi kartu MoM tidak ikut filter
-- Wilayah dan Kategori Produk.
-- =====================================================================
WITH m AS (
    SELECT d.period,
           SUM(f.sales) AS net_sales
    FROM public.fact_sales f
    JOIN public.dim_date d ON f.order_date = d.order_date
    GROUP BY d.period
)
SELECT TO_DATE(period || '-01', 'YYYY-MM-DD') AS bulan,
       period AS periode,
       (net_sales - LAG(net_sales) OVER (ORDER BY period))
         / NULLIF(LAG(net_sales) OVER (ORDER BY period), 0) AS pertumbuhan_mom
FROM m
ORDER BY period;
