# SQL Concepts Coverage

This page maps each SQL concept used in the project to the files where it is implemented.

---

## Coverage by area

| Area | Evidence |
|---|---|
| Core SQL querying | `answers/01_core_sql_questions.sql`, `sql/10_analyst_case_studies.sql` |
| Joins and relational thinking | `sql/05_business_views.sql`, star-schema model |
| Aggregations and KPIs | `sql/05_business_views.sql`, `reports/executive_insights.md` |
| CTEs and readable query design | `sql/10_analyst_case_studies.sql` |
| Window functions | `answers/02_advanced_sql_window_functions.sql`, `sql/10_analyst_case_studies.sql` |
| Data cleaning and standardization | `sql/02_load_csv_postgres.sql` |
| Data-quality testing | `sql/04_data_quality_tests.sql`, `tests/data_quality_assertions.sql` |
| Reconciliation | `tests/reconciliation_checks.sql` |
| Deduplication | `sql/11_deduplication_examples.sql` |
| Star schema and dimensional modeling | `sql/01_create_tables.sql`, `docs/erd.md` |
| SCD Type 2 history handling | `fact_customer_risk_history`, `sql/12_scd_type2_customer_risk_history.sql` |
| ETL / ELT loading | `sql/02_load_csv_postgres.sql`, Docker, Makefile |
| Stored functions and procedures | `sql/07_functions_procedures.sql` |
| Transactions and safe changes | `sql/13_transaction_control_examples.sql` |
| Security and permissions | `sql/08_security_roles.sql` |
| Query optimization | `sql/03_constraints_indexes.sql`, `sql/09_performance_tuning_examples.sql` |
| Dashboard-ready reporting | `mart` views and materialized views |

---

## Skills by file

| Job skill | Where implemented | Why it matters |
|---|---|---|
| Joins | `sql/05_business_views.sql`, `sql/10_analyst_case_studies.sql` | Combines customer, account, product, branch, institution, campaign, loan, fraud, and service data. |
| Aggregations | `sql/05_business_views.sql`, reports | Produces balances, counts, rates, totals, averages, and executive KPIs. |
| CTEs | Case studies and dedup examples | Makes complex analysis readable and testable step by step. |
| Window functions | `answers/02_advanced_sql_window_functions.sql`, case studies | Supports ranking, prior-period comparison, rolling metrics, deciles, and deduplication. |
| `CASE WHEN` logic | Views, functions, case studies | Converts raw fields into business categories such as risk tier, delinquency bucket, and SLA flag. |
| Date calculations | `dim_date`, loan/service/campaign facts | Supports month-end reporting, aging, rolling windows, and trend analysis. |
| Data cleaning | `sql/02_load_csv_postgres.sql` | Standardizes date keys, score labels, and SLA flags before reporting. |
| Deduplication | `sql/11_deduplication_examples.sql` | Shows duplicate detection, review, and safe deduplication patterns. |
| Subqueries | Functions, tests, case studies | Demonstrates flexible analytical query design. |
| Views | `sql/05_business_views.sql` | Creates reusable business logic instead of one-off queries. |
| KPI reporting | `mart` schema views | Provides business-ready outputs for finance, risk, branch, and service dashboards. |
| Financial calculations | Loan, card, balance, fraud, and campaign logic | Shows practical finance analytics: interest, fees, utilization, loss, conversion, and target attainment. |
| Data quality checks | `sql/04_data_quality_tests.sql`, `tests/` | Catches broken keys, invalid dates and rule violations before numbers are reported. |
| Reconciliation queries | `tests/reconciliation_checks.sql` | Validates source-to-target row counts and load completeness. |
| Indexing basics | `sql/03_constraints_indexes.sql` | Supports joins, filtering, and dashboard workloads. |
| Query optimization | `sql/09_performance_tuning_examples.sql` | Uses `EXPLAIN ANALYZE`, composite indexes, materialized views, and partitioning patterns. |
| Star schema design | `dim_`, `fact_`, bridge tables | Shows analytics-ready dimensional modeling. |
| Fact and dimension tables | 22-table model | Separates business entities, events, balances, targets, and transactions. |
| SCD Type 2 logic | `fact_customer_risk_history`, `sql/12_scd_type2_customer_risk_history.sql` | Preserves customer risk history with effective dating and current flags. |
| ETL / ELT pipelines | `sql/02_load_csv_postgres.sql`, `sql/run_all.sql` | Loads raw CSVs into typed PostgreSQL tables and performs standardization through a reproducible orchestration script. |
| Stored procedures | `audit.refresh_reporting_marts()` | Demonstrates operational refresh automation. |
| Transactions | `sql/13_transaction_control_examples.sql` | Shows safe use of `BEGIN`, `COMMIT`, `ROLLBACK`, and `SAVEPOINT`. |
| Security and permissions | `sql/08_security_roles.sql` | Applies least-privilege reporting access patterns. |
| Dashboard-ready reporting views | `sql/05_business_views.sql`, `sql/06_materialized_views.sql` | Gives BI tools such as Power BI or Tableau stable, documented tables to connect to. |
| Business problem solving with SQL | `sql/10_analyst_case_studies.sql`, reports | Converts banking questions into measurable insights. |

---

## SQL File Map

| File | Primary purpose |
|---|---|
| `sql/00_setup.sql` | Create schemas and setup foundation. |
| `sql/01_create_tables.sql` | Create typed banking tables. |
| `sql/02_load_csv_postgres.sql` | Load synthetic CSVs and standardize reporting fields. |
| `sql/03_constraints_indexes.sql` | Add primary keys, business keys, checks, foreign keys, and indexes. |
| `sql/04_data_quality_tests.sql` | Profile data-quality exceptions and business-valid nulls. |
| `sql/05_business_views.sql` | Create reusable mart views for KPIs and dashboards. |
| `sql/06_materialized_views.sql` | Create performance-oriented materialized views. |
| `sql/07_functions_procedures.sql` | Create reusable functions and refresh procedure. |
| `sql/08_security_roles.sql` | Create governed access roles and grants. |
| `sql/09_performance_tuning_examples.sql` | Show query-plan, indexing, materialized view, and partitioning patterns. |
| `sql/10_analyst_case_studies.sql` | Solve business questions with intermediate and advanced SQL. |
| `sql/11_deduplication_examples.sql` | Demonstrate duplicate detection and safe deduplication patterns. |
| `sql/12_scd_type2_customer_risk_history.sql` | Demonstrate SCD Type 2 expire-and-insert logic. |
| `sql/13_transaction_control_examples.sql` | Demonstrate safe transaction control and savepoints. |
| `sql/14_advanced_sql_patterns.sql` | Demonstrate optional advanced patterns such as recursive CTEs, pivots, lateral joins, arrays, and statistics. |
| `sql/run_all.sql` | Orchestrate the complete main build, case studies, performance examples, reconciliation, and assertion checks. |
| `sql/run_advanced.sql` | Orchestrate optional advanced SQL examples after the main build. |

---

## Notes on Topics Not Overused in the Main Build

Some advanced database topics are documented or shown as optional examples rather than forced into the production build:

- **Dynamic SQL** is not used because static SQL is safer and easier to review.
- **Triggers** are not used because this project favors explicit, transparent batch logic and audit checks.
- **JSON, geospatial and full-text search** are not central to this structured dataset; JSONB appears only as an optional example in `sql/14_advanced_sql_patterns.sql`.
- **Partitioning** is shown as a production pattern, but the dataset is small enough that physical partitioning is not required.
