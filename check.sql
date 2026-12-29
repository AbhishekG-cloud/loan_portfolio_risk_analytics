SELECT
    column_name,
    data_type,
    ordinal_position
FROM information_schema.columns
WHERE table_name = 'main'
  AND (
      LOWER(column_name) LIKE '%date%'
      OR LOWER(column_name) LIKE '%_d'
      OR LOWER(column_name) LIKE '%_dt'
  )
ORDER BY ordinal_position;