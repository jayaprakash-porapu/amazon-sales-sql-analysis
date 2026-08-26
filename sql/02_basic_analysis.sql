-- 02. BASIC SQL ANALYSIS
-- Demonstrates SELECT, WHERE, GROUP BY, HAVING, ORDER BY, aggregates.

-- 1. Sample rows.
SELECT *
FROM amazon_sales
LIMIT 20;

-- 2. Orders above INR 1,000.
SELECT
    order_id,
    order_date,
    category,
    sku,
    qty,
    amount
FROM amazon_sales
WHERE amount > 1000
ORDER BY amount DESC;

-- 3. Total number of unique orders.
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM amazon_sales;

-- 4. Revenue from non-cancelled rows.
SELECT
    ROUND(SUM(amount), 2) AS total_revenue
FROM valid_sales
WHERE amount IS NOT NULL;

-- 5. Average line-item value.
SELECT
    ROUND(AVG(amount), 2) AS average_line_value
FROM valid_sales
WHERE amount IS NOT NULL;

-- 6. Sales by category.
SELECT
    category,
    COUNT(*) AS line_items,
    SUM(qty) AS units,
    ROUND(SUM(amount), 2) AS revenue
FROM valid_sales
GROUP BY category
ORDER BY revenue DESC;

-- 7. Categories generating more than INR 1,000,000.
SELECT
    category,
    ROUND(SUM(amount), 2) AS revenue
FROM valid_sales
GROUP BY category
HAVING SUM(amount) > 1000000
ORDER BY revenue DESC;

-- 8. Order status distribution.
SELECT
    status,
    COUNT(*) AS rows_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_rows
FROM amazon_sales
GROUP BY status
ORDER BY rows_count DESC;

-- 9. Top 10 destination states by revenue.
SELECT
    ship_state,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(amount), 2) AS revenue
FROM valid_sales
WHERE ship_state IS NOT NULL
GROUP BY ship_state
ORDER BY revenue DESC
LIMIT 10;
