-- =====================================================================
-- Tugas 2 DWBI (BBK3BAB3) - Perhitungan enam KPI perspektif finansial
-- Agregasi bulanan (dim_date.period), 3 Jan 2022 - 31 Okt 2023 (22 bulan)
-- =====================================================================

-- KPI 1. Total Net Sales Revenue  (target >= 38.155,88 per bulan)
SELECT d.period,
       ROUND(SUM(f.sales), 2) AS net_sales_revenue
FROM public.fact_sales f
JOIN public.dim_date d ON f.order_date = d.order_date
GROUP BY d.period
ORDER BY d.period;

-- KPI 2. Monthly Sales Growth Rate / MoM  (target >= 5% per bulan)
WITH monthly_sales AS (
    SELECT d.period, SUM(f.sales) AS net_sales
    FROM public.fact_sales f
    JOIN public.dim_date d ON f.order_date = d.order_date
    GROUP BY d.period
)
SELECT period,
       ROUND(net_sales, 2) AS current_net_sales,
       ROUND(LAG(net_sales) OVER (ORDER BY period), 2) AS previous_net_sales,
       ROUND(((net_sales - LAG(net_sales) OVER (ORDER BY period))
              / NULLIF(LAG(net_sales) OVER (ORDER BY period), 0)) * 100, 2) AS sales_growth_mom_pct
FROM monthly_sales
ORDER BY period;

-- KPI 3. Average Order Value / AOV  (target >= 492,93 per pesanan)
SELECT d.period,
       ROUND(SUM(f.sales) / NULLIF(COUNT(DISTINCT f.order_id), 0), 2) AS average_order_value
FROM public.fact_sales f
JOIN public.dim_date d ON f.order_date = d.order_date
GROUP BY d.period
ORDER BY d.period;

-- KPI 4. Total Orders  (target >= 77 pesanan per bulan)
SELECT d.period,
       COUNT(DISTINCT f.order_id) AS total_orders
FROM public.fact_sales f
JOIN public.dim_date d ON f.order_date = d.order_date
GROUP BY d.period
ORDER BY d.period;

-- KPI 5. Effective Discount Rate  (target <= 20% per bulan)
SELECT d.period,
       ROUND((SUM(f.discount_amount) / NULLIF(SUM(f.gross_sales), 0)) * 100, 2) AS discount_rate_pct
FROM public.fact_sales f
JOIN public.dim_date d ON f.order_date = d.order_date
GROUP BY d.period
ORDER BY d.period;

-- KPI 6. Gross Sales Volume  (target >= 48.739,75 per bulan)
SELECT d.period,
       ROUND(SUM(f.gross_sales), 2) AS gross_sales_volume
FROM public.fact_sales f
JOIN public.dim_date d ON f.order_date = d.order_date
GROUP BY d.period
ORDER BY d.period;

-- ---------------------------------------------------------------------
-- Dasar target (rata-rata bulanan historis, 22 bulan)
-- ---------------------------------------------------------------------
WITH m AS (
    SELECT d.period,
           SUM(f.sales)               AS net_sales,
           SUM(f.gross_sales)         AS gross_sales,
           COUNT(DISTINCT f.order_id) AS orders
    FROM public.fact_sales f
    JOIN public.dim_date d ON f.order_date = d.order_date
    GROUP BY d.period
)
SELECT ROUND(AVG(net_sales), 2)          AS target_net_sales,   -- 38.155,88
       ROUND(AVG(net_sales / orders), 2) AS target_aov,         -- rata-rata AOV bulanan
       ROUND(AVG(orders), 2)             AS rata2_pesanan,      -- 77,36 -> 77
       ROUND(AVG(gross_sales), 2)        AS target_gross_sales  -- 48.739,75
FROM m;
