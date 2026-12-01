-- * ANKI
SELECT
  p.proname
  , pg_catalog.pg_get_function_arguments(p.oid) as args
  , pg_catalog.pg_get_function_result(p.oid) as return_type
FROM pg_proc AS p
WHERE p.proname = 'insert_gdp_current_row';
