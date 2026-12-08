# Calderbrook Insurance: Claims Performance Review (Jan–Jun 2026)

A PostgreSQL project that cleans, constrains and analyses a raw home-insurance claims extract for a leadership review. It covers data-quality remediation, referential integrity, a six-query performance report, query tuning with an index, and a transaction-safe summary reload.

*Calderbrook Insurance is a fictional company. All data is synthetic.*

## Business context

The Claims Operations Manager needed reliable January–June 2026 figures for the leadership team. Earlier reports had been distorted by inconsistent statuses, duplicate payments and test records left over from a system migration. All date-based figures use a fixed report date of **30 June 2026**.

## Data model

| Table | Grain | Key relationships |
|---|---|---|
| `policies` | One row per home insurance policy | Referenced by `claims.policy_id` |
| `assessors` | One row per claims assessor | `team_lead_id` references another assessor (self-reference) |
| `claims` | One row per claim | References `policies` and `assessors` (`assessor_id` NULL = unassigned) |
| `payments` | One row per payment made on a claim | References `claims` |
| `claim_events_archive` | One row per historical claim event (600,000 rows) | Standalone audit archive |

## Project structure

```
sql/
├── 00_setup.sql            Raw extract, loaded without keys or constraints
├── 01_data_quality.sql     Profiling, status standardisation, duplicate and orphan removal
├── 02_constraints.sql      Primary keys, foreign keys and CHECK constraints
├── 03_claims_report.sql    Report queries R1–R6
├── 04_performance.sql      EXPLAIN ANALYZE before and after indexing the archive lookup
└── 05_summary_reload.sql   Transaction-safe reload of the peril_summary table
```

## How to run

```bash
createdb calderbrook_claims
psql -d calderbrook_claims -f sql/00_setup.sql
psql -d calderbrook_claims -f sql/01_data_quality.sql
psql -d calderbrook_claims -f sql/02_constraints.sql
psql -d calderbrook_claims -f sql/03_claims_report.sql
psql -d calderbrook_claims -f sql/04_performance.sql
psql -d calderbrook_claims -f sql/05_summary_reload.sql
```

Run the files in order. Constraints are added only after the data has been cleaned.

## Data quality

| Issue | Rows affected | Action |
|---|---|---|
| Statuses entered by hand (10 variants of 3 real values) | 25 claims | Standardised with `INITCAP(TRIM(status))` |
| Duplicate payments (same claim, date and amount) | 2 payments (claims 105 and 116, £4,100 double-counted) | Removed with `ROW_NUMBER()`, keeping the earliest `payment_id` |
| Test claims linked to policies that do not exist | 2 claims (124, 125) and 1 linked payment | Payments removed first, then the claims |

After cleaning: **23 claims** and **15 payments**.

## Data integrity

- Primary keys on all four core tables.
- Foreign keys from `claims` to `policies` and `assessors`, from `payments` to `claims`, and from `assessors.team_lead_id` to `assessors`.
- CHECK constraints: status limited to `Open`, `Settled` or `Declined`; `closed_date` cannot be earlier than `claim_date`; payment amounts must be positive.

## Key findings

- **Q2 claim volume:** Flood (3 claims, £16,900), Storm (3, £7,800) and Theft (4, £5,500) were the only perils with three or more claims.
- **Assessor workload is uneven:** Tom Ashworth and Hannah Doyle hold 7 claims each, while Ewan Clarke and Leon Barker hold none.
- **Stalled claims:** 6 open claims have received no payment. Two have been open for more than 60 days (claim 107 for 125 days, with no assessor assigned), and 3 of the 6 are unassigned.
- **Payments:** £57,800 was paid out between January and June. May was the peak month at £20,200, and no payments were made in January.
- **Largest claims:** the biggest single claim is a £12,500 fire claim on a Combined policy. Two Buildings claims tie for second place at £6,800.
- **Flood risk shifting:** BL3, M14 and WN1 had flood claims in Q1 but none in Q2.

## Performance and indexing

Audit lookups on the 600,000-row archive filtered by `claim_id` used a parallel sequential scan (about 22.7 ms). Adding a B-tree index on `claim_id` changed the plan to a bitmap index scan and cut execution time to about 0.4 ms.

## Transactions and reload safety

`peril_summary` is rebuilt inside a single transaction (`DELETE` then `INSERT … SELECT`). Before the commit, its totals are reconciled against the source (23 claims, £99,150). Readers see the previous version of the table until the commit, so they never see it empty or half-loaded.

## Scaling considerations

The daily report is read-only, so it is suited to a read replica, which keeps reporting load off the primary database that handles new claims. The trade-off is replication lag: claims logged in the last few moments may not yet appear in the report.

## Limitations and future improvements

- Postcode district is derived at query time with `SPLIT_PART`. Storing it as its own column would make it easier to reuse and to index.
- `customer_name` is held on `policies`. A separate `customers` table would avoid repeating names when one customer has several policies.
- The summary reload could be scheduled and logged as part of an orchestrated pipeline.
