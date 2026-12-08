# Power BI Star Schema Data Modeling

**From a messy 22-sheet Excel workbook to a clean star-schema model with Power Query, DAX and row-level security.**

A hands-on Power BI data-modeling project. I took the "nightmare" dataset from a data-modeling course video and built the full model from scratch: staging queries, cleaned dimensions and facts, relationships, a measures table and region-based row-level security (RLS).

| | |
|---|---|
| **Tools** | Power BI Desktop, Power Query (M), DAX |
| **Source** | One Excel workbook, 22 sheets (`dataset.xlsx`) |
| **Model** | 6 dimensions, 6 facts, 1 security table, 1 measures table |
| **Status** | Data model built; report layer and a few fixes still to do (see [Current status](#current-status)) |

---

## Table of contents

1. [Why this project](#why-this-project)
2. [The "nightmare" data](#the-nightmare-data)
3. [The data model](#the-data-model)
4. [How it is demonstrated](#how-it-is-demonstrated)
5. [Steps followed](#steps-followed)
6. [Measures and row-level security](#measures-and-row-level-security)
7. [Business impact of the data model](#business-impact-of-the-data-model)
8. [Current status](#current-status)
9. [Getting started](#getting-started)
10. [Repository structure](#repository-structure)
11. [Skills demonstrated](#skills-demonstrated)
12. [Acknowledgements](#acknowledgements)
13. [License and contact](#license-and-contact)

---

## Why this project

Most Power BI problems are really data-model problems. Slow reports, wrong totals and "which number is right?" arguments usually come from importing flat, inconsistent files and building visuals on top of them.

This project practises the fix: **shape the data first, then report on it.** The goal was a model where:

- every business entity (customer, product, geography, campaign, order flags, date) lives in **one** dimension table;
- every business event (sale, shipment and payment, inventory snapshot, ad spend, promotion, target) lives in a **fact** table at a clear grain;
- relationships are simple, one-to-many and single-direction;
- KPIs are defined **once**, as DAX measures;
- each user only sees the region they are allowed to see.

## The "nightmare" data

The source workbook mimics what a real company hands an analyst: many sheets, inconsistent shapes, and junk records. The problems handled in Power Query:

| Problem in the source | How the model deals with it |
|---|---|
| Orders split across two yearly sheets (`ORDERS_2025`, `ORDERS_2026`) with extra legacy columns | Appended into one `orders` query; `LegacyRef`, `SourceFile`, `GiftMessage`, `OrderNotes` removed |
| Customer attributes spread over 5 sheets (master, contacts, user details, address, cities) | Merged into one `dim_customer`; only the **primary** contact kept |
| Placeholder customer (`CustomerID = 9999`, treated as a test record) | Filtered out of `dim_customer` |
| Placeholder SKUs (`ELE-901`, `HOM-902`, `ZZZ-000`, treated as test records) | Filtered out of `dim_product` |
| Category and subcategory packed in one column (`Category\|Subcategory`) | Split on `\|` and subcategory text capitalised |
| Inventory stored with **one column per month** | Unpivoted into a tall `fact_inventory` (product, month, units) |
| Promoted SKUs stored as a **comma-separated list** per campaign | Split into rows, trimmed, mapped to keys: `fact_promotion_coverage` |
| Campaign attributes repeated on every daily log row | Split into `dim_campaign` (one row per campaign) and `fact_campaign_spend` (daily) |
| Order status, priority and channel repeated on every order | Moved into a small junk dimension, `dim_orders_flags` |
| Shipments, invoices and payments in three separate sheets | Joined into `fact_order_fullfillment` with an `order_to_pay` day count |
| Business keys are text names | Surrogate integer keys created for products, geography, campaigns and order flags |

All 12 model queries and 22 staging queries are exported as text in [`src/power_query`](src/power_query).

## The data model

![Data model](assets/data_model.png)

*Solid line = active relationship, dashed line = inactive relationship. `dim_date` and `fact_sales_targets` are not yet connected (see [Current status](#current-status)).*

### Tables

| Type | Table | Grain (one row = ...) | Rows |
|---|---|---|---:|
| Fact | `fact_sales` | one order line | 200 |
| Fact | `fact_order_fullfillment` | one order (see [known issue 2](#known-issues-found-during-review)) | 235 |
| Fact | `fact_inventory` | one product per month (2025) | 288 |
| Fact | `fact_campaign_spend` | one campaign per day | 140 |
| Fact | `fact_promotion_coverage` | one campaign-product pair | 30 |
| Fact | `fact_sales_targets` | one month | 20 |
| Dimension | `dim_customer` | one customer | 60 |
| Dimension | `dim_product` | one product | 60 |
| Dimension | `dim_geo` | one city | 20 |
| Dimension | `dim_campaign` | one campaign | 6 |
| Dimension | `dim_orders_flags` | one channel, status and priority combination | 14 |
| Dimension | `dim_date` | one calendar day (2025-01-01 to 2026-12-31) | 730 |
| Security | `security` | one user and region mapping | 5 |
| Measures | `(mesures)` | holds measures only | 1 |

### Relationships (all many-to-one, single direction)

| From (many) | To (one) | Active |
|---|---|:---:|
| `fact_sales[customer_id]` | `dim_customer[customer_id]` | Yes |
| `fact_sales[product_key]` | `dim_product[product_key]` | Yes |
| `fact_sales[fags_key]` | `dim_orders_flags[fags_key]` | Yes |
| `fact_sales[ship_to_city_key]` | `dim_geo[geo_key]` | Yes |
| `fact_sales[bill_to_geo_key]` | `dim_geo[geo_key]` | No (role-playing) |
| `fact_inventory[product_key]` | `dim_product[product_key]` | Yes |
| `fact_campaign_spend[campaign_key]` | `dim_campaign[campaign_key]` | Yes |
| `fact_promotion_coverage[campaign_key]` | `dim_campaign[campaign_key]` | Yes |
| `fact_promotion_coverage[product_key]` | `dim_product[product_key]` | Yes |
| `fact_order_fullfillment[customer_id]` | `dim_customer[customer_id]` | Yes |
| `dim_customer[region]` | `security[region]` | Yes |

More detail: [`docs/data_model.md`](docs/data_model.md) and the full column list in [`docs/data_dictionary.md`](docs/data_dictionary.md).

## How it is demonstrated

The project is demonstrated **inside Power BI Desktop**, in the places where data modeling actually shows up. A 5-minute walkthrough:

1. **Model view.** Open [`powerbi/powerbi-star-schema-data-model.pbix`](powerbi/powerbi-star-schema-data-model.pbix) and go to Model view. Show the star layout: facts in the middle, dimensions around them, one inactive relationship, and the `security` table.
2. **Power Query.** Open *Transform data*. Click through `dim_customer`, `fact_inventory` (unpivot) and `fact_promotion_coverage` (split to rows) and read the *Applied steps* from top to bottom. This is where the "nightmare" is cleaned.
3. **Measures.** Open the `(mesures)` table and show the DAX in [`src/dax/measures.dax`](src/dax/measures.dax).
4. **Report view.** The report page (1920 x 1080) currently holds a card showing total line sales.
5. **Row-level security.** *Modeling > View as*, pick the RLS role and enter one of the emails from the `security` table, for example `nora.adel@arka.com`. The report should now show only North America customers.

Screenshots to add to `assets/` once captured (suggested names are in [`assets/README.md`](assets/README.md)): model view, applied steps, RLS test.

## Steps followed

The build follows the usual data-modeling order. Full detail, with the exact transformations, is in [`docs/build_steps.md`](docs/build_steps.md).

1. **Connect and stage.** Load all 22 sheets of `dataset.xlsx` as staging queries (not loaded into the model); promote headers and set data types.
2. **Clean.** Remove junk records, keep primary contacts, append yearly order sheets, split packed columns, unpivot month columns.
3. **Build dimensions.** `dim_customer`, `dim_product`, `dim_geo`, `dim_campaign`, `dim_orders_flags` and `dim_date`, with surrogate keys where the source only had names.
4. **Build facts.** `fact_sales`, `fact_order_fullfillment`, `fact_inventory`, `fact_campaign_spend`, `fact_promotion_coverage`, `fact_sales_targets`, with foreign keys swapped in for descriptive text.
5. **Relate.** Create many-to-one, single-direction relationships; keep the second geography relationship inactive.
6. **Measure.** Create a dedicated measures table and the base DAX measures.
7. **Secure.** Add a `security` table and a region-based RLS filter on `dim_customer`.
8. **Report.** Start the report page.

## Measures and row-level security

Current measures (full text in [`src/dax/measures.dax`](src/dax/measures.dax)):

| Measure | DAX |
|---|---|
| `total_sales` | `SUM(fact_sales[line_total])` |
| `total_orders` | `DISTINCTCOUNT(fact_sales[order_id])` |
| `total_active_customer` | `DISTINCTCOUNT(fact_sales[order_id])` (see [known issue 3](#known-issues-found-during-review)) |
| `base_total_customer` | `COUNT(fact_sales[order_id])` |
| `average_order_to_pay` | `AVERAGE(fact_order_fullfillment[order_to_pay])` |

**Row-level security.** One role filters `dim_customer`:

```dax
[region] = LOOKUPVALUE(security[region], security[user_mail], USERPRINCIPALNAME())
```

A user's sign-in email is looked up in `security`, which returns their region; `dim_customer` is filtered to that region, and the filter flows to the facts through the relationships. Setup and test steps: [`docs/rls_setup.md`](docs/rls_setup.md).

## Business impact of the data model

> This is a learning project on a course dataset. The points below describe what the modeling enables, based on the model as built. They are not measured results from a real company.

- **One version of the truth.** Customers, products and geographies are defined once, so every report that uses the model agrees on them.
- **Consistent KPIs.** Revenue, orders and days-to-pay are DAX measures, so they are defined in one place instead of being re-built in every visual.
- **Cross-process analysis.** Shared dimensions let one slicer work across several facts: `dim_product` links sales, inventory and promotions; `dim_campaign` links ad spend and promotions; `dim_customer` links sales and order fulfilment.
- **Cleaner data.** Placeholder records are excluded in Power Query, once, instead of being worked around in reports.
- **Governed access.** RLS means regional managers only see their own region, from one shared report rather than five copies.
- **Maintainable and extensible.** Staging queries are separate from model tables, names are consistent, and a new fact table can plug into existing dimensions.
- **Ready for deeper analysis.** The structure supports questions such as sales by category and region, promotion coverage by product, and spend versus targets. Time-based analysis comes after `dim_date` is connected (see roadmap).

In numbers, for this sample: 22 source sheets become 14 model tables; 200 order lines across 80 orders total 526,643.91 in `line_total`; 5 users map to 5 regions. More in [`docs/business_impact.md`](docs/business_impact.md).

## Current status

**Legend:** Done / In progress / Planned

| Area | Status | Notes |
|---|:---:|---|
| Staging queries (22 sheets) | Done | Types set, headers promoted |
| Dimensions (6) | Done | `dim_date` has no relationships yet |
| Facts (6) | Done | `fact_order_fullfillment` needs a row-duplication fix |
| Relationships (11) | Done | 10 active, 1 inactive |
| Measures | In progress | 5 base measures; two need correcting |
| Row-level security | In progress | Role exists and is named "Untitled"; needs renaming and a documented test |
| Report page | In progress | 1 page, 1 card; no charts yet |
| Date table and time intelligence | Planned | `dim_date` exists but is unconnected |
| Documentation | Done | This repository |

### Known issues found during review

These were found while reviewing the model for this repository. They are listed openly because finding and fixing them is part of the work. Suggested DAX is in [`src/dax/suggested_fixes.dax`](src/dax/suggested_fixes.dax) (not yet applied or tested in the `.pbix`).

1. **`dim_date` is not related to any fact table.** No date-based slicing or time intelligence works yet. Auto date/time is still on, so Power BI also created hidden `LocalDateTable_*` tables. `fact_sales[order_date]` also carries a time of day, so a date-only column is needed before relating it.
2. **`fact_order_fullfillment` has 235 rows for only 80 distinct orders.** The merge with `fact_sales` (one row per order line) repeats each order, and other joins may add more. Averages such as `average_order_to_pay` are then weighted by line count, and `order_total` would be over-counted if summed.
3. **Customer measures are mislabelled.** `total_active_customer` counts distinct *orders*, not customers, and `base_total_customer` counts order *rows*.
4. **`fact_sales_targets` has no relationships**, so targets cannot be compared with sales yet.
5. **3 rows in `fact_sales` have no `product_key`.** This is probably because their SKUs were filtered out of `dim_product`; confirm and decide how to report them.
6. **The inactive `bill_to_geo_key` relationship has no measure using it** (needs `USERELATIONSHIP`).
7. **The RLS role is called "Untitled"** and has not been tested in the Power BI Service (users must be assigned to the role there).
8. **Naming typos:** `fags_key` (flags), `fullfillment` (fulfilment), `invoive_date` (invoice), `(mesures)` (measures), `order_details` (it holds an order date).
9. **The data source path is hard-coded** to a local `D:\` folder; use a parameter.
10. **The card visual uses an implicit "Sum of LineTotal"** rather than the `total_sales` measure.
11. **Staged but unused:** `regions`, `exchange_rates`, `invoice_lines`. If amounts are in more than one currency, conversion is still to be added.

### Roadmap

- [ ] Fix `fact_order_fullfillment` row duplication and re-check `order_to_pay`
- [ ] Connect `dim_date` to the fact tables, mark it as the date table, switch off auto date/time
- [ ] Correct customer measures; add `USERELATIONSHIP` measure for bill-to geography
- [ ] Add sales vs target (relate `fact_sales_targets` to `dim_date`)
- [ ] Rename the RLS role, test with "View as", and assign users in the Service
- [ ] Fix naming typos; replace the file path with a parameter
- [ ] Build 2 to 3 report pages (sales, fulfilment, marketing) and add screenshots
- [ ] Add a short video or GIF walkthrough

## Getting started

**Requirements:** Power BI Desktop (the file was created with the November 2026 release; use a current version).

1. Clone or download this repository.
2. Open `powerbi/powerbi-star-schema-data-model.pbix` in Power BI Desktop. The data is already imported, so it opens without the source file.
3. To **refresh** the data, you need the course's `dataset.xlsx`. Point each staging query at your copy (*Transform data > Data source settings > Change source*). The file is not included in this repository.
4. To read the code without opening Power BI, see [`src/`](src/).

> **Data note.** The `.pbix` contains an imported snapshot of the course sample data (names, emails and phone numbers are sample values). Check the original course's terms before redistributing the dataset.

## Repository structure

```text
powerbi-star-schema-data-modeling/
├── README.md                  <- you are here
├── LICENSE                    <- MIT
├── CHANGELOG.md
├── .gitignore
├── .gitattributes
├── powerbi/
│   └── powerbi-star-schema-data-model.pbix
├── src/
│   ├── power_query/
│   │   ├── model/             <- 12 queries behind model tables
│   │   └── staging/           <- 22 staging queries (one per sheet)
│   └── dax/
│       ├── measures.dax
│       ├── calculated_columns_and_tables.dax
│       └── suggested_fixes.dax
├── docs/
│   ├── build_steps.md
│   ├── data_model.md
│   ├── data_dictionary.md
│   ├── rls_setup.md
│   ├── business_impact.md
│   ├── project_status.md
│   ├── github_setup.md
│   └── diagrams/data_model.mmd
└── assets/
    ├── data_model.png
    └── README.md              <- screenshots to add
```

## Skills demonstrated

- **Data modeling:** star schema, fact and dimension design, grain, surrogate keys, junk and role-playing dimensions, bridge table, many-to-one relationships
- **Power Query (M):** merges, appends, unpivot, split to rows, conditional filters, type handling, staging queries
- **DAX:** measures, calculated columns and tables, `LOOKUPVALUE`, `USERPRINCIPALNAME`
- **Security:** row-level security driven by a mapping table
- **Data quality:** profiling, removing junk and duplicates, reviewing a model for defects
- **Documentation:** data dictionary, build log, status and roadmap

## Acknowledgements

Built while following the data-modeling course video **"[VIDEO TITLE]"** by **[CREATOR NAME]** ([link](https://example.com)). The dataset comes from the course materials. *(Replace the placeholders above with the real title, creator and link.)*

## License and contact

Code and documentation in this repository are released under the [MIT License](LICENSE). The sample dataset belongs to its original author and is not covered by this license.

**Bhagabata Brahma** — Data Analyst | Power BI Developer | SQL Developer | Data Governance Analyst
[LinkedIn](https://linkedin.com/in/bhagabata-brahma) · [GitHub](https://github.com/bhagabatabrahma0106-dotcom) · [Portfolio](https://bhagabata-brahma-data-analyst.vercel.app/)
