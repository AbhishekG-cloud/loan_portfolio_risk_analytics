SELECT
    COUNT(*) AS total_raw_records,
    COUNT(DISTINCT id) AS unique_loan_ids,
    COUNT(*) - COUNT(id) AS missing_loan_ids
FROM loans;

-----------------------------------------------
SELECT
    COUNT(*) AS total_cleaned_records,
    COUNT(DISTINCT id) AS cleaned_unique_ids
FROM loans_cleaned;

-----------------------------------------------

SELECT
    id,
    COUNT(*) AS duplicate_count
FROM loans_cleaned
GROUP BY id
HAVING COUNT(*) > 1;
----------------------------------------------

SELECT
    COUNT(*) FILTER (
        WHERE id IS NULL
    ) AS missing_loan_ids,

    COUNT(*) FILTER (
        WHERE loan_status IS NULL
        OR TRIM(loan_status) = ''
    ) AS missing_loan_statuses

FROM loans;
----------------------------------------------


SELECT
    COUNT(*) FILTER (
        WHERE default_flag = 1
    ) AS default_count,

    COUNT(*) FILTER (
        WHERE default_flag = 0
    ) AS fully_paid_count,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Active'
    ) AS active_count,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Other / Unresolved'
    ) AS unresolved_count

FROM loans_analytical;

------------------------------------------------------

SELECT
    COUNT(*) FILTER (
        WHERE loan_amnt <= 0
        OR funded_amnt < 0
        OR installment < 0
        OR TRY_CAST(
            REPLACE(TRIM(int_rate), '%', '')
            AS DOUBLE
        ) < 0
        OR TRY_CAST(
            REPLACE(TRIM(int_rate), '%', '')
            AS DOUBLE
        ) IS NULL
    ) AS invalid_financial_records

FROM loans;

------------------------------------------------------

SELECT
    ROUND(
        100.0 * (SELECT COUNT(*) FROM loans_cleaned)
        / (SELECT COUNT(*) FROM loans),
        2
    ) AS records_retained_percentage,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE default_flag IS NOT NULL
        ) / COUNT(*),
        2
    ) AS completed_outcome_percentage,

    ROUND(
        100.0 * AVG(default_flag),
        2
    ) AS completed_loan_default_rate

FROM loans_analytical;
