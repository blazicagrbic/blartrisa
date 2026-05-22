# A7 KS report package

This package defines the initial Report Editor / DWH implementation assets for the
new NBS A7 interest-rate report.

The repository did not contain an existing Report Editor codebase or database
objects, so the implementation is delivered as portable SQL Server artifacts and
technical documentation that can be applied to the target DWH schema and wired
into the Report Editor job that already generates regulatory reports.

## Scope

The A7 report code has 49 characters and 30 coded attributes:

| No | Attribute | Length | Start | End |
| --- | --- | ---: | ---: | ---: |
| 1 | Report type | 1 | 1 | 1 |
| 2 | Instrument type | 2 | 2 | 3 |
| 3 | Sector structure | 2 | 4 | 5 |
| 4 | Currency | 2 | 6 | 7 |
| 5 | Currency risk | 2 | 8 | 9 |
| 6 | Interest risk / reference rate | 2 | 10 | 11 |
| 7 | Contractual maturity | 2 | 12 | 13 |
| 8 | Housing loan type | 2 | 14 | 15 |
| 9 | First housing loan | 1 | 16 | 16 |
| 10 | Consumer loan type | 2 | 17 | 18 |
| 11 | Other loan / placement type | 2 | 19 | 20 |
| 12 | Lending type | 2 | 21 | 22 |
| 13 | Online product | 1 | 23 | 23 |
| 14 | Loan characteristic | 2 | 24 | 25 |
| 15 | Interest-rate type | 1 | 26 | 26 |
| 16 | Legal entity size | 1 | 27 | 27 |
| 17 | Related-party status | 1 | 28 | 28 |
| 18 | Sustainable financing | 2 | 29 | 30 |
| 19 | Funding source | 2 | 31 | 32 |
| 20 | Activity area | 3 | 33 | 35 |
| 21 | Collateral | 2 | 36 | 37 |
| 22 | Region | 1 | 38 | 38 |
| 23 | Notice period | 1 | 39 | 39 |
| 24 | Interest-rate variability | 2 | 40 | 41 |
| 25 | Problem loan | 1 | 42 | 42 |
| 26 | Initial fixed-rate period (IPFKS) | 2 | 43 | 44 |
| 27 | Loan size | 2 | 45 | 46 |
| 28 | Contract type | 1 | 47 | 47 |
| 29 | Contract subtype | 1 | 48 | 48 |
| 30 | Penalty interest | 1 | 49 | 49 |

## Delivered artifacts

- `sql/a7-ks/001_a7_ks_schema.sql`
  - A7 data-domain tables.
  - Map Report table for accounts and SSKR attributes.
  - DWH extension table for new client classifications.
  - A7 analytics, report aggregation and validation tables.
  - Procedures/functions for A7 code formation, aggregation and validation.
- `sql/a7-ks/002_a7_ks_seed.sql`
  - Attribute-position metadata.
  - NBS code dictionaries from the supplied methodology.
  - Bucket definitions for maturity and loan size.
  - Starter instrument/account mappings and applicability matrix rows that the
    bank can amend in Report Editor.

## Integration flow

1. Load monthly SSKR analytics as the base source for existing business and for
   new business rows that already exist in SSKR.
2. Load additional new-business rows with contract subtypes `2` and `3` directly
   from DWH/Core staging, because those rows are not present in monthly SSKR
   analytics.
3. Determine the instrument type through `a7.instrument_account_map`.
4. Derive every A7 attribute from SSKR attributes, DWH classifications or
   bank-maintained mapping domains.
5. Apply emergency/manual overrides from `a7.force_override`.
6. Persist detail rows in `a7.analytics_entry`.
7. Execute:

```sql
EXEC a7.usp_refresh_a7_report @report_date = '2026-05-31';
EXEC a7.usp_validate_a7_analytics @report_date = '2026-05-31';
```

8. Report Editor exports `a7.report_row` to XML, using `a7_code` as the `Sifra`
   tag and the aggregated measures as A7 values.

## DWH extensions expected from upstream loads

The table `a7.client_classification` captures the new DWH data needed by A7:

- A7 sector structure.
- A7 activity area.
- Flag indicating whether the customer already has an active, unpaid housing
  loan in the banking system.

Banks may populate this table from NBS imports, Core extracts or manual DWH
staging, depending on their source-system capabilities.

## Validation model

`a7.usp_validate_a7_analytics` stores all detected issues in
`a7.validation_issue`. The current validation layer checks:

- A7 code length equals 49 characters.
- Attribute values have the configured code length.
- Attribute values exist in the relevant A7 dictionary.
- Required attributes from the A7 applicability matrix are populated.
- Not-applicable attributes from the matrix are not populated unless a matrix
  default code is explicitly configured.

Additional controls from the final NBS electronic instruction can be added as new
rows/procedures without changing the analytics storage model.
