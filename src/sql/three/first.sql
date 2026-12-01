WITH 
  gdp_stats AS (
    SELECT 
      "country_name"
      , max(ppp)
    FROM gdp
    GROUP BY country_name
  )
SELECT 
  country_code 
  , c.country_name 
  , c.lending_type 
  , c.region       
  , c.income_level 
  , s.max
FROM countries AS c
LEFT JOIN gdp_stats AS s ON s.country_name = c.country_name
;
