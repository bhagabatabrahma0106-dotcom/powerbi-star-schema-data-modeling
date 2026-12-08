# Data dictionary

Columns of every model table (the hidden auto date tables `LocalDateTable_*` and `DateTableTemplate_*` are omitted). Types are as stored in the model. Primary and foreign keys are stated in the Description column.

| Table | Type | Description |
|---|---|---|
| `dim_customer` | Dimension | One row per customer (placeholder ID 9999 excluded). |
| `dim_product` | Dimension | One row per product (3 placeholder SKUs excluded). |
| `dim_geo` | Dimension | One row per city. |
| `dim_campaign` | Dimension | One row per marketing campaign. |
| `dim_orders_flags` | Dimension | Junk dimension: one row per channel, status and priority combination. |
| `dim_date` | Dimension | One row per calendar day, created with CALENDARAUTO(). Not yet related to any fact. |
| `fact_sales` | Fact | One row per order line. |
| `fact_order_fullfillment` | Fact | Intended grain: one row per order. Currently 235 rows for 80 orders (see project status). |
| `fact_inventory` | Fact | One row per product per month (2025). |
| `fact_campaign_spend` | Fact | One row per campaign per day. |
| `fact_promotion_coverage` | Fact | Bridge table: one row per campaign and promoted product. |
| `fact_sales_targets` | Fact | One row per target period. Not yet related to any dimension. |
| `security` | Support | RLS mapping: one row per user. |
| `(mesures)` | Support | Holds measures only. Contains a placeholder column. |

## `dim_customer`

One row per customer (placeholder ID 9999 excluded).

| Column | Data type | Description |
|---|---|---|
| `customer_id` | Whole number | Primary key. Customer ID from the master sheet. |
| `customer_name` | Text | Customer name. Used in Power Query to look up the key for facts. |
| `segment` | Text | Customer segment. |
| `account_manager` | Text | Account manager responsible for the customer. |
| `payment_terms` | Text | Agreed payment terms. |
| `contact_name` | Text | Primary contact name. |
| `contact_email` | Text | Primary contact email. |
| `credit_limit` | Whole number | Credit limit from user details. |
| `phone` | Text | Contact phone number. |
| `street` | Text | Street address. |
| `city` | Text | City. |
| `region` | Text | Sales region. Related to security[region] and filtered by RLS. |

## `dim_product`

One row per product (3 placeholder SKUs excluded).

| Column | Data type | Description |
|---|---|---|
| `product_key` | Whole number | Primary key (surrogate index created in Power Query). |
| `product_code` | Text | Business SKU code. |
| `product_name` | Text | Product name. |
| `brand` | Text | Brand. |
| `category` | Text | Product category (from the subcategory lookup). |
| `subcategory` | Text | Product subcategory. |
| `unit_price` | Decimal | List unit price. |
| `primary_supplier` | Text | Main supplier. |

## `dim_geo`

One row per city.

| Column | Data type | Description |
|---|---|---|
| `geo_key` | Whole number | Primary key (surrogate index). |
| `city` | Text | City name. |
| `region` | Text | Region the city belongs to. |

## `dim_campaign`

One row per marketing campaign.

| Column | Data type | Description |
|---|---|---|
| `campaign_key` | Whole number | Primary key (surrogate index). |
| `campaign_name` | Text | Campaign name. |
| `channel` | Text | Marketing channel. |
| `start_date` | Date/time | Campaign start date. |
| `end_date` | Date/time | Campaign end date. |
| `budget` | Whole number | Planned campaign budget. |

## `dim_orders_flags`

Junk dimension: one row per channel, status and priority combination.

| Column | Data type | Description |
|---|---|---|
| `fags_key` | Whole number | Primary key (surrogate index). Name contains a typo; should be flags_key. |
| `channel_name` | Text | Order channel name. |
| `status` | Text | Order status. |
| `priority` | Text | Order priority. |
| `channel_code` | Whole number | Numeric channel code from the source. |

