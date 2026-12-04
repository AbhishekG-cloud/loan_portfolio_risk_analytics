SELECT
    loan_status,
    COUNT(*) AS loan_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(),
        2
    ) AS percentage
FROM loans
GROUP BY loan_status
ORDER BY loan_count DESC;

-------------------------------------------------

WITH classification AS (
    SELECT
        loan_status,
        CASE
            WHEN loan_status IN ('Charged Off', 'Default')
                THEN 'Default'
            WHEN loan_status = 'Fully Paid'
                THEN 'Fully Paid'
            WHEN loan_status = 'Current'
                THEN 'Active'
            ELSE 'Other / Unresolved'
        END AS outcome_category
    FROM loans_cleaned
)
SELECT
    outcome_category,
    COUNT(*) AS loan_count
FROM classification
GROUP BY outcome_category
ORDER BY outcome_category;

SELECT
    COUNT(*) FILTER (
        WHERE loan_status IN ('Charged Off', 'Default')
    ) AS default_count,

    COUNT(*) FILTER (
        WHERE loan_status = 'Fully Paid'
    ) AS fully_paid_count,

    COUNT(*) FILTER (
        WHERE loan_status = 'Current'
    ) AS active_count,

    COUNT(*) FILTER (
        WHERE loan_status NOT IN (
            'Charged Off', 'Default', 'Fully Paid', 'Current'
        )
        OR loan_status IS NULL
        OR TRIM(loan_status) = ''
    ) AS unresolved_count
FROM loans_cleaned;
---------------------------------------------------

CREATE OR REPLACE TABLE loans_analytical AS

SELECT
    *,
    CASE
        WHEN loan_status IN ('Charged Off', 'Default')
            THEN 'Default'
        WHEN loan_status = 'Fully Paid'
            THEN 'Fully Paid'
        WHEN loan_status = 'Current'
            THEN 'Active'
        ELSE 'Other / Unresolved'
    END AS outcome_category,

    CASE
        WHEN loan_status IN ('Charged Off', 'Default')
            THEN 1
        WHEN loan_status = 'Fully Paid'
            THEN 0
        ELSE NULL
    END AS default_flag

FROM loans_cleaned;

--------------------------------------------------------------

SELECT
    COUNT(*) FILTER (
        WHERE default_flag IS NOT NULL
    ) AS completed_loans,

    COUNT(*) FILTER (
        WHERE default_flag = 1
    ) AS default_count,

    COUNT(*) FILTER (
        WHERE default_flag = 0
    ) AS fully_paid_count,

    ROUND(
        100.0 * AVG(default_flag),
        2
    ) AS default_rate_percentage

FROM loans_analytical;




