# Executive Insights

Results from the reporting views after a clean build. All data is synthetic, so these findings show what the reporting layer surfaces, not facts about real banks. Branch targets cover 2024–2025; all other measures cover 2023–2025 unless stated.

## Headline findings

### 1. Branch targets look miscalibrated

- In December 2025, all 226 branches missed their deposit, loan-origination and new-account targets.
- Across 2024–2025, the median branch reached 9% of its deposit target, 3% of its new-account target and 0% of its origination target.
- 55 branches (24%) missed their service SLA target in December 2025.
- A gap this uniform points to how the targets were set, not to 226 failing branches. Targets should be reviewed before branches are ranked against them.

Source: `mart.v_branch_target_attainment` (Case 03).

### 2. The fraud flag and the resolution status disagree

Each alert records its outcome twice, in `confirmed_fraud_flag` and in `resolution_status`, and the two fields don't always agree. The reporting view shows both side by side and keeps the source values; neither field overwrites the other.

| Alert type | Alerts | Fraud flag = 1 | Fraud-flag rate | Closed – Confirmed Fraud | Closed – False Positive | Not closed | Closed-confirmed with flag = 0 | Estimated loss |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Velocity Spike | 419 | 73 | 17.4% | 66 | 199 | 154 | 30 | $27.2K |
| Card Not Present | 398 | 59 | 14.8% | 89 | 183 | 126 | 46 | $20.9K |
| Geo Mismatch | 275 | 38 | 13.8% | 49 | 137 | 89 | 28 | $13.7K |
| Unusual Amount | 318 | 52 | 16.4% | 53 | 155 | 110 | 31 | $13.6K |
| High Risk Merchant | 255 | 42 | 16.5% | 45 | 123 | 87 | 27 | $10.8K |
| Known Compromise | 135 | 13 | 9.6% | 23 | 62 | 50 | 18 | $4.6K |
| **Total** | **1,800** | **277** | **15.4%** | **325** | **859** | **616** | **180** | **$90.8K** |

- **Two rates, not one.** The fraud-flag rate is 277 of 1,800 (15.4%). The closed-confirmed status rate is 325 of 1,800 (18.1%).
- **False positives are fewer than the flag implies.** Only 859 alerts are explicitly closed as false positives. The other 664 alerts with flag = 0 are either not closed yet (484: Under Review, Customer Contacted or Account Frozen) or closed as confirmed fraud (180).
- **Consistency exception: 180 alerts.** These are closed as confirmed fraud but carry flag = 0 and $0 estimated loss. Estimated loss is positive only when the flag is 1, so either the status is wrong or the flag and loss weren't updated at closure. If they are confirmed fraud, reported losses may be understated, although confirmed fraud doesn't always produce a financial loss. Both the status and the loss amounts need validation with the source system. They're reported as an unresolved exception (`fraud_closed_confirmed_without_fraud_flag`).
- **Needs a documented interpretation: 132 alerts.** These carry flag = 1 but are still in Customer Contacted (60) or Account Frozen (72) status. They may be confirmed fraud awaiting closure, so they're monitored, not reclassified (`fraud_flag_on_alerts_not_closed`).
- **The fields rank alert types differently.** By flag, Velocity Spike leads (73 alerts, $27.2K estimated loss). By status, Card Not Present leads (89 closed as confirmed, 22.4%). The choice of which rule to tune first should wait until the fields are reconciled.

Source: `mart.v_fraud_operations` (Case 07) and the fraud checks in `sql/04_data_quality_tests.sql`.

### 3. Risk segments don't rank-order delinquency

| Risk segment | Loan payments | 30+ days late |
|---|---:|---:|
| Low | 11,349 | 5.8% |
| Medium | 9,289 | 5.2% |
| High | 6,430 | 5.4% |
| New/Thin File | 2,178 | 7.5% |
| **All payments** | **29,246** | **5.7%** |

"High" risk customers are no more delinquent than "Low" ones, so the segmentation needs recalibration before it drives review queues. New and thin-file customers have the highest 30+ day rate, about 1.3 times the average.

Source: `mart.v_loan_delinquency` (Case 06).

### 4. One in three service requests breaches SLA

- Overall breach rate: 32.9% of 6,500 requests.
- By priority: Urgent 29.2%, High 31.8%, Low 33.0%, Medium 33.6%.
- Worst combination: Mobile App, Medium priority, 36.1% (696 requests). Best: Phone, Urgent, 22.6% (62 requests).

Urgent work gets triaged; routine digital requests wait longest.

Source: `mart.v_service_sla` (Case 09).

## Portfolio snapshot (December 2025)

- Total ending balance: **$361.38M**; monthly fees **$95.50K**; monthly interest **$1.71M**.
- 1,338 of 6,923 customers with balances (19.3%) hold 80% of total balances (Case 12).

| Institution | Ending balance |
|---|---:|
| RBC | $74.35M |
| TD | $70.11M |
| CIBC | $62.87M |
| BMO | $61.54M |
| BNS | $61.06M |
| NBC | $31.45M |

## Credit risk signals

- 11.2% of loan payments were paid at least one day late; 5.7% were more than 30 days late.
- 14.2% of card statements show days past due above zero.
- 50.1% of card statements show utilization above 80%.

## Data-quality notes

- 22 of 22 tables reconcile to their source row counts, and 9 of 9 assertion checks pass.
- Three transactions are dated outside the 2023–2025 calendar (November 2021, March 2022 and January 2026). They are kept, `dim_date` is extended for them, and a Review check flags them for confirmation with the source system.
- 180 fraud alerts are closed as confirmed fraud but carry fraud flag = 0. Source values are kept, and a Review check reports them as an unresolved consistency exception; a Monitor check tracks 132 flag-positive alerts that aren't closed yet.
- Service SLA breach flags are recalculated from `resolution_hours > sla_target_hours`, leaving zero flag mismatches.
- Eight customers have no postal code; this is monitored as a Review item, not treated as a critical failure.

## Recommended actions

1. Recalibrate branch targets and risk segments first, because both currently flag problems that come from how they are defined.
2. Reconcile the fraud flag with resolution status, starting with the 180 conflicting alerts, before choosing which alert rule to tune.
3. Add SLA monitoring for routine Mobile App and Online Banking requests.
4. Use `mart.mv_high_risk_customer_snapshot` for manual risk review queues once the segments are recalibrated.
