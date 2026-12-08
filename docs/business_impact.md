# Business impact of the data model

> **Please read first.** This is a learning project built on a course dataset. Nothing here is a measured result from a real business. This page explains what a good data model changes for a business, and shows evidence from this model.

## The business problem

A company keeps its data in many spreadsheets: customers in five sheets, orders split by year, shipments, invoices and payments in separate files, inventory with a column for every month. An analyst who builds reports directly on these files will see:

- different answers to the same question, depending on which file was used;
- reports that break when a sheet changes shape;
- junk and test records mixed into the numbers;
- no safe way to let each regional manager see only their own data.

## What the model changes

| Before (source workbook) | After (this model) | Business benefit |
|---|---|---|
| 22 separate sheets | 14 model tables: 6 dimensions, 6 facts, 1 security table, 1 measures table | One place to look; a shared structure |
| Customer data in 5 sheets | One `dim_customer` | One customer definition across all reports |
| Orders in two yearly sheets | One appended `orders` query | Year-on-year analysis without manual merging |
| Months as columns in inventory | Tall `fact_inventory` | Inventory can be sliced by month and product |
| SKU list as comma-separated text | `fact_promotion_coverage` bridge table | Promotions can be counted and linked to products |
| Placeholder customer and SKUs | Filtered once in Power Query | Cleaner totals |
| KPIs rebuilt in each report | DAX measures in one table | Same number everywhere |
| One file for everyone | Region-based RLS | Secure self-service for regional managers |

## Evidence from this model

| Fact | Value |
|---|---|
| Source sheets | 22 |
| Model tables | 14 |
| Relationships | 11 (10 active) |
| Order lines / distinct orders | 200 / 80 |
| Sum of `line_total` | 526,643.91 |
| Customers with sales / in dimension | 47 / 60 |
| RLS user-to-region mappings | 5 |
| Placeholder records excluded | 1 customer ID and 3 SKUs |

## Questions the model can answer today

- Total sales, orders and average days from order to payment (`average_order_to_pay` needs the duplication fix first)
- Sales by customer, segment, region, category, subcategory, brand and order channel
- Sales by ship-to city
- Inventory units by product
- Campaign impressions, clicks and spend by campaign and channel
- Which products each campaign promoted

## Questions that need the roadmap items first

- Sales by month, quarter or year, and year-over-year change (needs `dim_date` connected)
- Sales against target (needs `fact_sales_targets` connected)
- Sales by bill-to geography (needs a `USERELATIONSHIP` measure)
- Reliable number of active customers (needs the corrected measure)

## How to describe this project honestly

- Say it is a **data-modeling case study on a course dataset**.
- Lead with the design decisions: star schema, junk dimension, bridge table, role-playing dimension, RLS.
- Mention the review findings and what you plan to fix. It shows you can audit a model, which is a core analyst skill.
- Do not claim cost savings, time savings or revenue gains: none were measured.
