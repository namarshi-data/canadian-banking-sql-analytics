# When Fraud Reports Disagree: Reconciling Conflicting Outcomes

*Portfolio case study using synthetic banking data*  
Namarshi Palit · Data Analyst · December 2026

> **180** of 325 alerts closed as confirmed fraud (55%) carried a fraud flag of 0

[Download the one-page PDF](case_study.pdf) · [Back to the project](../README.md)

## Business problem

A fraud operations manager needs dependable reporting to decide which detection rules warrant investigation. But what happens when an alert’s resolution status says “confirmed fraud” while its fraud flag says otherwise? Treating every unflagged alert as a false positive could distort reporting and prompt premature rule changes.

## My approach

Within a PostgreSQL banking warehouse, I compared the fraud flag and resolution status across 1,800 alerts, rather than assuming they represented the same outcome. I separated explicitly closed false positives from other unflagged alerts and examined records where the fields disagreed.

## Data checks

All 22 tables reconcile to source and the 9 existing assertions pass. Separate consistency checks flag 180 exceptions for review and 132 flagged, non-closed alerts to monitor.

## What I found

<img src="images/case_study_chart.png" width="620" alt="Bar chart of 1,800 fraud alerts by resolution status, split by fraud flag. Of 325 alerts closed as confirmed fraud, 145 have the flag and 180 do not." />

- 277 alerts (15.4%) carried a positive fraud flag, but 325 (18.1%) had a closed-confirmed-fraud status.
- Only 859 of the 1,523 unflagged alerts were closed as false positives; 484 had non-closed statuses.
- 132 flag-positive alerts had non-closed statuses (Customer Contacted or Account Frozen); these need monitoring, not automatic reclassification.
- By fraud flag, Velocity Spike ranked highest (73 alerts); by status, Card Not Present did (89).

## Recommended action

Reconcile the conflicting records with the data owner before recommending rule changes. Report both measures with explicit definitions until the authoritative outcome and status transitions are established.

Maintain a consistency check for the 180 conflicting records and a separate monitoring check for flagged alerts with non-closed statuses.

**How I’d measure it:** track unresolved conflicts, their age and whether they recur after correction.

## Business value demonstrated

The analysis exposed a reporting assumption that could misdirect fraud-rule review. It demonstrates SQL investigation, metric definition and exception management, not a measured reduction in fraud losses.

## Limitations

The data is synthetic, so the 180 conflicts demonstrate the method, not a real bank’s error rate. Deciding which field is authoritative requires the data owner.
