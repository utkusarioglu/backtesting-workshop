-- DROP MATERIALIZED VIEW ext_countries CASCADE;

-- CREATE MATERIALIZED VIEW ext_countries AS
--   SELECT
--     row_number() OVER () as "id" 
--     , c.country_code
--     , g.country_name
--     -- ANKI
--     , EXTRACT(YEAR from g.year)::INTEGER AS "year"
--     , g.ppp
--     , c.income_level
--     , c.region
--     , c.lending_type
--   FROM gdp AS g
--   JOIN countries AS c
--     ON g.country_name = c.country_name
--   WHERE 
--     c.region != 'Aggregates'
--     -- ANKI
--     AND g.ppp != 'NaN'
-- ;

-- ANKI
-- SELECT DISTINCT ON (region)
--   id, country_code, country_name, ppp, income_level, region, lending_type
-- FROM ext_countries
-- ORDER BY region, ppp DESC

-- SELECT *
-- FROM (
--   SELECT
--     ROW_NUMBER() OVER (PARTITION BY region ORDER BY "ppp" DESC) AS ppp_max
--     , avg("ppp") OVER (PARTITION BY region) AS avg
--     , *
--   FROM ext_countries
-- )
-- WHERE 
--   ppp_max = 1
-- ;

-- ANKI
-- SELECT
--     region,
--     (ARRAY_AGG(id ORDER BY ppp DESC))[1:4] AS ppp_max_id,
--     (ARRAY_AGG(id ORDER BY ppp ASC))[1:4] AS ppp_min_id
-- FROM ext_countries
-- GROUP BY region;

-- ANKI
SELECT *
FROM (
  SELECT 
    c.*
    , ROW_NUMBER() OVER (PARTITION BY region ORDER BY ppp DESC) AS rn_max
    , ROW_NUMBER() OVER (PARTITION BY region ORDER BY ppp ASC) AS rn_min
  FROM ext_countries c
) ranked
WHERE 
  rn_max <= 4   -- top 10 ppp
  OR rn_min <= 4;   -- bottom 5 gdp

DROP VIEW IF EXISTS many_rows CASCADE;
CREATE VIEW many_rows AS
  WITH ranked AS (
    SELECT c.*,
      ROW_NUMBER() OVER (PARTITION BY region ORDER BY ppp DESC) AS rn_max,
      ROW_NUMBER() OVER (PARTITION BY region ORDER BY ppp ASC) AS rn_min
    FROM ext_countries c
  )
  SELECT
    region
    , ARRAY_AGG(id ORDER BY rn_max) FILTER (WHERE rn_max <= 2) AS max_ids
    , ARRAY_AGG(id ORDER BY rn_min)  FILTER (WHERE rn_min <= 2) AS min_ids
  FROM ranked
  GROUP BY region
;



\echo '--------------------------------------------------------------------------'

SELECT 
  t.region
  , c.*
FROM many_rows AS t
JOIN LATERAL UNNEST(t.max_ids) AS pid(max_id) ON TRUE
JOIN ext_countries c ON c.id = pid.max_id
ORDER BY t.region, c.ppp DESC
;

SELECT 
  t.region
  , c.*
FROM many_rows AS t
CROSS JOIN UNNEST(t.max_ids) AS pid(id)
JOIN ext_countries c ON c.id = pid.id
ORDER BY t.region, c.ppp DESC
;
