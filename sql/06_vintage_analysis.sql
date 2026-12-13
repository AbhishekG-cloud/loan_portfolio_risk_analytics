-- ============================================================
-- DAY 3: VINTAGE ANALYSIS
-- ============================================================

-- TASK 1: ORIGINATION COHORT CONSTRUCTION

CREATE OR REPLACE TEMP VIEW quarter_data AS

WITH parsed_dates AS (
    SELECT
        *,
        TRY_STRPTIME(issue_d, '%b-%y') AS issue_date
    FROM loans_analytical
),

vintage_data AS (
    SELECT
        *,
        EXTRACT(YEAR FROM issue_date) AS origination_year,
        EXTRACT(QUARTER FROM issue_date) AS origination_quarter
    FROM parsed_dates
    WHERE issue_date IS NOT NULL
)

SELECT *
FROM vintage_data;


-- TASK 2: VINTAGE LOAN DISTRIBUTION

SELECT
    CONCAT(
        CAST(origination_year AS VARCHAR),
        '-Q',
        CAST(origination_quarter AS VARCHAR)
    ) AS vintage,

    COUNT(*) AS total_loans,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Fully Paid'
    ) AS fully_paid_loans,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Default'
    ) AS defaulted_loans,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Active'
    ) AS active_loans,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Other / Unresolved'
    ) AS unresolved_loans

FROM quarter_data

GROUP BY
    origination_year,
    origination_quarter

ORDER BY
    origination_year,
    origination_quarter;


-- TASK 3: VINTAGE DEFAULT RATE

WITH vintage_counts AS (

    SELECT
        origination_year,
        origination_quarter,

        COUNT(*) AS total_loans,

        COUNT(*) FILTER (
            WHERE outcome_category IN ('Default', 'Fully Paid')
        ) AS completed_loans,

        COUNT(*) FILTER (
            WHERE outcome_category = 'Default'
        ) AS defaulted_loans,

        COUNT(*) FILTER (
            WHERE outcome_category = 'Fully Paid'
        ) AS fully_paid_loans

    FROM quarter_data

    GROUP BY
        origination_year,
        origination_quarter
)

SELECT
    CONCAT(
        origination_year,
        '-Q',
        origination_quarter
    ) AS vintage,

    total_loans,
    completed_loans,
    defaulted_loans,
    fully_paid_loans,

    ROUND(
        100.0 * defaulted_loans /
        NULLIF(completed_loans, 0),
        2
    ) AS default_rate

FROM vintage_counts

ORDER BY
    origination_year,
    origination_quarter;


-- TASK 4: VINTAGE RISK RANKING

WITH vintage_counts AS (

    SELECT
        origination_year,
        origination_quarter,

        COUNT(*) AS total_loans,

        COUNT(*) FILTER (
            WHERE outcome_category IN ('Default', 'Fully Paid')
        ) AS completed_loans,

        COUNT(*) FILTER (
            WHERE outcome_category = 'Default'
        ) AS defaulted_loans

    FROM quarter_data

    GROUP BY
        origination_year,
        origination_quarter
),

rate_count AS (

    SELECT
        *,
        ROUND(
            100.0 * defaulted_loans /
            NULLIF(completed_loans, 0),
            2
        ) AS default_rate

    FROM vintage_counts
),

ranked_vintages AS (

    SELECT
        *,
        DENSE_RANK() OVER (
            ORDER BY default_rate DESC NULLS LAST
        ) AS vintage_rank

    FROM rate_count
)

SELECT
    CONCAT(
        origination_year,
        '-Q',
        origination_quarter
    ) AS vintage,

    total_loans,
    completed_loans,
    defaulted_loans,
    default_rate,
    vintage_rank

FROM ranked_vintages

ORDER BY
    vintage_rank,
    origination_year,
    origination_quarter;


-- TASK 5: CUMULATIVE OBSERVED DEFAULTS

WITH quarterly_defaults AS (

    SELECT
        origination_year,
        origination_quarter,

        COUNT(*) FILTER (
            WHERE outcome_category = 'Default'
        ) AS defaulted_loans

    FROM quarter_data

    GROUP BY
        origination_year,
        origination_quarter
)

SELECT
    CONCAT(
        origination_year,
        '-Q',
        origination_quarter
    ) AS vintage,

    defaulted_loans,

    SUM(defaulted_loans) OVER (
        ORDER BY
            origination_year,
            origination_quarter
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_observed_defaults

FROM quarterly_defaults

ORDER BY
    origination_year,
    origination_quarter;


-- ============================================================
-- DATA QUALITY CHECKS
-- ============================================================

-- TASK 6: ISSUE DATE VALIDITY

SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE TRY_STRPTIME(issue_d, '%b-%y') IS NOT NULL
    ) AS valid_issue_dates,

    COUNT(*) FILTER (
        WHERE TRY_STRPTIME(issue_d, '%b-%y') IS NULL
    ) AS invalid_issue_dates

FROM loans_analytical;


-- TASK 7: OUTCOME RECONCILIATION

SELECT
    COUNT(*) FILTER (
        WHERE outcome_category = 'Fully Paid'
    ) AS fully_paid,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Default'
    ) AS defaulted,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Active'
    ) AS active,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Other / Unresolved'
    ) AS unresolved,

    COUNT(*) AS total_records

FROM loans_analytical;


-- TASK 8: COMPLETED LOAN CONSISTENCY

SELECT
    COUNT(*) FILTER (
        WHERE outcome_category IN ('Default', 'Fully Paid')
    ) AS completed_loans,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Default'
          AND default_flag <> 1
    ) +
    COUNT(*) FILTER (
        WHERE outcome_category = 'Fully Paid'
          AND default_flag <> 0
    ) AS inconsistent_records

FROM loans_analytical;


-- TASK 9: DEFAULT RATE INTEGRITY

WITH rates AS (

    SELECT
        origination_year,
        origination_quarter,

        COUNT(*) FILTER (
            WHERE outcome_category = 'Default'
        ) AS defaults,

        COUNT(*) FILTER (
            WHERE outcome_category IN ('Default', 'Fully Paid')
        ) AS completed

    FROM quarter_data

    GROUP BY
        origination_year,
        origination_quarter
)

SELECT
    *,

    ROUND(
        100.0 * defaults / NULLIF(completed, 0),
        2
    ) AS default_rate

FROM rates

WHERE
    defaults > completed
    OR defaults < 0
    OR completed < 0
    OR (
        completed > 0
        AND 100.0 * defaults / completed > 100
    );