## `dim_date`

One row per calendar day, created with CALENDARAUTO(). Not yet related to any fact.

| Column | Data type | Description |
|---|---|---|
| `Date` | Date/time | Calendar date. |
| `year` | Whole number | Calendar year (calculated column). |
| `month` | Whole number | Month number (calculated column). |
| `day` | Whole number | Day of month (calculated column). |
| `day_name` | Text | Weekday name (calculated column). |

## `fact_sales`

One row per order line.

| Column | Data type | Description |
|---|---|---|
| `line_id` | Text | Order line ID. |
| `order_id` | Text | Order ID (degenerate dimension). |
| `quantity` | Whole number | Units sold. |
| `unitprice` | Decimal | Price per unit on the line. |
| `unitcost` | Decimal | Cost per unit on the line. |
| `discount_pct` | Decimal | Discount applied to the line. |
| `line_total` | Decimal | Line sales value. Used by total_sales. |
| `order_date` | Date/time | Order date and time (includes a time of day). |
| `customer_id` | Whole number | Foreign key to dim_customer. |
| `product_key` | Whole number | Foreign key to dim_product (3 rows are blank). |
| `fags_key` | Whole number | Foreign key to dim_orders_flags. |
| `ship_to_city_key` | Whole number | Foreign key to dim_geo (active relationship). |
| `bill_to_geo_key` | Whole number | Foreign key to dim_geo (inactive relationship). |

## `fact_order_fullfillment`

Intended grain: one row per order. Currently 235 rows for 80 orders (see project status).

| Column | Data type | Description |
|---|---|---|
| `order_id` | Text | Order ID. |
| `customer_name` | Text | Customer name (kept from the source). |
| `order_details` | Date/time | Order date from the orders sheet (name is misleading; it holds a date). |
| `order_total` | Decimal | Order total. Repeats on duplicated rows, so do not sum until the duplication is fixed. |
| `ship_date` | Date/time | Shipment date. |
| `delivery_date` | Date/time | Delivery date. |
| `invoive_date` | Date/time | Invoice date (typo: invoice). |
| `pay_date` | Date/time | Payment date. |
| `customer_id` | Whole number | Foreign key to dim_customer. |
| `order_date` | Date/time | Order date brought in from fact_sales (causes row repetition). |
| `order_to_pay` | Whole number | Calculated column: days from order_date to pay_date. |

## `fact_inventory`

One row per product per month (2025).

| Column | Data type | Description |
|---|---|---|
| `product_key` | Whole number | Foreign key to dim_product. |
| `month_date` | Date/time | Month (first day). |
| `units` | Whole number | Units in stock for that product and month. |

## `fact_campaign_spend`

One row per campaign per day.

| Column | Data type | Description |
|---|---|---|
| `campaign_key` | Whole number | Foreign key to dim_campaign. |
| `date` | Date/time | Activity date. |
| `Impressions` | Whole number | Ad impressions. |
| `clicks` | Whole number | Ad clicks. |
| `spend` | Decimal | Amount spent. |

## `fact_promotion_coverage`

Bridge table: one row per campaign and promoted product.

| Column | Data type | Description |
|---|---|---|
| `campaign_key` | Whole number | Foreign key to dim_campaign. |
| `product_key` | Whole number | Foreign key to dim_product. |

## `fact_sales_targets`

One row per target period. Not yet related to any dimension.

| Column | Data type | Description |
|---|---|---|
| `date` | Date/time | Target period (month). |
| `total_revenue` | Whole number | Target revenue. |

## `security`

RLS mapping: one row per user.

| Column | Data type | Description |
|---|---|---|
| `user_mail` | Text | User sign-in email. |
| `region` | Text | Region the user may see. |

## `(mesures)`

Holds measures only. Contains a placeholder column.

| Column | Data type | Description |
|---|---|---|
| `mesures` | Whole number | Placeholder column (hide it). |
