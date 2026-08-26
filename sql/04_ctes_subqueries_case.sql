-- 04. CTEs, SUBQUERIES & CASE

-- 1. CTE: monthly revenue.
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS month,
        SUM(amount) AS revenue
    FROM valid_sales
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    month,
    ROUND(revenue, 2) AS revenue
FROM monthly_sales
ORDER BY month;

-- 2. Subquery: categories performing above average category revenue.
SELECT
    category,
    ROUND(SUM(amount), 2) AS category_revenue
FROM valid_sales
GROUP BY category
HAVING SUM(amount) > (
    SELECT AVG(category_revenue)
    FROM (
        SELECT SUM(amount) AS category_revenue
        FROM valid_sales
        GROUP BY category
    ) x
)
ORDER BY category_revenue DESC;

-- 3. CASE: classify order value.
SELECT
    order_id,
    amount,
    CASE
        WHEN amount IS NULL THEN 'Unknown'
        WHEN amount >= 1000 THEN 'High Value'
        WHEN amount >= 500 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS value_segment
FROM valid_sales
ORDER BY amount DESC NULLS LAST;

-- 4. CASE: B2B vs B2C revenue.
SELECT
    CASE WHEN b2b THEN 'B2B' ELSE 'B2C' END AS customer_type,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(amount), 2) AS revenue
FROM valid_sales
GROUP BY CASE WHEN b2b THEN 'B2B' ELSE 'B2C' END
ORDER BY revenue DESC;

-- 5. CTE: fulfillment performance.
WITH fulfilment_summary AS (
    SELECT
        fulfilment,
        COUNT(DISTINCT order_id) AS orders,
        SUM(amount) FILTER (WHERE status NOT ILIKE '%cancelled%') AS revenue,
        COUNT(*) FILTER (WHERE status ILIKE '%cancelled%') AS cancelled_rows,
        COUNT(*) AS total_rows
    FROM amazon_sales
    GROUP BY fulfilment
)
SELECT
    fulfilment,
    orders,
    ROUND(revenue, 2) AS revenue,
    cancelled_rows,
    ROUND(100.0 * cancelled_rows / NULLIF(total_rows, 0), 2) AS cancellation_rate_pct
FROM fulfilment_summary
ORDER BY revenue DESC NULLS LAST;
