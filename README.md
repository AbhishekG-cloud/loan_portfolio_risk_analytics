# Loan Portfolio Risk Analytics — SQL Project

A SQL-based credit risk analytics project using historical Lending Club loan data. The objective is to investigate loan portfolio performance, identify risk patterns, and derive business insights using analytical SQL.

## 1. Project Overview

This project focuses on analyzing historical loan-level data to understand:

- Loan portfolio composition.
- Borrower and loan characteristics.
- Credit-grade risk segmentation.
- Loan default and repayment outcomes.
- Origination vintage performance.
- Geographic distribution of credit risk.
- Portfolio-level trends and data quality.

The project uses DuckDB for analytical SQL queries and Python only for database execution and supporting tasks.

## 2. Technology Stack

| Technology | Purpose |
|---|---|
| SQL | Data analysis and transformation |
| DuckDB | Analytical database engine |
| Python | SQL execution and supporting tasks |
| Git / GitHub | Version control and project documentation |

## 3. Dataset

**Source:** Lending Club historical loan dataset from Kaggle.

| Attribute | Value |
|---|---|
| Original file | `loan.csv` |
| Raw records | 39,717 |
| Columns | 111 |
| Unique loan IDs | 39,717 |
| Dataset period | June 2007 – December 2011 |
| Database table | `loans` |

The dataset contains individual loan records with borrower characteristics, loan terms, interest rates, credit grades, funding information and loan outcomes.

## 4. Project Structure

```text
loan-portfolio-risk-analytics/
│
├── data/
│   └── loan.csv
│
├── docs/
│   └── data_dictionary.md
│
├── sql/
│   ├── 02_data_quality.sql
│   ├── 03_deduplication.sql
│   ├── 04_default_classification.sql
│   └── 05_data_quality_summary.sql
│
├── loan_portfolio.duckdb
├── run_sql.py
└── README.md
```

## 5. Data Quality & Cleaning

Data quality checks were performed before beginning portfolio analysis.

### Raw versus Cleaned Dataset

| Metric | Result |
|---|---:|
| Raw records | 39,717 |
| Unique loan IDs | 39,717 |
| Missing loan IDs | 0 |
| Missing loan statuses | 0 |
| Cleaned records | 39,717 |
| Duplicate IDs | 0 |

### Cleaning Methodology

1. Investigated missing values in important analytical columns.
2. Checked loan ID uniqueness.
3. Investigated exact and conflicting duplicate possibilities.
4. Examined invalid financial and categorical values.
5. Created a separate cleaned analytical table.
6. Preserved the original raw table.

All 39,717 records were retained because the dataset already contained unique loan IDs. Deduplication was therefore unnecessary.

No arbitrary deletion of outliers or financial records was performed.

### Loan Outcome Classification

Loan statuses were mapped into four analytical categories:

| Original status | Classification | Default flag |
|---|---|---:|
| Charged Off | Default | 1 |
| Default | Default | 1 |
| Fully Paid | Fully Paid | 0 |
| Current | Active | NULL |
| Other statuses | Other / Unresolved | NULL |

### Observed Loan Outcome Distribution

| Outcome | Loans | Portfolio share |
|---|---:|---:|
| Fully Paid | 32,950 | 82.96% |
| Charged Off | 5,627 | 14.17% |
| Current | 1,140 | 2.87% |
| Other / Unresolved | 0 | 0% |
| **Total** | **39,717** | **100%** |

### Completed-Loan Default Rate

The default rate is calculated using completed loan outcomes only.

\[
\text{Default Rate} =
\frac{\text{Defaulted Loans}}
{\text{Defaulted Loans}+\text{Fully Paid Loans}}
\times 100
\]

**Observed completed-loan default rate: 14.59%.**

Current loans are excluded from the denominator because their outcomes are not yet complete.

### Data Quality Limitations

- The dataset contains one loan-level status observation per record, not monthly delinquency histories.
- Genuine monthly roll-rate analysis is therefore not supported.
- Vintage analysis is feasible using the loan issuance date after consistent date parsing.
- The dataset covers historical loans from 2007–2011, so findings are not automatically representative of current lending markets.
- Financial validation findings should be interpreted using documented business rules rather than arbitrary outlier removal.

See [`docs/data_dictionary.md`](docs/data_dictionary.md) for detailed field definitions, cleaning methodology and analytical decisions.

## 6. Analytical Roadmap

The project is being developed in stages.

| Analysis | Objective |
|---|---|
| Data quality and cleaning | Establish reliable analytical data |
| Vintage analysis | Evaluate loan performance by origination cohort |
| Portfolio segmentation | Understand risk across grades, purposes and borrower segments |
| Geographic risk analysis | Identify high-risk geographic segments |
| Top-N risky segments | Identify segments with elevated default rates |
| Rolling default trend | Examine historical default patterns over time |

The final analysis will be based on the actual capabilities and limitations of the available dataset.

## 7. Execution

The project uses DuckDB for SQL execution.

Run the existing Python SQL runner from the project root:

```bash
python run_sql.py
```

Ensure that the DuckDB database and dataset are available in their configured project locations.

## 8. Key Analytical Principles

- Preserve original source data.
- Avoid unnecessary transformations.
- Distinguish defaulted, repaid and active loans.
- Use appropriate denominators for financial risk metrics.
- Validate SQL results before documenting findings.
- Do not claim analytical capabilities unsupported by the source data.

## 9. Current Project Status

**Day 1 — Dataset Acquisition and Database Setup:** Completed.

**Day 2 — Data Quality, Cleaning and Deduplication:** SQL analysis and outcome classification completed; final financial validation and documentation verification pending.

Further analytical modules will be developed in subsequent project stages.
## Vintage Analysis

### Objective

Vintage analysis examines the performance of loans originated during different periods.

For this project, loans are grouped into calendar-quarter origination cohorts using their issue dates.

The analysis evaluates whether observed completed-loan default rates differ across origination quarters.

### Methodology

**Cohort construction**

The `issue_d` column is used to derive origination years and quarters.

Each loan is assigned a vintage identifier, such as `2009-Q1`.

**Outcome classification**

The analysis uses the standardized `outcome_category` established during data preparation.

- Default: Charged Off and Default.
- Fully Paid: Successfully repaid.
- Active: Current loans.
- Other / Unresolved: Other recorded statuses.

**Default-rate calculation**

The completed-loan default rate is:

Default Rate = Defaults / (Defaults + Fully Paid) × 100

Active and unresolved loans are excluded from the denominator.

### SQL Concepts Used

- Date parsing and date extraction.
- Conditional aggregation.
- GROUP BY.
- Common Table Expressions (CTEs).
- NULLIF for division-by-zero protection.
- Window functions.
- DENSE_RANK for vintage ranking.
- Cumulative window aggregation.
- Data reconciliation and validation.

### Results

The overall completed-loan default-rate baseline established during Day 2 was 14.59%.

Quarterly vintage-level findings are documented in `docs/findings.md` and populated from actual SQL execution results.

### Important Limitations

The dataset contains one final loan-level outcome per record rather than repeated monthly performance observations.

Therefore:

- Genuine MOB-based cumulative default curves cannot be constructed.
- Monthly delinquency roll-rate analysis is unavailable.
- Default event timing cannot be reliably determined.
- Recent vintages may have more incomplete observation periods.

Vintage default-rate differences should therefore be interpreted cautiously, particularly when cohort sizes and loan ages differ.

### Conclusion

The analysis provides a descriptive comparison of historical loan performance across origination quarters.

It demonstrates the use of SQL-based cohort construction, conditional aggregation, window functions and analytical validation without making unsupported assumptions about loan performance over time.