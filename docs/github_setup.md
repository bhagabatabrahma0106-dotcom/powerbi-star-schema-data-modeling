# Publishing this repository on GitHub

## Project name

**Recommended repository name:** `powerbi-star-schema-data-modeling`

Why: it contains the words recruiters and search engines look for (Power BI, star schema, data modeling), it is lowercase with hyphens as GitHub expects, and it describes the project without depending on the course name.

Other options:

| Name | Good for |
|---|---|
| `powerbi-nightmare-to-star-schema` | A memorable story: messy data to clean model |
| `powerbi-data-model-rls-case-study` | Highlights the security part |
| `sales-fulfilment-marketing-data-model` | Describes the business areas covered |

## Repository settings

**About / description** (350 characters maximum):

> Power BI data-modeling project: a 22-sheet Excel workbook reshaped with Power Query into a star schema (6 dimensions, 6 facts) with DAX measures and region-based row-level security.

**Website:** `https://bhagabata-brahma-data-analyst.vercel.app/`

**Topics** (add these under the gear icon next to About):

`power-bi` `powerbi` `data-modeling` `star-schema` `dax` `power-query` `row-level-security` `data-analytics` `business-intelligence` `data-modelling` `portfolio-project`

**Visibility:** public. Before making it public, see the checklist below.

## Checklist before publishing

- [ ] Replace the acknowledgement placeholders in `README.md` (video title, creator, link)
- [ ] Confirm the course allows sharing its sample data. The `.pbix` embeds the data. If it does not, remove the `.pbix` and keep only `src/` and `docs/`
- [ ] Confirm the names, emails and phone numbers in the data are sample values and not real people
- [ ] Add screenshots to `assets/` (see `assets/README.md`) and link them in the README
- [ ] Decide whether to fix the known issues first, or publish with the status page as it is (it is honest about them)
- [ ] Check the "Mermaid" diagram renders in `docs/data_model.md` on GitHub

## Commands

Run these in the folder that contains `README.md`:

```bash
git init
git add .
git commit -m "Initial commit: Power BI star schema data model and documentation"
git branch -M main
git remote add origin https://github.com/bhagabatabrahma0106-dotcom/powerbi-star-schema-data-modeling.git
git push -u origin main
```

Create the empty repository on GitHub first (no README, license or .gitignore, since they are already here).

## Suggested commit messages for later work

```text
fix: remove fact_sales merge that duplicated order fulfilment rows
fix: correct customer measures (distinct customers, not orders)
feat: relate dim_date to fact tables and mark as date table
feat: add sales vs target measures
docs: add screenshots and update project status
```

## Suggested releases

| Tag | Meaning |
|---|---|
| `v0.1.0` | First publication: model as built, with documented issues |
| `v0.2.0` | Known model issues fixed |
| `v1.0.0` | Report pages built, RLS tested, screenshots added |

## Large files

The `.pbix` is about 3.3 MB, which is fine for normal Git. If it grows past about 50 MB, use Git LFS (`git lfs track "*.pbix"`).
