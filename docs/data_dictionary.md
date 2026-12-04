# Data Dictionary — Loan Portfolio Risk Analytics

## 1. Dataset Overview

| Attribute | Details |
|---|---|
| Dataset | Lending Club Loan Data |
| Source | Kaggle — Lending Club |
| Original file | `loan.csv` |
| Database | DuckDB |
| Raw table | `loans` |
| Cleaned table | `loans_cleaned` |
| Analytical table | `loans_analytical` |
| Original records | 39,717 |
| Columns | 111 |
| Unique loan IDs | 39,717 |
| Dataset period | June 2007 – December 2011 |
| Issue date format | `%b-%y` |

The dataset contains historical Lending Club loan-level records. Each record represents an individual loan rather than a monthly observation of a loan.

## 2. Important Analytical Columns

| Column | Description | Analytical Purpose |
|---|---|---|
| `id` | Unique loan identifier | Loan-level identification |
| `issue_d` | Loan issuance date | Vintage and origination analysis |
| `loan_status` | Reported loan outcome/status | Default and repayment classification |
| `loan_amnt` | Requested loan amount | Loan exposure analysis |
| `funded_amnt` | Amount funded by investors | Funding analysis |
| `funded_amnt_inv` | Amount funded by investors, excluding Lending Club portion | Investor exposure analysis |
| `term` | Loan duration | Tenure segmentation |
| `int_rate` | Loan interest rate | Pricing and risk analysis |
| `installment` | Monthly payment amount | Repayment burden analysis |
| `grade` | Lending Club assigned loan grade | Credit-risk segmentation |
| `sub_grade` | More granular loan grade | Detailed credit-risk segmentation |
| `purpose` | Loan purpose | Portfolio segmentation |
| `addr_state` | Borrower state | Geographic risk analysis |
| `annual_inc` | Borrower annual income | Borrower profile analysis |
| `dti` | Debt-to-income ratio | Borrower leverage analysis |
| `emp_length` | Employment length | Borrower profile analysis |

The original dataset contains 111 columns. This dictionary documents the principal analytical fields rather than reproducing every source column.

## 3. Database Tables

### 3.1 `loans` — Raw Dataset

Contains the original imported dataset.

- 39,717 records.
- 111 columns.
- Original source values preserved.
- No records intentionally deleted or modified.

This table acts as the source of truth for subsequent transformations.

### 3.2 `loans_cleaned` — Cleaned Analytical Dataset

Created as a separate table from `loans`.

Cleaning methodology:

1. Investigated missing values in critical analytical columns.
2. Investigated loan ID uniqueness.
3. Examined exact and conflicting duplicate possibilities.
4. Investigated invalid financial and categorical values.
5. Preserved the raw dataset.

Duplicate investigation found 39,717 unique loan IDs across 39,717 records. Therefore, no deduplication was necessary.

All 39,717 records were retained.

### 3.3 `loans_analytical` — Outcome Classification Dataset

Created from `loans_cleaned`.

Preserves the original columns and introduces two additional analytical columns.

| Column | Type | Description |
|---|---|---|
| `outcome_category` | VARCHAR | Standardized loan outcome classification |
| `default_flag` | INTEGER | Binary indicator for completed loan outcomes |

#### Outcome classification methodology

| Original loan status | Outcome category | Default flag |
|---|---|---:|
| Charged Off | Default | 1 |
| Default | Default | 1 |
| Fully Paid | Fully Paid | 0 |
| Current | Active | NULL |
| Other statuses | Other / Unresolved | NULL |

Business reasoning:

- Charged Off and Default represent default outcomes.
- Fully Paid represents successful repayment.
- Current represents an active loan without a completed outcome.
- Other or unexpected statuses remain unresolved until investigated.

Active loans are never treated as successfully repaid.

## 4. Data Quality Findings

### 4.1 Record Integrity

| Metric | Result |
|---|---:|
| Raw records | 39,717 |
| Unique loan IDs | 39,717 |
| Missing loan IDs | 0 |
| Cleaned records | 39,717 |
| Cleaned unique IDs | 39,717 |
| Duplicate IDs | 0 |
| Missing loan statuses | 0 |

### 4.2 Loan Outcome Distribution

| Outcome | Records | Percentage of portfolio |
|---|---:|---:|
| Fully Paid | 32,950 | 82.96% |
| Charged Off | 5,627 | 14.17% |
| Current | 1,140 | 2.87% |
| Other / Unresolved | 0 | 0% |
| Total | 39,717 | 100% |

### 4.3 Completed-Loan Default Rate

The default rate uses only loans with completed outcomes.

Formula:

Default Rate = Defaulted Loans / (Defaulted Loans + Fully Paid Loans) × 100

Using the observed data:

- Defaulted loans: 5,627
- Fully paid loans: 32,950
- Completed loans: 38,577

**Completed-loan default rate: 14.59%**

Active loans are excluded from the denominator.

### 4.4 Financial Validation

Financial validation investigates:

- Non-positive loan amounts.
- Negative funded amounts.
- Negative installments.
- Negative or unparseable interest rates.
- Unusual installment and loan amount distributions.
- Differences between loan amount and funded amount.

Unusual financial values are flagged for investigation rather than automatically deleted.

The final invalid financial record count must be populated after successful execution of the financial validation query.

## 5. Cleaning Methodology

The project follows a non-destructive cleaning approach.

1. Preserve the original imported dataset.
2. Investigate missing values and invalid records.
3. Identify repeated loan IDs.
4. Distinguish exact duplicates from conflicting records.
5. Apply deduplication only when justified by evidence.
6. Create separate cleaned and analytical tables.
7. Validate record counts and loan ID uniqueness after transformation.

No arbitrary record removal is performed.

## 6. Data Quality Limitations

### 6.1 Monthly Roll-Rate Analysis

The dataset contains one loan-level status observation per record rather than a time-indexed sequence of delinquency states.

A genuine monthly roll-rate matrix requires transitions between delinquency states across multiple observation periods.

Therefore, genuine monthly roll-rate analysis cannot be performed using this dataset alone.

### 6.2 Vintage Analysis

Vintage analysis is feasible using `issue_d` as the origination date.

The original date representation is `%b-%y` and must be consistently parsed before calculating origination quarters.

### 6.3 Historical Nature of Data

The dataset covers historical loans issued between 2007 and 2011.

Its findings should not automatically be interpreted as representative of current lending conditions.

### 6.4 Financial Data Interpretation

Loan amount, funded amount, investor-funded amount and installment represent different financial concepts.

Differences between these fields are not automatically data errors.

## 7. Data Quality Principles

The project follows these principles:

- Preserve source data.
- Never delete records without a documented reason.
- Separate active and completed outcomes.
- Use transparent classification rules.
- Validate analytical tables after transformation.
- Document limitations that affect downstream analysis.
