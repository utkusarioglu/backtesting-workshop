-- Get top 2 highest paid employees per department
SELECT 
  d.department_name
  , emp.name
  , emp.salary
FROM departments d
JOIN LATERAL (
  SELECT 
    name
    , salary
  FROM employees e
  WHERE e.department_id = d.department_id
  ORDER BY salary DESC
  LIMIT 2
) emp ON TRUE
ORDER BY 
  d.department_name
  , emp.salary DESC
;

WITH 
  ranked_employees AS (
    SELECT 
      d.department_name
      , e.name
      , e.salary
      , ROW_NUMBER() OVER (
        PARTITION BY e.department_id 
        ORDER BY e.salary DESC
      ) AS salary_rank
    FROM employees e
    JOIN departments d ON e.department_id = d.department_id
  )
SELECT 
  department_name
  , name
  , salary
FROM ranked_employees
WHERE salary_rank <= 2
ORDER BY department_name, salary DESC;
