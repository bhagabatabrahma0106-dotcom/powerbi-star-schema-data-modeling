# Row-level security (RLS)

## How it works

| Piece | What it is |
|---|---|
| `security` table | Two columns: `user_mail`, `region`. One row per user. |
| Relationship | `dim_customer[region]` to `security[region]` (many-to-one) |
| RLS role | Filter on `dim_customer` (role name currently "Untitled") |

```dax
[region] = LOOKUPVALUE(
    security[region],
    security[user_mail],
    USERPRINCIPALNAME()
)
```

When someone opens the report, `USERPRINCIPALNAME()` returns their sign-in email. `LOOKUPVALUE` finds that email in `security` and returns their region. `dim_customer` is filtered to that region, and the filter flows down to `fact_sales` and `fact_order_fullfillment` through the relationships.

## Users in the sample `security` table

| Email | Region |
|---|---|
| nora.adel@arka.com | North America |
| hans.weber@arka.com | Europe |
| kenji.sato@arka.com | Asia Pacific |
| diego.ramos@arka.com | Latin America |
| omar.farouk@arka.com | Middle East |

`dim_customer` holds these regions: Asia Pacific, Europe, Latin America, Middle East, North America.

## Test in Power BI Desktop

1. Go to **Modeling > View as**.
2. Tick the RLS role.
3. Tick **Other user** and enter one of the emails above.
4. Click OK. Cards and tables should show only customers from that region.
5. Repeat for a second email and confirm the numbers change.
6. A user not in the `security` table is expected to see no customer data (the lookup returns blank). Confirm this in the test.

## Use in the Power BI Service

1. Publish the report.
2. Open the dataset's **Security** settings.
3. Add real user accounts to the role. The emails in the `security` table must match their sign-in emails.

## To do

- [ ] Rename the role from "Untitled" to something meaningful, such as `Regional access`
- [ ] Record the result of the "View as" test for each region
- [ ] Decide what happens to users who are not listed (expected: they see no customers; to be confirmed by testing)
