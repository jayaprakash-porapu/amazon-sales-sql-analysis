# Data Dictionary

| Column | Meaning |
|---|---|
| source_index | Original row index from source file |
| order_id | Amazon order identifier |
| order_date | Order date |
| status | Order/shipping status |
| fulfilment | Fulfilment owner |
| sales_channel | Sales channel |
| ship_service_level | Shipping service level |
| style | Product style code |
| sku | Stock keeping unit |
| category | Product category |
| size | Product size |
| asin | Amazon Standard Identification Number |
| courier_status | Courier status |
| qty | Quantity on the row |
| currency | Transaction currency |
| amount | Sales amount |
| ship_city | Destination city |
| ship_state | Destination state |
| ship_postal_code | Destination postal code |
| ship_country | Destination country |
| promotion_ids | Promotion identifiers |
| b2b | Whether the transaction is business-to-business |
| fulfilled_by | Fulfilment provider where available |

## Analytical convention

For revenue analysis, the project uses the `valid_sales` view, which excludes rows whose status contains `Cancelled`. Missing amount values are left as NULL rather than imputed.
