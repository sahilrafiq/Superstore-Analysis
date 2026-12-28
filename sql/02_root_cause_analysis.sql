-- Query 1: Which Sub-Categories are losing the most money?
SELECT
    category,
    sub_category,
    COUNT(*) AS line_items,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS margin_pct,
    ROUND(AVG(discount) * 100, 1) AS avg_discount_pct
FROM superstore_clean
GROUP BY category, sub_category
ORDER BY total_profit ASC
LIMIT 10;

-- Query 2: At what Discount level does Profit flip negative? (The Discount Cliff)
SELECT
    discount_bucket,
    COUNT(*) AS line_items,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS margin_pct,
    ROUND(100.0 * AVG(is_loss), 1) AS pct_loss_rows
FROM superstore_clean
GROUP BY discount_bucket
ORDER BY margin_pct DESC;

-- Query 3: Top 5 Worst-Performing States (CTE + Window Function)
WITH state_summary AS (
    SELECT
        region,
        state,
        COUNT(*) AS line_items,
        ROUND(SUM(sales), 2) AS total_sales,
        ROUND(SUM(profit), 2) AS total_profit,
        ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS margin_pct,
        ROUND(AVG(discount) * 100, 1) AS avg_discount_pct
    FROM superstore_clean
    GROUP BY region, state
)
SELECT *, RANK() OVER (ORDER BY total_profit ASC) AS loss_rank
FROM state_summary
ORDER BY loss_rank
LIMIT 5;

-- Query 4: Which Region x Category combinations hurt Profit most?
SELECT
    region,
    category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(100.0 * SUM(profit) / SUM(sales), 2) AS margin_pct,
    ROUND(AVG(discount) * 100, 1) AS avg_discount_pct
FROM superstore_clean
GROUP BY region, category
ORDER BY total_profit ASC;