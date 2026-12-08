# Changelog

All notable changes to this project are recorded here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Planned
- Fix duplicated rows in `fact_order_fullfillment`
- Connect `dim_date` and `fact_sales_targets`
- Correct customer measures
- Rename and test the RLS role
- Build report pages and add screenshots

## [0.1.0] - 2026-12-08

### Added
- Power BI model (`powerbi/powerbi-star-schema-data-model.pbix`) with 6 dimensions, 6 facts, a `security` table and a measures table
- 22 staging queries and 12 model queries (exported to `src/power_query`)
- 5 DAX measures, calculated columns and the `dim_date` calculated table (exported to `src/dax`)
- Region-based row-level security role
- One-page report with a total sales card
- Documentation: README, build steps, data model, data dictionary, RLS setup, business impact, project status, GitHub setup
- Entity-relationship diagram

### Known issues
- See `docs/project_status.md` (12 issues listed)
