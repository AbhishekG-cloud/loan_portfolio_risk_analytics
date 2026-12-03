SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT id) AS unique_ids,
    COUNT(id) AS non_null_ids,
    COUNT(id) - COUNT(DISTINCT id) AS duplicate_records
FROM loans;

-------------------------------------------------------------------

SELECT
    id,
    COUNT(*) AS occurrences
FROM loans
GROUP BY id
HAVING COUNT(*) > 1;

--------------------------------------------------------------------

WITH distinct_records AS (
    SELECT DISTINCT *
    FROM loans
),
record_versions AS (
    SELECT
        id,
        COUNT(*) AS distinct_record_versions
    FROM distinct_records
    GROUP BY id
),
id_counts AS (
    SELECT
        id,
        COUNT(*) AS occurrences
    FROM loans
    GROUP BY id
)
SELECT
    i.id,
    i.occurrences,
    v.distinct_record_versions,
    CASE
        WHEN v.distinct_record_versions = 1
            THEN 'Exact Duplicate'
        ELSE 'Conflicting Records'
    END AS classification
FROM id_counts i
JOIN record_versions v USING (id)
WHERE i.occurrences > 1;

-------------------------------------------------
CREATE OR REPLACE TABLE loans_cleaned AS
SELECT *
FROM loans;

SELECT
    (SELECT COUNT(*) FROM loans) AS raw_records,
    (SELECT COUNT(*) FROM loans_cleaned) AS cleaned_records,
    (SELECT COUNT(DISTINCT id) FROM loans_cleaned) AS cleaned_unique_ids;
---------------------------------------------------
