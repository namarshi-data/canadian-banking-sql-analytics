# Project Summary

## Canadian Banking SQL Analytics

A PostgreSQL analytics warehouse built on synthetic data modelled on Canada's six largest banks (RBC, TD, Scotiabank, BMO, CIBC and National Bank). It covers customers, accounts, balances, transactions, cards, loans, fraud alerts, campaigns, branch targets and service requests.

## What it does

- Loads 514,632 synthetic records from 22 CSV files into a typed star schema with an account–customer bridge table.
- Standardizes data during load: derives transaction date keys, extends the calendar for out-of-period transactions, labels missing credit scores and recalculates SLA breach flags from resolution times.
- Publishes reusable reporting views and materialized views for institution KPIs, branch targets, customer 360, card risk, loan delinquency, fraud operations, campaigns and service SLAs.
- Answers 15 business questions in `sql/10_analyst_case_studies.sql`.
- Validates every build: 22 of 22 tables reconcile to their source row counts and 9 of 9 data-quality assertions pass.

## Validation status

- Reconciliation: 22 passed, 0 failed. `dim_date` is checked against a minimum row count because the load adds three dates for out-of-period transactions; every other table reconciles exactly.
- Assertions: 9 passed, 0 failed.
- Review items reported by `sql/04_data_quality_tests.sql`: high card utilization, payments more than 30 days late, missing postal codes, missing credit scores, prospect campaign contacts, three out-of-period transactions, 180 fraud alerts closed as confirmed fraud with fraud flag = 0, and 132 flag-positive fraud alerts that aren't closed yet.

## Optional advanced examples

Run after the main build with `make advanced`:

- `sql/11_deduplication_examples.sql`: duplicate detection and safe deduplication.
- `sql/12_scd_type2_customer_risk_history.sql`: SCD Type 2 expire-and-insert history.
- `sql/13_transaction_control_examples.sql`: `BEGIN`, `COMMIT`, `ROLLBACK` and `SAVEPOINT`.
- `sql/14_advanced_sql_patterns.sql`: recursive CTEs, pivots and unpivots, lateral joins, arrays, JSONB and statistical summaries.

Examples that change data roll back their changes, so the warehouse stays as built.
