
WITH vintage AS (
    SELECT
        *,
        SPLIT_PART(issue_d, '-', 2) AS Origination_year,
        SPLIT_PART(issue_d, '-', 1) AS Origination_month
    FROM loans_analytical
),

quarter_data AS (
    SELECT
        *,
        CASE
            WHEN Origination_month IN ('Jan', 'Feb', 'Mar') THEN 'Q1'
            WHEN Origination_month IN ('Apr', 'May', 'Jun') THEN 'Q2'
            WHEN Origination_month IN ('Jul', 'Aug', 'Sep') THEN 'Q3'
            WHEN Origination_month IN ('Oct', 'Nov', 'Dec') THEN 'Q4'
            ELSE 'Unknown'
        END AS Origination_Quarter
    FROM vintage
)

SELECT
    Origination_year,
    Origination_Quarter,
    CONCAT(Origination_year, '-', Origination_Quarter) AS identifier,

    COUNT(*) AS loan_count,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Fully Paid'
    ) AS fully_paid_count,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Default'
    ) AS default_count,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Active'
    ) AS active_count,

    COUNT(*) FILTER (
        WHERE outcome_category = 'Other / Unresolved'
    ) AS unresolved_count

FROM quarter_data

GROUP BY
    Origination_year,
    Origination_Quarter

ORDER BY
    Origination_year,
    Origination_Quarter;



-- Task 2: Vintage default rate
-- Default rate = Defaults / Completed loans * 100

WITH vintage_counts AS (

    SELECT
        Origination_year,
        Origination_Quarter,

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
        Origination_year,
        Origination_Quarter
)

SELECT
    CONCAT(
        Origination_year,
        '-',
        Origination_Quarter
    ) AS vintage,

    total_loans,
    completed_loans,
    defaulted_loans,
    fully_paid_loans,

    ROUND(
        100.0 * defaulted_loans /
        NULLIF(completed_loans, 0),
        2
    ) AS default_rate,
    

FROM vintage_counts

ORDER BY
    Origination_year,
    Origination_Quarter;


WITH vintage_counts AS (

    SELECT
        Origination_year,
        Origination_Quarter,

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
        Origination_year,
        Origination_Quarter
),

rate_count AS (

    SELECT
        CONCAT(
            Origination_year,
            '-',
            Origination_Quarter
        ) AS vintage,

        Origination_year,
        Origination_Quarter,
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
),

ranked_vintages AS (

    SELECT
        *,
        DENSE_RANK() OVER (
            ORDER BY default_rate DESC
        ) AS vintage_rank

    FROM rate_count
)

SELECT
    vintage,
    total_loans,
    completed_loans,
    defaulted_loans,
    default_rate,
    vintage_rank

FROM ranked_vintages

ORDER BY vintage_rank, vintage;
