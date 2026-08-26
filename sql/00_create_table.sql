-- Amazon Sales SQL Analysis
-- PostgreSQL
-- Load data/amazon_sales.csv into this table after running this script.

DROP TABLE IF EXISTS amazon_sales_raw;

CREATE TABLE amazon_sales_raw (
    source_index        BIGINT,
    order_id            VARCHAR(30),
    order_date          DATE,
    status              VARCHAR(100),
    fulfilment          VARCHAR(30),
    sales_channel       VARCHAR(50),
    ship_service_level  VARCHAR(30),
    style               VARCHAR(50),
    sku                 VARCHAR(80),
    category            VARCHAR(50),
    size                VARCHAR(20),
    asin                VARCHAR(30),
    courier_status      VARCHAR(80),
    qty                 INTEGER,
    currency            VARCHAR(10),
    amount              NUMERIC(12,2),
    ship_city           VARCHAR(120),
    ship_state          VARCHAR(120),
    ship_postal_code    VARCHAR(20),
    ship_country        VARCHAR(10),
    promotion_ids       TEXT,
    b2b                 BOOLEAN,
    fulfilled_by        VARCHAR(50)
);

-- pgAdmin option:
-- Right-click amazon_sales_raw > Import/Export Data > Import
-- Select data/amazon_sales.csv, Format = csv, Header = Yes.
--
-- psql option (edit the absolute file path):
-- \copy amazon_sales_raw FROM 'data/amazon_sales.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

SELECT COUNT(*) AS imported_rows
FROM amazon_sales_raw;
