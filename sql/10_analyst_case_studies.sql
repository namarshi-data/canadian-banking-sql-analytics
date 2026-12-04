\echo 'Running analyst case studies...'

SET search_path TO banking, mart, public;

-- Case 01: Monthly ending balance trend by institution with MoM growth.
WITH monthly AS (
    SELECT
        month_end_date,
        institution_code,
        SUM(ending_balance) AS ending_balance
    FROM mart.v_monthly_institution_kpis
    GROUP BY month_end_date, institution_code
), with_lag AS (
    SELECT
        month_end_date,
        institution_code,
        ending_balance,
        LAG(ending_balance) OVER (PARTITION BY institution_code ORDER BY month_end_date) AS prior_month_balance
    FROM monthly
)
SELECT
    month_end_date,
    institution_code,
    ending_balance,
    prior_month_balance,
    mart.month_over_month_pct(ending_balance, prior_month_balance) AS mom_growth_pct
FROM with_lag
ORDER BY month_end_date DESC, institution_code
LIMIT 36;

-- Case 02: Latest deposit market share by Big 5 institution.
WITH latest_month AS (
    SELECT MAX(month_end_date) AS month_end_date
    FROM mart.v_monthly_institution_kpis
), deposit_balances AS (
    SELECT
        k.institution_code,
        k.institution_name,
        SUM(k.ending_balance) AS deposit_balance
    FROM mart.v_monthly_institution_kpis k
    JOIN latest_month lm ON lm.month_end_date = k.month_end_date
    WHERE k.product_family = 'Deposit'
      AND k.institution_group = 'Big 5'
    GROUP BY k.institution_code, k.institution_name
)
SELECT
    institution_code,
    institution_name,
    deposit_balance,
    ROUND(deposit_balance / SUM(deposit_balance) OVER (), 4) AS big5_deposit_market_share
FROM deposit_balances
ORDER BY deposit_balance DESC;

-- Case 03: Branch target misses across deposit, originations, new accounts, and SLA.
SELECT
    month_end_date,
    institution_code,
    branch_code,
    branch_name,
    province,
    deposit_target_attainment,
    origination_target_attainment,
    new_account_target_attainment,
    sla_target_attainment,
    (CASE WHEN deposit_target_attainment < 1 THEN 1 ELSE 0 END
     + CASE WHEN origination_target_attainment < 1 THEN 1 ELSE 0 END
     + CASE WHEN new_account_target_attainment < 1 THEN 1 ELSE 0 END
     + CASE WHEN sla_target_attainment < 1 THEN 1 ELSE 0 END) AS missed_target_count
FROM mart.v_branch_target_attainment
ORDER BY missed_target_count DESC, month_end_date DESC
LIMIT 50;

-- Case 04: Customer 360 review queue for high-risk or high-opportunity customers.
SELECT
    customer_id,
    customer_number,
    province,
    customer_segment,
    latest_total_balance,
    deposit_balance,
    wealth_balance,
    credit_score,
    risk_segment,
    max_card_utilization,
    max_card_days_past_due,
    recommended_action
FROM mart.v_customer_360
WHERE recommended_action IN ('Review','Wealth Cross-Sell')
ORDER BY
    CASE recommended_action WHEN 'Review' THEN 1 ELSE 2 END,
    latest_total_balance DESC
LIMIT 100;

-- Case 05: Card portfolio risk by institution and province.
SELECT
    statement_month,
    institution_code,
    province,
    COUNT(*) AS statement_count,
    ROUND(AVG(utilization_rate), 4) AS avg_utilization,
    COUNT(*) FILTER (WHERE utilization_rate >= 0.90) AS high_utilization_count,
    COUNT(*) FILTER (WHERE days_past_due > 0) AS delinquent_statement_count,
    ROUND(AVG(CASE WHEN card_review_priority = 'High Review Priority' THEN 1.0 ELSE 0.0 END), 4) AS high_review_rate
FROM mart.v_card_risk
GROUP BY statement_month, institution_code, province
ORDER BY statement_month DESC, high_review_rate DESC
LIMIT 50;

