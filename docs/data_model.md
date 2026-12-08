# Data model

## Design approach

The model is a **star schema** (more precisely a constellation, because several fact tables share dimensions). Facts hold numbers and keys; dimensions hold descriptions.

- **Conformed dimensions:** `dim_product` is shared by `fact_sales`, `fact_inventory` and `fact_promotion_coverage`; `dim_campaign` by `fact_campaign_spend` and `fact_promotion_coverage`; `dim_customer` by `fact_sales` and `fact_order_fullfillment`.
- **Surrogate keys:** `product_key`, `geo_key`, `campaign_key` and `fags_key` are integer indexes created in Power Query.
- **Junk dimension:** `dim_orders_flags` (channel, status, priority).
- **Role-playing dimension:** `dim_geo` is used for both ship-to and bill-to city; one relationship is active, one inactive.
- **Bridge table:** `fact_promotion_coverage` resolves the many-to-many link between campaigns and products.
- **Security table:** `security` maps user emails to regions for row-level security.

## Diagram

```mermaid
erDiagram
    dim_customer ||--o{ fact_sales : "customer_id"
    dim_product ||--o{ fact_sales : "product_key"
    dim_orders_flags ||--o{ fact_sales : "fags_key"
    dim_geo ||--o{ fact_sales : "ship_to_city_key"
    dim_geo ||..o{ fact_sales : "bill_to_geo_key (inactive)"
    dim_product ||--o{ fact_inventory : "product_key"
    dim_campaign ||--o{ fact_campaign_spend : "campaign_key"
    dim_campaign ||--o{ fact_promotion_coverage : "campaign_key"
    dim_product ||--o{ fact_promotion_coverage : "product_key"
    dim_customer ||--o{ fact_order_fullfillment : "customer_id"
    security ||--o{ dim_customer : "region (RLS)"
```

Image version with columns: [`../assets/data_model.png`](../assets/data_model.png). Source: [`diagrams/data_model.mmd`](diagrams/data_model.mmd).

## Relationships

| # | From (many side) | To (one side) | Cardinality | Filter direction | Active |
|--:|---|---|:---:|:---:|:---:|
| 1 | `fact_sales[customer_id]` | `dim_customer[customer_id]` | M:1 | Single | Yes |
| 2 | `fact_sales[product_key]` | `dim_product[product_key]` | M:1 | Single | Yes |
| 3 | `fact_sales[fags_key]` | `dim_orders_flags[fags_key]` | M:1 | Single | Yes |
| 4 | `fact_sales[ship_to_city_key]` | `dim_geo[geo_key]` | M:1 | Single | Yes |
| 5 | `fact_sales[bill_to_geo_key]` | `dim_geo[geo_key]` | M:1 | Single | No |
| 6 | `fact_inventory[product_key]` | `dim_product[product_key]` | M:1 | Single | Yes |
| 7 | `fact_campaign_spend[campaign_key]` | `dim_campaign[campaign_key]` | M:1 | Single | Yes |
| 8 | `fact_promotion_coverage[product_key]` | `dim_product[product_key]` | M:1 | Single | Yes |
| 9 | `fact_promotion_coverage[campaign_key]` | `dim_campaign[campaign_key]` | M:1 | Single | Yes |
| 10 | `fact_order_fullfillment[customer_id]` | `dim_customer[customer_id]` | M:1 | Single | Yes |
| 11 | `dim_customer[region]` | `security[region]` | M:1 | Single | Yes |

## Tables with no relationships yet

| Table | Why it matters |
|---|---|
| `dim_date` | Needed for date slicing and time intelligence on every fact table |
| `fact_sales_targets` | Needed to compare sales with targets |

## Data checks run on the model

| Check | Result |
|---|---|
| Dimension keys unique (`customer_id`, `product_key`, `geo_key`, `fags_key`) | All unique |
| `fact_sales` keys with no match in the dimension (customer, product, ship-to city) | 0 orphans |
| `fact_sales` rows with a missing `product_key` | 3 |
| Customers with at least one sale | 47 of 60 |
| `fact_order_fullfillment` rows vs distinct orders | 235 rows, 80 orders (duplication, see [`project_status.md`](project_status.md)) |
| `fact_sales` date range | 2025-02-07 to 2026-10-31 |
| `dim_date` range | 2025-01-01 to 2026-12-31 |
