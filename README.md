# Canadian Banking SQL Analytics

**A PostgreSQL project that turns synthetic banking data into reusable reporting for credit risk, fraud operations, branch performance and service levels, with every table reconciled to source before any number is reported.**

![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL-336791)
![Docker](https://img.shields.io/badge/Run%20with-Docker-2496ED)
![Data](https://img.shields.io/badge/Data-Synthetic-lightgrey)
![Validation](https://img.shields.io/badge/Reconciliation-22%2F22%20passed-brightgreen)

> All data is synthetic: 514,632 generated records across 22 CSV tables. The project contains no real customer records or confidential bank data, and its outputs are demonstrations, not findings about actual Canadian banks.

---

## At a glance

| | |
|---|---|
| **Business problem** | Banking reporting depends on consistent definitions and reliable data across accounts, transactions, lending and service operations. |
| **What I built** | A star-schema warehouse in PostgreSQL, reusable reporting views, analyst case studies and automated validation, reproducible with one command. |
| **Proof the numbers hold** | 22 of 22 tables reconcile to their source files, and 9 of 9 data-quality assertions pass on a clean build. |
| **Why synthetic data** | Real bank data is confidential. Generating realistic data let me practise the full pipeline: loading, history tracking, reconciliation and reporting. |

I built the schema, loading workflow, reporting views, case studies and validation checks. The project shows how I approach an analytics task: define the business question, establish the data relationships, validate the inputs, then produce results that can be investigated and explained.

---

## Key findings

<<<<<<< HEAD
> Results from the reporting views on the synthetic data (2023–2025; branch targets cover 2024–2025). They show what the reporting layer surfaces, not facts about real banks. More detail in [`reports/executive_insights.md`](reports/executive_insights.md).
=======
> Results from the reporting views on the synthetic data (January 2024 – December 2025). They show what the reporting layer surfaces, not facts about real banks. More detail in [`reports/executive_insights.md`](reports/executive_insights.md).
>>>>>>> 0faf180646ffc285ad915a070498eebc2776c645

1. **Branch targets look miscalibrated, not 226 failing branches.** In December 2025, every one of the 226 branches missed its deposit, lending and new-account targets. Across 2024–2025, the median branch reached only 9% of its deposit target and 3% of its new-account target. A gap that uniform points to how the targets were set, so I flagged the targets for review before ranking branches. On service levels, 55 branches (24%) missed their SLA target.
2. **Most fraud alerts are false positives.** Only 15.4% of 1,800 alerts were confirmed fraud. Velocity Spike alerts carried both the most confirmed loss ($27.2K) and the most false positives (346), so they're the first rule to tune. Known Compromise alerts had the lowest confirmation rate (9.6%).
3. **The risk segments don't rank-order delinquency.** Customers in the "High" risk segment were no more delinquent than "Low" (5.4% vs 5.8% of payments 30+ days late), so the segmentation needs recalibration before it drives review queues. New and thin-file customers had the highest 30+ day rate, 7.5%, about 1.3 times the 5.7% average.
4. **One in three service requests breaches SLA (32.9%).** Medium-priority Mobile App requests were worst at 36.1% (696 requests), while urgent phone requests were best at 22.6%. Urgent work gets triaged; routine digital requests wait longest.

**Recommendation:** fix the definitions before acting on the signals. Recalibrate branch targets and risk segments first, because both currently flag problems that come from how they're defined. Then tune the Velocity Spike fraud rule and add SLA monitoring for routine Mobile App requests.

---

## Business questions and reporting outputs

| Business question | Reporting output |
|---|---|
| How do deposit balances, interest income and fees vary across institutions and over time? | Monthly institution KPI view |
| Which branches are below their deposit, loan-origination, new-account or service targets? | Branch target-attainment view |
| Which customers warrant closer review based on risk segment, card utilization and delinquency? | Customer 360 view and loan delinquency analysis |
| Where are confirmed fraud losses and false-positive pressure concentrated? | Fraud operations view |
| How do campaigns compare on conversion and estimated return? | Campaign performance view |
| Which channels, request types and priorities have the highest SLA breach rates? | Service SLA view |
| Which data issues could undermine reporting reliability? | Reconciliation results and data-quality assertions |

These outputs support investigation and prioritization. They are not automated lending or fraud decisions, and campaign return is an estimated proxy, not a verified financial return.

---

## Data quality and reconciliation

| Validation | Passed | Failed |
|---|---:|---:|
| Table-level row-count reconciliation | 22 | 0 |
| Data-quality assertions | 9 | 0 |

The assertions cover duplicate records, orphan keys, invalid dates, numeric ranges and service-date logic.

<<<<<<< HEAD
**Calendar exception:** three transactions are dated outside the 2023–2025 calendar (November 2021, March 2022 and January 2026). The load keeps them and extends `dim_date` from 1,096 to 1,099 rows so every transaction maps to a date, and a data-quality check flags all three for review with the source system. `dim_date` is checked against a minimum row count; every other table reconciles exactly to its source file.
=======
**Calendar exception:** `dim_date` is deliberately extended from 1,096 to 1,099 rows during loading, so every valid transaction date maps to the calendar. It is checked against a minimum row count; all fact tables reconcile exactly to their source files.
>>>>>>> 0faf180646ffc285ad915a070498eebc2776c645

Row-count reconciliation confirms the load is complete. The assertions test specific business rules; together they don't prove every KPI definition is correct, which is why the definitions are documented in the views.

---

## Data model

```mermaid
erDiagram
    dim_institutions ||--o{ dim_branches : has
    dim_geography ||--o{ dim_branches : locates
    dim_geography ||--o{ dim_customers : locates
    dim_customers ||--o{ fact_accounts : owns
    dim_institutions ||--o{ fact_accounts : manages
    dim_branches ||--o{ fact_accounts : opens
    dim_products ||--o{ fact_accounts : classifies
    fact_accounts ||--o{ bridge_account_customers : has_joint_owners
    dim_customers ||--o{ bridge_account_customers : participates
    fact_accounts ||--o{ fact_monthly_account_balances : reports
    dim_date ||--o{ fact_monthly_account_balances : dates
    fact_accounts ||--o{ fact_transactions : posts
    dim_date ||--o{ fact_transactions : dates
    fact_accounts ||--o{ fact_card_statements : bills
    dim_customers ||--o{ fact_customer_risk_history : has
    fact_accounts ||--o{ fact_loans : funds
    fact_loans ||--o{ fact_loan_payments : receives
    fact_transactions ||--o{ fact_fraud_alerts : triggers
    dim_campaigns ||--o{ fact_campaign_contacts : sends
    dim_customers ||--o{ fact_campaign_contacts : receives_when_customer_linked
    dim_branches ||--o{ fact_branch_monthly_targets : targets
    fact_accounts ||--o{ fact_service_requests : supports
```

Full modelling notes: [`docs/erd.md`](docs/erd.md).

| Domain | Tables |
|---|---|
| Customers and geography | `dim_customers`, `dim_geography`, `fact_customer_risk_history` |
| Institutions and branches | `dim_institutions`, `dim_branches`, `fact_branch_monthly_targets` |
| Products and accounts | `dim_products`, `fact_accounts`, `bridge_account_customers`, `fact_monthly_account_balances` |
| Transactions and cards | `fact_transactions`, `fact_card_statements` |
| Lending | `fact_loans`, `fact_loan_payments`, `dim_interest_rates` |
| Campaigns and service | `dim_campaigns`, `fact_campaign_contacts`, `fact_service_requests` |
| Fraud, tax, FX and calendar | `fact_fraud_alerts`, `dim_tax_rates`, `fact_fx_rates`, `dim_date` |

---

## SQL skills demonstrated

| Area | Implementation |
|---|---|
| Business analysis | Multi-table joins, conditional aggregation, date calculations, CTEs and subqueries |
| Comparative and time-based analysis | `ROW_NUMBER`, `RANK`, `NTILE`, `LAG`, `LEAD`, rolling averages and percentiles |
| Data modelling | Typed schemas, primary and foreign keys, fact and dimension tables, account–customer bridge |
| Reusable reporting | Business views, materialized views and refresh procedures |
| Data validation | Reconciliation assertions, duplicate detection, orphan-key and range checks |
| Performance investigation | Composite and covering indexes, `EXPLAIN ANALYZE`, sargable filters, partitioning examples |
<<<<<<< HEAD
| Access control | Read-only and analyst roles with schema, table and function grants |
| Optional advanced examples | SCD Type 2 history, transaction control, recursive CTEs, lateral joins, pivots, arrays and JSONB |

Full coverage: [`sql_concepts_coverage.md`](docs/sql_concepts_coverage.md).
=======
| Access control | Read-only and analyst roles, grants and revokes |
| Optional advanced examples | SCD Type 2 history, transaction control, recursive CTEs, lateral joins, pivots, arrays and JSONB |

Full coverage: [`sql_concepts_coverage.md`](docs/sql_concepts_coverage.md) and the [SQL topic roadmap](docs/sql_topic_roadmap_beginner_to_advanced.md).
>>>>>>> 0faf180646ffc285ad915a070498eebc2776c645

---

## Where to start reviewing

| File | What to look for |
|---|---|
| [`10_analyst_case_studies.sql`](sql/10_analyst_case_studies.sql) | Business questions translated into SQL analysis |
| [`05_business_views.sql`](sql/05_business_views.sql) | Reusable KPI definitions and reporting logic |
| [`04_data_quality_tests.sql`](sql/04_data_quality_tests.sql) | Validation rules and checks |
| [`executive_insights.md`](reports/executive_insights.md) | Findings written for a business audience |
| [`run_all.sql`](sql/run_all.sql) | Main build sequence |
| [`12_scd_type2_customer_risk_history.sql`](sql/12_scd_type2_customer_risk_history.sql) | Tracking how a customer's risk changes over time |

---

## Run locally

Prerequisites: Docker with Docker Compose, and `make`. From the repository root:

```bash
docker compose up -d     # start PostgreSQL
make wait-db             # wait until it accepts connections
make all                 # build, load CSVs, create views, run case studies and checks
```

| Command | Purpose |
|---|---|
| `make tests` | Run reconciliation and data-quality checks |
| `make cases` | Run analyst case studies |
| `make advanced` | Run optional advanced SQL examples (SCD Type 2 and transaction examples roll back their changes) |
| `make rebuild` | Rebuild the database from scratch. Check the target first if you have local changes to keep |

PostgreSQL runs on host port `5433` to avoid clashing with a local install on `5432`.

```text
Host: localhost   Port: 5433   Database: canadian_banking   Schema: banking
User: banking_admin   Password: banking_admin_password
```

These are local development credentials for this demo only. To connect through the container:

```bash
docker compose exec postgres psql -U banking_admin -d canadian_banking
```

---

## Scope and limitations

- The dataset is synthetic. Institution names (RBC, TD, CIBC, BMO, BNS, NBC) are used for realism only; every balance, ranking and risk measure attached to them is generated and says nothing about the real institutions or their customers.
- Validation covers the implemented rules; passing checks doesn't guarantee every possible data issue has been caught.
- Risk segments, campaign revenue estimates and other derived measures depend on the definitions in the SQL.
- Performance examples illustrate tuning methods, not production-scale benchmarks. Docker provides a reproducible local environment, not a live banking deployment.

---

## About the author

**Namarshi Palit**, Data Analyst in Toronto, focused on banking analytics, BI reporting, data quality and reconciliation.

[GitHub](https://github.com/namarshi-data) · [LinkedIn](https://www.linkedin.com/in/namarshi-palit-1a9534186) · [Email](mailto:namarshi.palit.official@gmail.com)
