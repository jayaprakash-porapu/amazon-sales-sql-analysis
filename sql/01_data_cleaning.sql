-- 01. DATA CLEANING & DATA QUALITY CHECKS

-- Row count and date range.
SELECT
    COUNT(*) AS total_rows,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date
FROM amazon_sales_raw;

-- Missing-value audit for important analytical columns.
SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE order_date IS NULL) AS missing_order_date,
    COUNT(*) FILTER (WHERE sku IS NULL) AS missing_sku,
    COUNT(*) FILTER (WHERE category IS NULL) AS missing_category,
    COUNT(*) FILTER (WHERE amount IS NULL) AS missing_amount,
    COUNT(*) FILTER (WHERE ship_state IS NULL) AS missing_state
FROM amazon_sales_raw;

-- Check duplicated source rows.
SELECT
    order_id,
    sku,
    order_date,
    COUNT(*) AS duplicate_count
FROM amazon_sales_raw
GROUP BY order_id, sku, order_date
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- Inspect all order statuses and their frequency.
SELECT
    status,
    COUNT(*) AS rows_count
FROM amazon_sales_raw
GROUP BY status
ORDER BY rows_count DESC;

-- Create an analysis-ready table.
-- DISTINCT removes exact duplicate rows while retaining legitimate
-- multi-item orders where one order_id contains multiple SKUs.
DROP TABLE IF EXISTS amazon_sales;

CREATE TABLE amazon_sales AS
SELECT DISTINCT
    source_index,
    TRIM(order_id) AS order_id,
    order_date,
    TRIM(status) AS status,
    TRIM(fulfilment) AS fulfilment,
    TRIM(sales_channel) AS sales_channel,
    TRIM(ship_service_level) AS ship_service_level,
    TRIM(style) AS style,
    TRIM(sku) AS sku,
    TRIM(category) AS category,
    TRIM(size) AS size,
    TRIM(asin) AS asin,
    TRIM(courier_status) AS courier_status,
    COALESCE(qty, 0) AS qty,
    UPPER(TRIM(currency)) AS currency,
    amount,
    INITCAP(TRIM(ship_city)) AS ship_city,
    INITCAP(TRIM(ship_state)) AS ship_state,
    TRIM(ship_postal_code) AS ship_postal_code,
    UPPER(TRIM(ship_country)) AS ship_country,
    promotion_ids,
    COALESCE(b2b, FALSE) AS b2b,
    TRIM(fulfilled_by) AS fulfilled_by
FROM amazon_sales_raw;

CREATE INDEX IF NOT EXISTS idx_amazon_sales_order_id ON amazon_sales(order_id);
CREATE INDEX IF NOT EXISTS idx_amazon_sales_order_date ON amazon_sales(order_date);
CREATE INDEX IF NOT EXISTS idx_amazon_sales_sku ON amazon_sales(sku);
CREATE INDEX IF NOT EXISTS idx_amazon_sales_category ON amazon_sales(category);
CREATE INDEX IF NOT EXISTS idx_amazon_sales_state ON amazon_sales(ship_state);

-- Create a reusable view for non-cancelled sales.
DROP VIEW IF EXISTS valid_sales;

CREATE VIEW valid_sales AS
SELECT *
FROM amazon_sales
WHERE status NOT ILIKE '%cancelled%';

SELECT COUNT(*) AS cleaned_rows
FROM amazon_sales;
