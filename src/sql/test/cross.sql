--   postgres=# \i /sql/test/cross.sql
-- psql:/sql/test/cross.sql:10: ERROR:  aggregate function calls cannot contain window function calls
-- LINE 3:     'avg', avg(value) OVER (country),
  -- this doesnt work
  -- jsonb_object_agg(country, jsonb_build_object(
  --   'avg', avg(value) OVER (country),
  --   'max', max(value) OVER (country)
  -- ))

DROP VIEW country_stats CASCADE;
CREATE VIEW country_stats AS
  WITH 
    country_stats AS (
      SELECT
        country,
        avg(value) AS avg_value,
        max(value) AS max_value,
        min(value) AS min_value,
        stddev_samp(value) AS stddev_value,
        min(year) AS start_year,
        max(year) AS end_year
      FROM
        gdp
      GROUP BY
        country
    )
  SELECT
    jsonb_object_agg(
      s.country,
      jsonb_build_object(
        'avg_value', round(s.avg_value::NUMERIC, 2),
        'max_value', round(s.max_value::NUMERIC, 2),
        'min_value', round(s.min_value::NUMERIC, 2),
        'stddev_samp', round(s.stddev_value::NUMERIC, 2),
        'start_year', s.start_year::INTEGER,
        'end_year', s.end_year::INTEGER
      )
    )
  FROM
    country_stats AS s
;

\copy (SELECT * FROM country_stats) TO '/sql/artifacts/country-stats.json'
