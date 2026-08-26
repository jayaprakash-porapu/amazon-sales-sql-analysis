-- 05. WINDOW FUNCTIONS
-- Demonstrates ROW_NUMBER, RANK, DENSE_RANK, LAG, LEAD and running totals.

-- 1. ROW_NUMBER: highest-revenue SKU in each category.
WITH product_sales AS (
    SELECT
        category,
        sku,
        SUM(amount) AS revenue
    FROM valid_sales
    GROUP BY category, sku
),
numbered AS (
    SELECT
        category,
        sku,
        revenue,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY revenue DESC
        ) AS row_num
    FROM product_sales
)
SELECT
    category,
    sku,
    ROUND(revenue, 2) AS revenue,
    row_num
FROM numbered
WHERE row_num <= 5
ORDER BY category, row_num;

-- 2. RANK: rank states by revenue.
WITH state_sales AS (
    SELECT
        ship_state,
        SUM(amount) AS revenue
    FROM valid_sales
    WHERE ship_state IS NOT NULL
    GROUP BY ship_state
)
SELECT
    ship_state,
    ROUND(revenue, 2) AS revenue,
    RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM state_sales
ORDER BY revenue_rank;

-- 3. Monthly revenue with LAG and month-over-month growth.
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS month,
        SUM(amount) AS revenue
    FROM valid_sales
    GROUP BY DATE_TRUNC('month', order_date)
),
comparison AS (
    SELECT
        month,
        revenue,
        LAG(revenue) OVER (ORDER BY month) AS previous_month_revenue
    FROM monthly_sales
)
SELECT
    month,
    ROUND(revenue, 2) AS revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        100.0 * (revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0),
        2
    ) AS mom_growth_pct
FROM comparison
ORDER BY month;

-- 4. LEAD: compare each month with the following month.
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS month,
        SUM(amount) AS revenue
    FROM valid_sales
    GROUP BY DATE_TRUNC('month', order_date)
)
SELECT
    month,
    ROUND(revenue, 2) AS revenue,
    ROUND(LEAD(revenue) OVER (ORDER BY month), 2) AS next_month_revenue
FROM monthly_sales
ORDER BY month;

-- 5. Running cumulative revenue.
WITH daily_sales AS (
    SELECT
        order_date,
        SUM(amount) AS daily_revenue
    FROM valid_sales
    GROUP BY order_date
)
SELECT
    order_date,
    ROUND(daily_revenue, 2) AS daily_revenue,
    ROUND(
        SUM(daily_revenue) OVER (
            ORDER BY order_date
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS cumulative_revenue
FROM daily_sales
ORDER BY order_date;
