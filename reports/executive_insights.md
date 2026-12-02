# Executive Insights

Results from the reporting views after a clean build. All data is synthetic, so these findings show what the reporting layer surfaces, not facts about real banks. Branch targets cover 2024–2025; all other measures cover 2023–2025 unless stated.

## Headline findings

### 1. Branch targets look miscalibrated

- In December 2025, all 226 branches missed their deposit, loan-origination and new-account targets.
- Across 2024–2025, the median branch reached 9% of its deposit target, 3% of its new-account target and 0% of its origination target.
- 55 branches (24%) missed their service SLA target in December 2025.
- A gap this uniform points to how the targets were set, not to 226 failing branches. Targets should be reviewed before branches are ranked against them.

Source: `mart.v_branch_target_attainment` (Case 03).

### 2. Most fraud alerts are false positives

| Alert type | Alerts | Confirmed | False positives | Confirmation rate | Estimated loss |
|---|---:|---:|---:|---:|---:|
| Velocity Spike | 419 | 73 | 346 | 17.4% | $27.2K |
| Card Not Present | 398 | 59 | 339 | 14.8% | $20.9K |
| Geo Mismatch | 275 | 38 | 237 | 13.8% | $13.7K |
| Unusual Amount | 318 | 52 | 266 | 16.4% | $13.7K |
| High Risk Merchant | 255 | 42 | 213 | 16.5% | $10.8K |
| Known Compromise | 135 | 13 | 122 | 9.6% | $4.6K |
| **Total** | **1,800** | **277** | **1,523** | **15.4%** | **$90.8K** |

Velocity Spike carries both the most confirmed loss and the most false positives, so it is the first rule to tune. Known Compromise has the lowest confirmation rate.

Source: `mart.v_fraud_operations` (Case 07).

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
- Service SLA breach flags are recalculated from `resolution_hours > sla_target_hours`, leaving zero flag mismatches.
- Eight customers have no postal code; this is monitored as a Review item, not treated as a critical failure.

## Recommended actions

1. Recalibrate branch targets and risk segments first, because both currently flag problems that come from how they are defined.
2. Tune the Velocity Spike fraud rule to cut false positives while keeping confirmed-fraud capture.
3. Add SLA monitoring for routine Mobile App and Online Banking requests.
4. Use `mart.mv_high_risk_customer_snapshot` for manual risk review queues once the segments are recalibrated.
