# Build steps

This log records, in order, how the model was built. Every step below is taken from the queries and model stored in the `.pbix`. The matching M code is in [`../src/power_query`](../src/power_query).

## Step 1. Connect and stage the source

- Connect to `dataset.xlsx` (22 sheets) with `Excel.Workbook`.
- Create **one staging query per sheet**. Each one navigates to the sheet, promotes headers and sets data types. Staging queries are not loaded into the model; they only feed other queries.
- One small lookup, `channels` (channel code to channel name), is typed in directly as an embedded table rather than read from the workbook.

Staging queries: `Address`, `CAMPAIGN_LOG`, `CUST_MASTER`, `INVOICES`, `ORDERS_2025`, `ORDERS_2026`, `campaign_skus`, `channels`, `cities`, `customer_contacts`, `exchange_rates`, `inventory`, `invoice_lines`, `order_line_items`, `orders`, `payments`, `products`, `regions`, `sales_targets`, `shipments`, `subcategories`, `user_details`.

## Step 2. Clean the staging data

| Query | Cleaning applied |
|---|---|
| `customer_contacts` | Keep only rows where `IsPrimary = true` (one contact per customer) |
| `subcategories` | Split `CategorySubcategory` on `\|` into `category` and `subcategory`; capitalise subcategory text |
| `orders` | Append `ORDERS_2025` and `ORDERS_2026`; remove `LegacyRef`, `SourceFile`, `GiftMessage`, `OrderNotes` |
| `inventory` | Unpivot the 12 month columns (`2025-01` ... `2025-12`) into rows; convert the month label to a date |
| `exchange_rates` | Rename columns to snake_case (loaded as staging only; not used by a model table) |

## Step 3. Build the dimension tables

| Table | How it is built |
|---|---|
| `dim_customer` | Start from `CUST_MASTER`; filter out `CustomerID = 9999`; left-join primary contact, `user_details` (credit limit, phone), `Address` (street, city), then `cities` (region); drop `AddressID`, `hash_key`, `source_id`, `IsPrimary`; rename to snake_case |
| `dim_product` | Start from `products`; filter out SKUs `ELE-901`, `HOM-902`, `ZZZ-000`; join `subcategories` to get `category`; add an index as `product_key`; drop description and technical columns; rename |
| `dim_geo` | `cities` with duplicate cities removed; index becomes `geo_key` |
| `dim_campaign` | `CAMPAIGN_LOG` without the daily columns; duplicates removed; index becomes `campaign_key` |
| `dim_orders_flags` | `orders` reduced to channel, status and priority; duplicates removed; index becomes `fags_key`; channel name joined from `channels`. This is a **junk dimension**: it holds low-cardinality flags so the fact table stores one small key instead of three text columns |
| `dim_date` | DAX calculated table `CALENDARAUTO()` with `year`, `month`, `day` and `day_name` columns |

## Step 4. Build the fact tables

| Table | Grain | How it is built |
|---|---|---|
| `fact_sales` | Order line | `order_line_items` joined to `orders` for header fields; keys looked up from `dim_customer` (by name), `dim_product` (by name), `dim_orders_flags` (channel, status, priority) and `dim_geo` twice (ship-to city and bill-to city); descriptive text columns and `order_total` removed |
| `fact_order_fullfillment` | Order | `orders` joined to `shipments`, `INVOICES` and `payments` to bring ship, delivery, invoice and pay dates; `customer_id` looked up from `dim_customer`; calculated column `order_to_pay` added |
| `fact_inventory` | Product and month | Unpivoted `inventory` with `product_key` from `dim_product` |
| `fact_campaign_spend` | Campaign and day | `CAMPAIGN_LOG` with `campaign_key` from `dim_campaign`; campaign descriptors removed |
| `fact_promotion_coverage` | Campaign and product | `campaign_skus` with the comma-separated SKU list split into rows and trimmed; `campaign_key` and `product_key` looked up; text removed. This is a **bridge** (many-to-many) table |
| `fact_sales_targets` | Month | `sales_targets` with columns renamed to `date` and `total_revenue` |

## Step 5. Create relationships

Eleven many-to-one, single-direction relationships (10 active, 1 inactive). Full list in [`data_model.md`](data_model.md). The second geography relationship (`bill_to_geo_key`) is inactive because Power BI allows only one active path between two tables; a measure would activate it with `USERELATIONSHIP`.

## Step 6. Add measures

A separate table, `(mesures)`, holds all measures so they are easy to find. See [`../src/dax/measures.dax`](../src/dax/measures.dax).

## Step 7. Add row-level security

- Load `security` (user email and region) from the workbook.
- Relate `dim_customer[region]` to `security[region]`.
- Create an RLS role with a filter on `dim_customer` using `LOOKUPVALUE` and `USERPRINCIPALNAME()`. See [`rls_setup.md`](rls_setup.md).

## Step 8. Start the report

One page (1920 x 1080) with a card visual showing the sum of `fact_sales[line_total]`.

## Step 9. Review

Review of the finished model produced the list of known issues and the roadmap in [`project_status.md`](project_status.md).
