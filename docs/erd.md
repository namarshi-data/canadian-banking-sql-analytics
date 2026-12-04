# Entity Relationship Diagram

![Physical data model](images/data_model.png)

The text diagram below is generated from the 30 foreign keys in [`sql/03_constraints_indexes.sql`](../sql/03_constraints_indexes.sql). `|o` marks a nullable foreign key (`dim_customers.geo_id`, `fact_campaign_contacts.customer_id`).

```mermaid
erDiagram
    dim_branches ||--o{ fact_accounts : "branch_id"
    dim_branches ||--o{ fact_branch_monthly_targets : "branch_id"
    dim_branches ||--o{ fact_monthly_account_balances : "branch_id"
    dim_branches ||--o{ fact_transactions : "branch_id"
    dim_campaigns ||--o{ fact_campaign_contacts : "campaign_id"
    dim_customers ||--o{ bridge_account_customers : "customer_id"
    dim_customers ||--o{ fact_accounts : "customer_id"
    dim_customers |o--o{ fact_campaign_contacts : "customer_id"
    dim_customers ||--o{ fact_customer_risk_history : "customer_id"
    dim_customers ||--o{ fact_monthly_account_balances : "customer_id"
    dim_customers ||--o{ fact_service_requests : "customer_id"
    dim_customers ||--o{ fact_transactions : "customer_id"
    dim_date ||--o{ fact_monthly_account_balances : "date_key"
    dim_date ||--o{ fact_transactions : "date_key"
    dim_geography ||--o{ dim_branches : "geo_id"
    dim_geography |o--o{ dim_customers : "geo_id"
    dim_institutions ||--o{ dim_branches : "institution_id"
    dim_institutions ||--o{ fact_accounts : "institution_id"
    dim_institutions ||--o{ fact_monthly_account_balances : "institution_id"
    dim_institutions ||--o{ fact_transactions : "institution_id"
    dim_products ||--o{ fact_accounts : "product_id"
    dim_products ||--o{ fact_monthly_account_balances : "product_id"
    dim_products ||--o{ fact_transactions : "product_id"
    fact_accounts ||--o{ bridge_account_customers : "account_id"
    fact_accounts ||--o{ fact_card_statements : "account_id"
    fact_accounts ||--o{ fact_loans : "account_id"
    fact_accounts ||--o{ fact_monthly_account_balances : "account_id"
    fact_accounts ||--o{ fact_transactions : "account_id"
    fact_loans ||--o{ fact_loan_payments : "loan_id"
    fact_transactions ||--o{ fact_fraud_alerts : "transaction_id"
```

## Modelling notes

- The model uses dimensions, facts, and a bridge table to support many-to-many account ownership.
- `fact_monthly_account_balances` is the main monthly performance fact.
- `fact_transactions` is the transaction-level activity table.
- `fact_customer_risk_history` behaves like a slowly changing history table with current and historical records; `credit_score` is nullable for new-to-credit, thin-file, or unscoreable customers.
- `fact_campaign_contacts.customer_id` is optional because campaign activity can include prospects or anonymous/pre-acquisition leads; populated values can still be validated against `dim_customers`.
- Marts in the `mart` schema are built on top of these typed source tables.
