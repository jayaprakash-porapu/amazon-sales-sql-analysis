# Amazon Sales SQL Analysis

A PostgreSQL portfolio project analyzing **128,975 Amazon sales line items** to demonstrate practical SQL, data cleaning, relational modeling, joins, CTEs, subqueries, CASE expressions, window functions, and business analysis.

## Project Overview

This project uses an Amazon sales report covering **31 Mar 2022 to 29 Jun 2022**.  
The source contains order, product, fulfillment, shipping, geography, B2B, quantity, and sales-value fields.

### Dataset snapshot

- Rows: **128,975**
- Columns used: **23**
- Unique order IDs: **120,378**
- Unique SKUs: **7,195**
- Product categories: **9**
- Missing amount values: **7,795**

## Key Findings

Using non-cancelled rows for revenue analysis:

- Revenue: **₹71,673,394.00**
- Valid unique orders: **103,193**
- Average order value: **₹694.56**
- Cancelled row rate: **14.21%**
- Highest-revenue category: **Set — ₹35,731,673.00**
- Highest-revenue destination state: **MAHARASHTRA — ₹12,224,770.00**

> These figures are generated from the included dataset. Revenue excludes rows whose status contains `Cancelled`.

## SQL Skills Demonstrated

`SELECT` · `WHERE` · `GROUP BY` · `HAVING` · `ORDER BY` · `INNER JOIN` · `LEFT JOIN` · CTEs · Subqueries · `CASE` · Aggregations · `ROW_NUMBER()` · `RANK()` · `LAG()` · `LEAD()` · Running totals · `PARTITION BY` · PostgreSQL `FILTER`

## Repository Structure

```text
amazon-sales-sql-analysis/
├── README.md
├── DATA_DICTIONARY.md
├── data/
│   └── amazon_sales.csv
├── sql/
│   ├── 00_create_table.sql
│   ├── 01_data_cleaning.sql
│   ├── 02_basic_analysis.sql
│   ├── 03_joins.sql
│   ├── 04_ctes_subqueries_case.sql
│   ├── 05_window_functions.sql
│   └── 06_business_analysis.sql
└── screenshots/
    ├── revenue_by_category.png
    ├── top_states_by_revenue.png
    └── monthly_revenue.png
```

## Business Questions Answered

1. What are total revenue, orders, units, and average order value?
2. What is the cancellation rate?
3. Which product categories generate the most revenue?
4. Which SKUs generate the most revenue?
5. Which cities and states contribute the most sales?
6. How do sales vary by channel and fulfillment method?
7. How does B2B performance compare with B2C?
8. Which product sizes have the highest demand?
9. How does revenue change by day and month?
10. What is month-over-month revenue growth?
11. What are the top products within each category?
12. Which category performs best within each state?

## How to Run

### 1. Create a PostgreSQL database

Example database name:

```sql
CREATE DATABASE amazon_sales_analysis;
```

Connect to that database.

### 2. Create the raw table

Run:

```text
sql/00_create_table.sql
```

### 3. Import the CSV

In pgAdmin:

1. Expand **Schemas > public > Tables**.
2. Right-click `amazon_sales_raw`.
3. Choose **Import/Export Data**.
4. Select `data/amazon_sales.csv`.
5. Format: **CSV**.
6. Header: **Yes**.
7. Import the file.

Confirm:

```sql
SELECT COUNT(*) FROM amazon_sales_raw;
```

Expected row count:

```text
128975
```

### 4. Run the SQL scripts in order

```text
01_data_cleaning.sql
02_basic_analysis.sql
03_joins.sql
04_ctes_subqueries_case.sql
05_window_functions.sql
06_business_analysis.sql
```

## Data Modeling

The original source is a flat sales table. To demonstrate relational SQL properly, `03_joins.sql` derives:

- `dim_product`
- `dim_location`
- `fact_sales`

The resulting fact table is joined to dimensions with surrogate keys, allowing practical `INNER JOIN` and `LEFT JOIN` analysis without inventing unrelated external data.

## Analysis Notes

- A source row is treated as an order line, not necessarily a complete order.
- Revenue queries exclude cancelled rows through the `valid_sales` view.
- Missing `amount` values remain NULL.
- Postal codes are stored as text because they are identifiers, not measures.
- The project retains the source data while creating a separate analysis-ready table.

## Visual Results

### Revenue by Category

![Revenue by Category](screenshots/revenue_by_category.png)

### Top States by Revenue

![Top States by Revenue](screenshots/top_states_by_revenue.png)

### Monthly Revenue

![Monthly Revenue](screenshots/monthly_revenue.png)

## Tools

- PostgreSQL
- pgAdmin
- SQL
- Python/Pandas used only to prepare the repository dataset and validation outputs

## Portfolio Value

This repository demonstrates an end-to-end analyst workflow: raw data inspection, data-quality checks, SQL cleaning, normalization, joins, KPI development, advanced window functions, and business-focused analysis.
