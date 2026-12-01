-- Find employees hired in the same month as each department's first hire
SELECT 
  d.department_name
  , e.name
  , e.hire_date
FROM departments d
JOIN LATERAL (
  SELECT 
    name
    , hire_date
  FROM employees e
  WHERE e.department_id = d.department_id
  AND EXTRACT(MONTH FROM e.hire_date) = EXTRACT(MONTH FROM (
    SELECT MIN(hire_date) 
    FROM employees 
    WHERE department_id = d.department_id
  ))
) e ON TRUE;

WITH 
  department_first_hire AS (
    SELECT 
      department_id
      , EXTRACT(MONTH FROM MIN(hire_date)) AS first_hire_month
    FROM employees
    GROUP BY department_id
  ),
  employee_hire_months AS (
    SELECT 
      e.department_id
      , d.department_name
      , e.name
      , e.hire_date
      , EXTRACT(MONTH FROM e.hire_date) AS hire_month
      , dfh.first_hire_month
      , CASE WHEN EXTRACT(MONTH FROM e.hire_date) = dfh.first_hire_month 
          THEN 1 ELSE 0 
          END AS is_first_month_hire
    FROM employees e
    JOIN departments d ON e.department_id = d.department_id
    JOIN department_first_hire dfh ON e.department_id = dfh.department_id
  )
SELECT 
  department_name
  , name
  , hire_date
FROM employee_hire_months
WHERE is_first_month_hire = 1
ORDER BY department_name;
