--main

SELECT COUNT(issue_d) as total_records,
       COUNT(DISTINCT issue_d) as unique_loans,
       SELECT COUNT(*) from  main GROUP BY issue_d HAVING COUNT(*) >1 as duplicates,
       
from main





