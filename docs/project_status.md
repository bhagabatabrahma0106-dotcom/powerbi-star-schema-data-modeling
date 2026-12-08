# Project status

**Last reviewed:** 8 December 2026 (model last saved 7 December 2026)

**Summary:** the data model (staging, dimensions, facts, relationships, measures table, RLS role) is built. The report layer is just started, and a review found several fixes to make before the model is complete.

## Component status

| Component | Status | Detail |
|---|:---:|---|
| Staging queries | Done | 22 queries, one per sheet |
| Dimensions | Done | 6 tables; `dim_date` not yet related |
| Facts | Done, one needs a fix | `fact_order_fullfillment` repeats orders |
| Relationships | Done | 11 (10 active, 1 inactive) |
| Measures | In progress | 5 measures; `total_active_customer` and `base_total_customer` need correcting |
| RLS | In progress | Role exists ("Untitled"); no test result recorded |
| Report | In progress | 1 page, 1 card |
| Documentation | Done | This repository |

## Known issues (found in review)

| # | Issue | Evidence | Severity | Suggested fix |
|--:|---|---|:---:|---|
| 1 | `dim_date` has no relationships | Model has 11 relationships, none on `dim_date`; auto date/time is on (hidden `LocalDateTable_*` tables exist) | High | Add a date-only key to facts, relate, mark date table, turn off auto date/time |
| 2 | `fact_order_fullfillment` repeats orders | 235 rows, 80 distinct order IDs; query merges `fact_sales` (one row per line) | High | Remove the `fact_sales` merge; check shipments, invoices and payments for multiple rows per order |
| 3 | Customer measures count the wrong thing | `total_active_customer` = `DISTINCTCOUNT(order_id)`; `base_total_customer` = `COUNT(order_id)` | High | See `suggested_fixes.dax` |
| 4 | `fact_sales_targets` unrelated | No relationship on this table | Medium | Relate to `dim_date` (month) |
| 5 | 3 `fact_sales` rows without `product_key` | Null count in `fact_sales[product_key]` is 3 | Medium | Confirm the cause (likely the 3 excluded SKUs); decide how to show them |
| 6 | Inactive relationship unused | `bill_to_geo_key` inactive; no measure uses it | Low | `USERELATIONSHIP` measure |
| 7 | RLS role unnamed and untested | Role name is "Untitled" | Medium | Rename; test with "View as"; assign users in the Service |
| 8 | Typos in names | `fags_key`, `fullfillment`, `invoive_date`, `(mesures)`, `order_details` | Low | Rename in Power Query and update references |
| 9 | Hard-coded file path | Local `D:\` path in 22 staging queries | Low | Replace with a Power Query parameter |
| 10 | Implicit measure on card | Card uses "Sum of LineTotal" | Low | Use `[total_sales]` |
| 11 | Unused staging queries | `regions`, `exchange_rates`, `invoice_lines` | Low | Use or remove; check whether currency conversion is needed |
| 12 | `fact_sales[order_date]` has a time of day | Values such as 13:50:30 | Medium | Add a date-only column before relating to `dim_date` |

## Roadmap

**Next (model correctness)**
- [ ] Fix issue 2 (row duplication) and re-check `order_to_pay`
- [ ] Fix issue 3 (customer measures)
- [ ] Fix issue 1 and 12 (date table and relationships)
- [ ] Relate `fact_sales_targets` to `dim_date`

**Then (polish and security)**
- [ ] Rename and test the RLS role
- [ ] Fix naming typos
- [ ] Parameterise the source path
- [ ] Hide key and technical columns; add descriptions and display folders to measures

**Then (report and portfolio)**
- [ ] Build report pages: Sales, Fulfilment, Marketing
- [ ] Add screenshots to `assets/` and update the README
- [ ] Record a short walkthrough
- [ ] Tag release `v0.2.0` after the fixes