-- Case 06: Loan delinquency buckets by risk segment.
SELECT
    due_month,
    institution_code,
    risk_segment,
    delinquency_bucket,
    COUNT(*) AS payment_count,
    SUM(amount_due) AS amount_due,
    SUM(amount_paid) AS amount_paid,
    SUM(amount_due - amount_paid) AS unpaid_gap,
    ROUND(AVG(days_late), 2) AS avg_days_late
FROM mart.v_loan_delinquency
GROUP BY due_month, institution_code, risk_segment, delinquency_bucket
ORDER BY due_month DESC, unpaid_gap DESC
LIMIT 60;

-- Case 07: Fraud alert outcomes by alert type, reported two ways.
-- The fraud flag and the resolution status disagree for some alerts, so the
-- flag-based rate and the status-based counts are shown side by side.
SELECT
    alert_type,
    SUM(alert_count) AS alert_count,
    SUM(fraud_flag_count) AS fraud_flag_count,
    ROUND(SUM(fraud_flag_count)::numeric / NULLIF(SUM(alert_count), 0), 4) AS fraud_flag_rate,
    SUM(closed_confirmed_status_count) AS closed_confirmed_status_count,
    ROUND(SUM(closed_confirmed_status_count)::numeric / NULLIF(SUM(alert_count), 0), 4) AS closed_confirmed_status_rate,
    SUM(closed_false_positive_count) AS closed_false_positive_count,
    SUM(not_closed_count) AS not_closed_count,
    SUM(status_flag_conflict_count) AS status_flag_conflict_count,
    SUM(estimated_loss_amount) AS estimated_loss_amount
FROM mart.v_fraud_operations
GROUP BY ROLLUP (alert_type)
ORDER BY (alert_type IS NULL), estimated_loss_amount DESC;

-- Case 08: Campaign conversion and estimated ROI by campaign and test group.
SELECT
    campaign_name,
    campaign_type,
    target_product_family,
    test_group,
    SUM(contact_count) AS contact_count,
    SUM(opened_count) AS opened_count,
    SUM(clicked_count) AS clicked_count,
    SUM(converted_count) AS converted_count,
    ROUND(SUM(converted_count)::numeric / NULLIF(SUM(contact_count), 0), 4) AS conversion_rate,
    SUM(estimated_revenue) AS estimated_revenue,
    MAX(budget_amount) AS budget_amount,
    ROUND(SUM(estimated_revenue) / NULLIF(MAX(budget_amount), 0), 4) AS revenue_to_budget_ratio
FROM mart.v_campaign_performance
GROUP BY campaign_name, campaign_type, target_product_family, test_group
ORDER BY revenue_to_budget_ratio DESC, conversion_rate DESC;

-- Case 09: Service SLA root-cause view by request type and channel.
SELECT
    created_month,
    institution_code,
    request_type,
    priority,
    request_channel,
    SUM(request_count) AS request_count,
    SUM(breached_count) AS breached_count,
    ROUND(SUM(breached_count)::numeric / NULLIF(SUM(request_count), 0), 4) AS breach_rate,
    ROUND(AVG(avg_resolution_hours), 2) AS avg_resolution_hours,
    ROUND(AVG(p90_resolution_hours)::numeric, 2) AS avg_p90_resolution_hours
FROM mart.v_service_sla
GROUP BY created_month, institution_code, request_type, priority, request_channel
HAVING SUM(request_count) >= 5
ORDER BY created_month DESC, breach_rate DESC, request_count DESC
LIMIT 50;

