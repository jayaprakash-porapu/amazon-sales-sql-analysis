-- 03. JOINS & NORMALIZATION
-- The source is a flat sales file. This script derives dimensions and
-- a fact table so JOIN skills can be demonstrated with genuine relationships.

DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_location;

CREATE TABLE dim_product AS
SELECT
    ROW_NUMBER() OVER (ORDER BY sku) AS product_key,
    sku,
    MAX(style) AS style,
    MAX(category) AS category,
    MAX(asin) AS asin
FROM amazon_sales
WHERE sku IS NOT NULL
GROUP BY sku;

ALTER TABLE dim_product ADD PRIMARY KEY (product_key);
CREATE UNIQUE INDEX idx_dim_product_sku ON dim_product(sku);

CREATE TABLE dim_location AS
SELECT
    ROW_NUMBER() OVER (
        ORDER BY ship_city, ship_state, ship_postal_code, ship_country
    ) AS location_key,
    ship_city,
    ship_state,
    ship_postal_code,
    ship_country
FROM (
    SELECT DISTINCT
        ship_city,
        ship_state,
        ship_postal_code,
        ship_country
    FROM amazon_sales
) x;

ALTER TABLE dim_location ADD PRIMARY KEY (location_key);

CREATE TABLE fact_sales AS
SELECT
    s.source_index AS sale_key,
    s.order_id,
    s.order_date,
    p.product_key,
    l.location_key,
    s.status,
    s.fulfilment,
    s.sales_channel,
    s.ship_service_level,
    s.size,
    s.courier_status,
    s.qty,
    s.currency,
    s.amount,
    s.b2b,
    s.fulfilled_by
FROM amazon_sales s
LEFT JOIN dim_product p
    ON s.sku = p.sku
LEFT JOIN dim_location l
    ON COALESCE(s.ship_city, '') = COALESCE(l.ship_city, '')
   AND COALESCE(s.ship_state, '') = COALESCE(l.ship_state, '')
   AND COALESCE(s.ship_postal_code, '') = COALESCE(l.ship_postal_code, '')
   AND COALESCE(s.ship_country, '') = COALESCE(l.ship_country, '');

CREATE INDEX idx_fact_sales_product_key ON fact_sales(product_key);
CREATE INDEX idx_fact_sales_location_key ON fact_sales(location_key);

-- INNER JOIN: product performance.
SELECT
    p.category,
    p.sku,
    SUM(f.qty) AS units_sold,
    ROUND(SUM(f.amount), 2) AS revenue
FROM fact_sales f
INNER JOIN dim_product p
    ON f.product_key = p.product_key
WHERE f.status NOT ILIKE '%cancelled%'
GROUP BY p.category, p.sku
ORDER BY revenue DESC
LIMIT 20;

-- LEFT JOIN: keep every product, including any product with no valid sales.
SELECT
    p.product_key,
    p.sku,
    p.category,
    COALESCE(SUM(f.amount) FILTER (
        WHERE f.status NOT ILIKE '%cancelled%'
    ), 0) AS revenue
FROM dim_product p
LEFT JOIN fact_sales f
    ON p.product_key = f.product_key
GROUP BY p.product_key, p.sku, p.category
ORDER BY revenue DESC;

-- JOIN three analytical tables.
SELECT
    l.ship_state,
    p.category,
    COUNT(DISTINCT f.order_id) AS orders,
    SUM(f.qty) AS units,
    ROUND(SUM(f.amount), 2) AS revenue
FROM fact_sales f
INNER JOIN dim_product p
    ON f.product_key = p.product_key
INNER JOIN dim_location l
    ON f.location_key = l.location_key
WHERE f.status NOT ILIKE '%cancelled%'
GROUP BY l.ship_state, p.category
ORDER BY revenue DESC
LIMIT 30;
