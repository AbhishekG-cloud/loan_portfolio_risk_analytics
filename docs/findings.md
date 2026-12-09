## Vintage Analysis — Data Feasibility and Limitations

### Objective

Evaluate whether the Lending Club dataset supports genuine cumulative vintage analysis based on Months on Book (MOB).

### Dataset Structure

The dataset contains one record per loan, with 39,717 loan-level observations. Each record contains an origination date (`issue_d`) and a final recorded loan outcome.

It does not contain repeated monthly performance observations for individual loans.

### Feasibility Assessment

| Requirement | Available | Assessment |
|---|---|---|
| Loan origination date | Yes | Available through `issue_d` |
| Origination cohort | Yes | Quarterly cohorts can be constructed |
| Monthly performance observations | No | Not supported |
| Monthly observation date | No | Not supported |
| Default event date | No | Default timing unavailable |
| Historical delinquency states | No | Roll-rate analysis unavailable |
| Months on Book | No | Cannot reliably calculate MOB at default |

### Conclusion

A genuine MOB-based cumulative vintage default curve cannot be constructed from the available dataset.

Although final loan outcomes are available, the dataset does not record when defaults occurred or how individual loans performed over successive observation periods.

Estimating default timing from the final loan status would introduce unsupported assumptions and could produce misleading results.

### Feasible Alternative Analyses

The project will use:

1. Origination-quarter default-rate comparison.
2. Vintage ranking based on observed completed-loan default rates.
3. Comparison of originated, completed and active loan volumes.
4. Cumulative observed default counts across origination quarters, clearly distinguished from MOB-based performance.

### Additional Data Required

A genuine cumulative vintage analysis would require monthly loan performance snapshots containing loan identifiers, observation dates, outstanding balances, delinquency states and default-event dates.

### Important Interpretation Limitation

Observed completed-loan default rates may be affected by differences in loan age and observation periods.

More recent vintages may contain a larger proportion of loans that have not yet reached a final outcome. Consequently, their observed default rates should not be interpreted as directly comparable estimates of eventual default risk.

**Final decision:** Retain quarterly origination vintage analysis and explicitly document the inability to construct genuine MOB-based vintage curves.
# Vintage Analysis

## 1. Objective

Vintage analysis evaluates the performance of loans originated during different periods.

The objective is to determine whether loans originated in different calendar quarters exhibit different observed default rates.

This analysis helps lenders understand portfolio composition, historical credit performance and potential differences between origination cohorts.

## 2. Cohort Construction

Loans were grouped according to their origination quarter using the `issue_d` column.

The original date representation is `%b-%y`.

Each loan was assigned a quarterly vintage identifier:

- Q1: January–March
- Q2: April–June
- Q3: July–September
- Q4: October–December

Example: `2009-Q1`.

The analysis uses the `loans_analytical` table.

## 3. Loan Outcome Classification

The documented Day 2 classification was retained.

| Outcome | Classification |
|---|---|
| Charged Off | Default |
| Default | Default |
| Fully Paid | Fully Paid |
| Current | Active |
| Other statuses | Other / Unresolved |

Active and unresolved loans were excluded from completed-loan default-rate calculations.

## 4. Default Rate Methodology

The observed default rate was calculated using completed loans only.

**Formula:**

Default Rate = Defaulted Loans / (Defaulted Loans + Fully Paid Loans) × 100

The denominator excludes active and unresolved loans.

This prevents loans without a completed outcome from being incorrectly treated as successful repayments or defaults.

The overall Day 2 portfolio baseline was:

- Defaulted loans: 5,627
- Fully paid loans: 32,950
- Completed loans: 38,577
- Completed-loan default rate: 14.59%

## 5. Vintage Performance Findings

Populate the following table using actual SQL execution results.

| Vintage | Total Loans | Completed Loans | Defaults | Default Rate |
|---|---:|---:|---:|---:|
| Populate from SQL | | | | |

### Interpretation

Compare each quarterly vintage against the overall completed-loan default-rate baseline of 14.59%.

Consider both default rate and completed-loan volume when interpreting differences.

A high observed default rate in a small cohort does not establish that its underlying default risk is higher.

## 6. Vintage Risk Ranking

Vintages were ranked using the SQL `DENSE_RANK()` window function.

Higher observed default rates received higher risk ranks.

Tied default rates received identical ranks.

Ranking is descriptive and does not establish statistical significance.

## 7. Cumulative Vintage Feasibility

A genuine Months on Book (MOB)-based cumulative vintage default curve cannot be constructed using the available dataset.

The dataset contains one loan-level record per loan and a final recorded loan outcome.

It does not provide:

- Repeated monthly performance observations.
- Monthly observation dates.
- Historical delinquency transitions.
- Reliable default-event dates.

Consequently, cumulative default behaviour by loan age cannot be established.

A cumulative count of observed defaults across origination quarters can be calculated, but this is not equivalent to an MOB-based vintage curve.

## 8. Dataset Limitations

### 8.1 Right-Censoring

Recent origination cohorts may contain more active loans because those loans have had less time to reach a final outcome.

Therefore, completed-loan default rates may not be directly comparable across vintages.

### 8.2 Historical Dataset

The dataset covers loans originated between June 2007 and December 2011.

Findings should not automatically be interpreted as representative of present-day lending conditions.

### 8.3 Missing Performance History

The absence of repeated monthly observations prevents genuine MOB-based vintage curves and monthly roll-rate analysis.

## 9. Conclusion

Quarterly origination vintage analysis is feasible using the available Lending Club dataset.

The analysis supports comparisons of observed completed-loan default rates, portfolio volumes and final loan outcomes across origination cohorts.

However, differences in loan age and observation periods must be considered before drawing conclusions about underlying credit risk.

No claims about cumulative defaults by loan age are made because the required historical performance observations are unavailable.