-- Case 10: Product cross-sell gap by customer segment.
WITH customer_product_flags AS (
    SELECT
        a.customer_id,
        MAX(CASE WHEN p.product_family = 'Deposit' THEN 1 ELSE 0 END) AS has_deposit,
        MAX(CASE WHEN p.product_family = 'Card' THEN 1 ELSE 0 END) AS has_card,
        MAX(CASE WHEN p.product_family = 'Loan' THEN 1 ELSE 0 END) AS has_loan,
        MAX(CASE WHEN p.product_family = 'Wealth' THEN 1 ELSE 0 END) AS has_wealth
    FROM banking.fact_accounts a
    JOIN banking.dim_products p ON p.product_id = a.product_id
    WHERE a.account_status = 'Open'
    GROUP BY a.customer_id
)
SELECT
    c.customer_segment,
    COUNT(*) AS customers,
    ROUND(AVG(has_deposit::numeric), 4) AS deposit_penetration,
    ROUND(AVG(has_card::numeric), 4) AS card_penetration,
    ROUND(AVG(has_loan::numeric), 4) AS loan_penetration,
    ROUND(AVG(has_wealth::numeric), 4) AS wealth_penetration,
    COUNT(*) FILTER (WHERE has_deposit = 1 AND has_wealth = 0) AS deposit_without_wealth_customers
FROM customer_product_flags f
JOIN banking.dim_customers c ON c.customer_id = f.customer_id
GROUP BY c.customer_segment
ORDER BY customers DESC;

-- Case 11: Cohort retention by first-account year and months since first account.
-- Retention at 0, 3, 6, 12 and 24 months. Only customers whose first account opened
-- inside the balance history are included, and each milestone counts only customers
-- who have had time to reach it, so recent cohorts are not understated.
WITH bounds AS (
    SELECT
        DATE_TRUNC('month', MIN(month_end_date))::date AS first_month,
        DATE_TRUNC('month', MAX(month_end_date))::date AS last_month
    FROM banking.fact_monthly_account_balances
), first_account AS (
    SELECT
        a.customer_id,
        DATE_TRUNC('month', MIN(a.open_date))::date AS cohort_month
    FROM banking.fact_accounts a
    GROUP BY a.customer_id
    HAVING DATE_TRUNC('month', MIN(a.open_date)) >= (SELECT first_month FROM bounds)
), milestones AS (
    SELECT * FROM (VALUES (0), (3), (6), (12), (24)) AS m(months_since_first_account)
), eligible AS (
    SELECT
        fa.customer_id,
        EXTRACT(YEAR FROM fa.cohort_month)::integer AS cohort_year,
        m.months_since_first_account,
        (fa.cohort_month + m.months_since_first_account * INTERVAL '1 month')::date AS milestone_month
    FROM first_account fa
    CROSS JOIN milestones m
    WHERE fa.cohort_month + m.months_since_first_account * INTERVAL '1 month' <= (SELECT last_month FROM bounds)
), activity AS (
    SELECT DISTINCT customer_id, DATE_TRUNC('month', month_end_date)::date AS activity_month
    FROM banking.fact_monthly_account_balances
)
SELECT
    e.cohort_year,
    e.months_since_first_account,
    COUNT(*) AS eligible_customers,
    COUNT(act.customer_id) AS active_customers,
    ROUND(COUNT(act.customer_id)::numeric / NULLIF(COUNT(*), 0), 4) AS retention_rate
FROM eligible e
LEFT JOIN activity act
       ON act.customer_id = e.customer_id
      AND act.activity_month = e.milestone_month
GROUP BY e.cohort_year, e.months_since_first_account
ORDER BY e.cohort_year, e.months_since_first_account;

-- Case 12: Balance concentration (Pareto): how many customers hold 80% of balances.
WITH latest AS (
    SELECT MAX(month_end_date) AS month_end_date FROM banking.fact_monthly_account_balances
), customer_balances AS (
    SELECT
        b.customer_id,
        SUM(b.ending_balance) AS total_balance
    FROM banking.fact_monthly_account_balances b
    JOIN latest l ON l.month_end_date = b.month_end_date
    GROUP BY b.customer_id
), ranked AS (
    SELECT
        customer_id,
        total_balance,
        SUM(total_balance) OVER (ORDER BY total_balance DESC, customer_id) AS running_balance,
        SUM(total_balance) OVER () AS portfolio_balance
    FROM customer_balances
)
SELECT
    COUNT(*) FILTER (WHERE running_balance / NULLIF(portfolio_balance, 0) <= 0.80) AS customers_holding_80pct,
    COUNT(*) AS customers_with_balances,
    ROUND(COUNT(*) FILTER (WHERE running_balance / NULLIF(portfolio_balance, 0) <= 0.80)::numeric
          / NULLIF(COUNT(*), 0), 4) AS share_of_customers
