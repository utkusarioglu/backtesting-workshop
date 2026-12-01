WITH
  avg_value AS (
    SELECT
      country,
      avg(value) AS avg
    FROM
      gdp
    GROUP BY
      country
  )
SELECT 
  v.country,
  round(v.avg::NUMERIC, 2),
  a.above,
  b.below
FROM
  avg_value AS v
LEFT JOIN LATERAL (
  SELECT 
    jsonb_object_agg(
      a.year, 
      round(a.value::NUMERIC, 2)
    ) AS above
  FROM 
    gdp AS a
  WHERE 
    a.country = v.country 
    AND 
    a.value > v.avg
) AS a 
  ON true
LEFT JOIN LATERAL (
  SELECT 
    jsonb_object_agg(
      b.year, 
      round(b.value::NUMERIC, 2)
    ) AS below
  FROM 
    gdp AS b
  WHERE 
    b.country = v.country 
    AND 
    b.value < v.avg
) AS b 
  ON true
;
