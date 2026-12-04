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