FROM ranked;

-- Case 13: Balance volatility using rolling windows.
-- Rolling metrics are calculated over every month; the output shows the 50 customers
-- with the most volatile balances in the latest month.
WITH monthly AS (
    SELECT
        customer_id,
        month_end_date,
        SUM(ending_balance) AS total_balance
    FROM banking.fact_monthly_account_balances
    GROUP BY customer_id, month_end_date
), with_change AS (
    SELECT
        customer_id,
        month_end_date,
        total_balance,
        total_balance - LAG(total_balance) OVER (PARTITION BY customer_id ORDER BY month_end_date) AS balance_change
    FROM monthly
), rolling AS (
    SELECT
        customer_id,
        month_end_date,
        total_balance,
        balance_change,
        AVG(total_balance) OVER (PARTITION BY customer_id ORDER BY month_end_date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS rolling_3_month_avg_balance,
        STDDEV_SAMP(balance_change) OVER (PARTITION BY customer_id ORDER BY month_end_date ROWS BETWEEN 5 PRECEDING AND CURRENT ROW) AS rolling_6_month_balance_change_stddev
    FROM with_change
)
SELECT
    customer_id,
    month_end_date,
    total_balance,
    balance_change,
    ROUND(rolling_3_month_avg_balance, 2) AS rolling_3_month_avg_balance,
    ROUND(rolling_6_month_balance_change_stddev, 2) AS rolling_6_month_balance_change_stddev
FROM rolling
WHERE month_end_date = (SELECT MAX(month_end_date) FROM monthly)
ORDER BY rolling_6_month_balance_change_stddev DESC NULLS LAST
LIMIT 50;

-- Case 14: Customer balance tiers using NTILE, summarized by decile.
WITH latest AS (
    SELECT MAX(month_end_date) AS month_end_date FROM banking.fact_monthly_account_balances
), customer_balance AS (
    SELECT
        b.customer_id,
        SUM(b.ending_balance) AS total_balance
    FROM banking.fact_monthly_account_balances b
    JOIN latest l ON l.month_end_date = b.month_end_date
    GROUP BY b.customer_id
), tiered AS (
    SELECT
        customer_id,
        total_balance,
        NTILE(10) OVER (ORDER BY total_balance DESC) AS balance_decile
    FROM customer_balance
)
SELECT
    balance_decile,
    COUNT(*) AS customers,
    MIN(total_balance) AS min_balance,
    MAX(total_balance) AS max_balance,
    SUM(total_balance) AS decile_balance,
    ROUND(SUM(total_balance) / NULLIF(SUM(SUM(total_balance)) OVER (), 0), 4) AS share_of_total_balance
FROM tiered
GROUP BY balance_decile
ORDER BY balance_decile;

-- Case 15: Data-quality scorecard for executive reporting readiness.
WITH dq AS (
    SELECT 'Transactions with missing date key' AS metric, COUNT(*) AS exception_count
    FROM banking.fact_transactions t LEFT JOIN banking.dim_date d ON d.date_key = t.date_key WHERE d.date_key IS NULL
    UNION ALL
    SELECT 'Customers missing postal code', COUNT(*) FROM banking.dim_customers WHERE postal_code IS NULL
    UNION ALL
    SELECT 'Service SLA flag mismatches', COUNT(*) FROM banking.fact_service_requests WHERE (resolution_hours > sla_target_hours AND sla_breached_flag = FALSE) OR (resolution_hours <= sla_target_hours AND sla_breached_flag = TRUE)
    UNION ALL
    SELECT 'Accounts with invalid close date', COUNT(*) FROM banking.fact_accounts WHERE close_date IS NOT NULL AND close_date < open_date
)
SELECT
    metric,
    exception_count,
    CASE WHEN exception_count = 0 THEN 'Pass' WHEN exception_count <= 10 THEN 'Monitor' ELSE 'Investigate' END AS control_status
FROM dq
ORDER BY exception_count DESC;
