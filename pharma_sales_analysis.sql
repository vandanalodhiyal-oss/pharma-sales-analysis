-- 1. Check table load
SELECT 'sales_daily' AS table_name, COUNT(*) AS row_count, ROUND(SUM(total_volume)::numeric, 2) AS total_vol
FROM sales_daily
UNION ALL
SELECT 'sales_hourly', COUNT(*), ROUND(SUM(total_volume)::numeric, 2)
FROM sales_hourly
UNION ALL
SELECT 'sales_daily_long', COUNT(*), ROUND(SUM(sales_volume)::numeric, 2)
FROM sales_daily_long;


-- 2. 2017 drop kis dawai mein aaya aur 2018 mein kya hua
SELECT
    atc_code,
    ROUND(SUM(sales_volume) FILTER (WHERE year = 2016)::numeric, 2) AS sales_2016,
    ROUND(SUM(sales_volume) FILTER (WHERE year = 2017)::numeric, 2) AS sales_2017,
    ROUND(SUM(sales_volume) FILTER (WHERE year = 2018)::numeric, 2) AS sales_2018,
    ROUND(((SUM(sales_volume) FILTER (WHERE year = 2017) - SUM(sales_volume) FILTER (WHERE year = 2016))
        / NULLIF(SUM(sales_volume) FILTER (WHERE year = 2016), 0) * 100)::numeric, 2) AS change_2017_pct
FROM sales_daily_long
GROUP BY atc_code
ORDER BY change_2017_pct ASC;


-- 3. 2017 drop kis quarter mein aaya (2016 vs 2017 vs 2018)
SELECT
    quarter,
    ROUND(SUM(total_volume) FILTER (WHERE year = 2016)::numeric, 2) AS q_2016,
    ROUND(SUM(total_volume) FILTER (WHERE year = 2017)::numeric, 2) AS q_2017,
    ROUND(SUM(total_volume) FILTER (WHERE year = 2018)::numeric, 2) AS q_2018,
    ROUND(((SUM(total_volume) FILTER (WHERE year = 2017) - SUM(total_volume) FILTER (WHERE year = 2016))
        / NULLIF(SUM(total_volume) FILTER (WHERE year = 2016), 0) * 100)::numeric, 2) AS change_2017_pct
FROM sales_daily
GROUP BY quarter
ORDER BY quarter;


-- 4. Har dawai ka apna peak aur lowest month (2014-2018)
WITH drug_month AS (
    SELECT
        atc_code,
        month_name,
        AVG(sales_volume) AS avg_daily_sales,
        RANK() OVER (PARTITION BY atc_code ORDER BY AVG(sales_volume) DESC) AS high_rnk,
        RANK() OVER (PARTITION BY atc_code ORDER BY AVG(sales_volume) ASC) AS low_rnk
    FROM sales_daily_long
    WHERE is_partial_year = FALSE
    GROUP BY atc_code, month_name
)
SELECT
    atc_code,
    month_name,
    ROUND(avg_daily_sales::numeric, 2) AS avg_daily_sales,
    CASE WHEN high_rnk = 1 THEN 'Peak' ELSE 'Lowest' END AS season_type
FROM drug_month
WHERE high_rnk = 1 OR low_rnk = 1
ORDER BY atc_code, season_type DESC;


-- 5. Cumulative share (kaunsi dawaiyan mil kar ~80% bikri laati hain)
WITH cat_sales AS (
    SELECT atc_code, SUM(sales_volume) AS total_sales
    FROM sales_daily_long
    GROUP BY atc_code
)
SELECT
    atc_code,
    ROUND(total_sales::numeric, 2) AS total_sales,
    ROUND((total_sales / SUM(total_sales) OVER () * 100)::numeric, 2) AS share_pct,
    ROUND((SUM(total_sales) OVER (ORDER BY total_sales DESC)
        / SUM(total_sales) OVER () * 100)::numeric, 2) AS cumulative_pct
FROM cat_sales
ORDER BY total_sales DESC;


-- 6. Real spikes/outliers (jo din apne mahine ke average se 2x zyada bike)
WITH monthly_avg AS (
    SELECT
        sale_date,
        weekday_name,
        total_volume,
        AVG(total_volume) OVER (PARTITION BY year, month) AS month_avg
    FROM sales_daily
    WHERE is_zero_sale = FALSE
)
SELECT
    sale_date::date AS sale_date,
    weekday_name,
    ROUND(total_volume::numeric, 2) AS total_volume,
    ROUND(month_avg::numeric, 2) AS month_avg,
    ROUND((total_volume / NULLIF(month_avg, 0))::numeric, 2) AS times_normal
FROM monthly_avg
WHERE total_volume > month_avg * 2
ORDER BY times_normal DESC;


-- 7. Zero-sale dinon ka daily average par asar (2014-2018)
SELECT
    ROUND(AVG(total_volume)::numeric, 2) AS avg_with_zero_days,
    ROUND(AVG(total_volume) FILTER (WHERE is_zero_sale = FALSE)::numeric, 2) AS avg_without_zero_days,
    COUNT(*) FILTER (WHERE is_zero_sale = TRUE) AS zero_sale_days
FROM sales_daily
WHERE is_partial_year = FALSE;


-- 8. Weekday vs Weekend hourly rush (JOIN)
SELECT
    h.hour,
    ROUND(AVG(h.total_volume) FILTER (WHERE d.is_weekend = FALSE)::numeric, 2) AS weekday_avg,
    ROUND(AVG(h.total_volume) FILTER (WHERE d.is_weekend = TRUE)::numeric, 2) AS weekend_avg
FROM sales_hourly h
JOIN sales_daily d
    ON h.sale_datetime::date = d.sale_date::date
WHERE d.is_partial_year = FALSE
GROUP BY h.hour
ORDER BY h.hour;