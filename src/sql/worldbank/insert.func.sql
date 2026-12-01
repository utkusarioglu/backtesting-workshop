-- * ANKI
DROP FUNCTION insert_gdp_current_row CASCADE;
DROP TYPE insert_return_type CASCADE;
DROP TYPE insert_input_type CASCADE;

CREATE TYPE insert_return_type AS (
  id INTEGER
  , country country_domain
  , gdp_year gdp_year_domain
  , gdp_current gdp_current_domain
);

CREATE TYPE insert_input_type AS (
  country country_domain
  , gdp_year INTEGER
  , gdp_current gdp_current_domain
);

CREATE FUNCTION insert_gdp_current_row(row_data insert_input_type[])
  RETURNS SETOF insert_return_type
  LANGUAGE plpgsql
AS $$
BEGIN
  RAISE LOG 'Received length: %', array_length(row_data, 1);
  RETURN QUERY 
    INSERT INTO gdp_current (country, gdp_year, gdp_current)
    SELECT 
      r.country AS "country"
      , (r.gdp_year || '-01-01')::TIMESTAMP AS "gdp_year"
      , r.gdp_current AS "gdp_current"
    FROM unnest(row_data) AS r
    RETURNING
      "id"
      , "country"
      , "gdp_year"
      , "gdp_current"
    ;
END;
$$;
