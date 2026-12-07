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