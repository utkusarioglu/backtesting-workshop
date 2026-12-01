DROP DOMAIN IF EXISTS iso_2_code_domain CASCADE;
DROP FUNCTION IF EXISTS insert_countries CASCADE;
DROP TYPE IF EXISTS insert_countries_arguments CASCADE;
DROP TYPE IF EXISTS insert_countries_result CASCADE;
DROP TABLE IF EXISTS countries CASCADE;

CREATE DOMAIN country_code_domain AS VARCHAR(10);
COMMENT ON DOMAIN country_code_domain IS 'Usually 3 letter alias for a country';

CREATE DOMAIN iso_2_code_domain AS VARCHAR(10);
COMMENT ON DOMAIN iso_2_code_domain IS 'ISO 3166-1 alpha-3 country code';

CREATE DOMAIN lending_type_domain AS VARCHAR(20);
COMMENT ON DOMAIN lending_type_domain IS 'World Bank lending type';

CREATE DOMAIN region_domain AS VARCHAR(100);
COMMENT ON DOMAIN region_domain IS 'World Bank country region classification';

CREATE DOMAIN income_level_domain AS VARCHAR(4);
COMMENT ON DOMAIN income_level_domain IS 'World Bank income level classification';

CREATE DOMAIN capital_city_domain AS VARCHAR(50);

CREATE DOMAIN longitude_domain AS FLOAT;
CREATE DOMAIN latitude_domain AS FLOAT;

CREATE TABLE countries (
  "id" SERIAL PRIMARY KEY
  , "country_code" country_code_domain NOT NULL UNIQUE
  , "iso_2_code" iso_2_code_domain NOT NULL UNIQUE
  , "country_name" country_name_domain NOT NULL UNIQUE
  , "lending_type" lending_type_domain NOT NULL 
  , "region" region_domain NOT NULL
  , "income_level" income_level_domain NOT NULL
  , "capital_city" capital_city_domain NOT NULL
  , "longitude" longitude_domain 
  , "latitude" latitude_domain
);
COMMENT ON TABLE "countries" IS 
'Stores The World Bank''s list of high income countries';

CREATE TYPE insert_countries_arguments AS (
  "country_code" country_code_domain
  , "iso_2_code" iso_2_code_domain
  , "country_name" country_name_domain
  , "lending_type" lending_type_domain 
  , "region" region_domain 
  , "income_level" income_level_domain 
  , "capital_city" capital_city_domain
  , "longitude" longitude_domain 
  , "latitude" latitude_domain
);

CREATE TYPE insert_countries_result AS (
 "id" INTEGER
  , "country_code" country_code_domain
  , "iso_2_code" iso_2_code_domain
  , "country_name" country_name_domain
  , "lending_type" lending_type_domain 
  , "region" region_domain 
  , "income_level" income_level_domain 
  , "capital_city" capital_city_domain
  , "longitude" longitude_domain 
  , "latitude" latitude_domain
);

CREATE FUNCTION insert_countries(
  country_rows insert_countries_arguments[]
)
  RETURNS SETOF insert_countries_result
  LANGUAGE plpgsql
  AS $$
BEGIN
  RETURN QUERY
    INSERT INTO countries(
      "country_code"
      , "iso_2_code"
      , "country_name"
      , "lending_type"
      , "region"
      , "income_level"
      , "capital_city"
      , "longitude"
      , "latitude"
    )
    SELECT
      r."country_code"
      , r."iso_2_code"
      , r."country_name"
      , r."lending_type"
      , r."region"
      , r."income_level"
      , r."capital_city"
      , r."longitude"
      , r."latitude"
    FROM unnest(country_rows) AS r
    RETURNING
      "id"
      , "country_code"
      , "iso_2_code"
      , "country_name"
      , "lending_type"
      , "region"
      , "income_level"
      , "capital_city"
      , "longitude"
      , "latitude"
  ; 
END;
$$;
COMMENT ON FUNCTION insert_countries IS
'Handles bulk insertion of records of high-income countries';
