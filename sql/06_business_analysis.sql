-- 06. BUSINESS ANALYSIS
-- Portfolio queries tied to real business questions.

-- Q1. Executive KPI summary.
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(qty) AS total_units,
    ROUND(SUM(amount), 2) AS total_revenue,
    ROUND(SUM(amount) / NULLIF(COUNT(DISTINCT order_id), 0), 2) AS avg_order_value
FROM valid_sales;

-- Q2. Cancellation rate.
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT order_id) FILTER (
        WHERE status ILIKE '%cancelled%'
    ) AS cancelled_orders,
    ROUND(
        100.0 * COUNT(DISTINCT order_id) FILTER (
            WHERE status ILIKE '%cancelled%'
        ) / NULLIF(COUNT(DISTINCT order_id), 0),
        2
    ) AS cancellation_rate_pct
FROM amazon_sales;

-- Q3. Revenue by category.
SELECT
    category,
    SUM(qty) AS units_sold,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(amount), 2) AS revenue,
    ROUND(100.0 * SUM(amount) / SUM(SUM(amount)) OVER (), 2) AS revenue_share_pct
FROM valid_sales
GROUP BY category
ORDER BY revenue DESC;

-- Q4. Top 10 SKUs by revenue.
SELECT
    sku,
    category,
    SUM(qty) AS units_sold,
    ROUND(SUM(amount), 2) AS revenue
FROM valid_sales
GROUP BY sku, category
ORDER BY revenue DESC
LIMIT 10;

-- Q5. Top 10 cities by revenue.
SELECT
    ship_city,
    ship_state,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(amount), 2) AS revenue
FROM valid_sales
WHERE ship_city IS NOT NULL
GROUP BY ship_city, ship_state
ORDER BY revenue DESC
LIMIT 10;

-- Q6. Sales channel performance.
SELECT
    sales_channel,
    COUNT(DISTINCT order_id) AS orders,
    SUM(qty) AS units,
    ROUND(SUM(amount), 2) AS revenue
FROM valid_sales
GROUP BY sales_channel
ORDER BY revenue DESC;

-- Q7. Fulfilment method performance.
SELECT
    fulfilment,
    COUNT(DISTINCT order_id) AS orders,
    SUM(qty) AS units,
    ROUND(SUM(amount), 2) AS revenue
FROM valid_sales
GROUP BY fulfilment
ORDER BY revenue DESC;

-- Q8. Shipping service level performance.
SELECT
    ship_service_level,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(amount), 2) AS revenue
FROM valid_sales
GROUP BY ship_service_level
ORDER BY revenue DESC;

-- Q9. B2B vs B2C.
SELECT
    CASE WHEN b2b THEN 'B2B' ELSE 'B2C' END AS customer_type,
    COUNT(DISTINCT order_id) AS orders,
    SUM(qty) AS units,
    ROUND(SUM(amount), 2) AS revenue
FROM valid_sales
GROUP BY CASE WHEN b2b THEN 'B2B' ELSE 'B2C' END
ORDER BY revenue DESC;

-- Q10. Size demand by units sold.
SELECT
    size,
    SUM(qty) AS units_sold,
    ROUND(SUM(amount), 2) AS revenue
FROM valid_sales
GROUP BY size
ORDER BY units_sold DESC;

-- Q11. Daily sales trend.
SELECT
    order_date,
    COUNT(DISTINCT order_id) AS orders,
    SUM(qty) AS units,
    ROUND(SUM(amount), 2) AS revenue
FROM valid_sales
GROUP BY order_date
ORDER BY order_date;

-- Q12. Best-selling category in each state.
WITH state_category_sales AS (
    SELECT
        ship_state,
        category,
        SUM(amount) AS revenue
    FROM valid_sales
    WHERE ship_state IS NOT NULL
    GROUP BY ship_state, category
),
ranked AS (
    SELECT
        ship_state,
        category,
        revenue,
        RANK() OVER (
            PARTITION BY ship_state
            ORDER BY revenue DESC
        ) AS category_rank
    FROM state_category_sales
)
SELECT
    ship_state,
    category,
    ROUND(revenue, 2) AS revenue
FROM ranked
WHERE category_rank = 1
ORDER BY revenue DESC;
