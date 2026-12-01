-- * ANKI
DROP TRIGGER IF EXISTS insert_gdp_log ON gdp; 
DROP FUNCTION IF EXISTS insert_gdp_log_trigger;
DROP FUNCTION IF EXISTS insert_gdp CASCADE;
DROP TYPE IF EXISTS insert_gdp_arguments CASCADE;
DROP TYPE IF EXISTS insert_gdp_result CASCADE;
DROP TABLE IF EXISTS gdp CASCADE;
DROP INDEX IF EXISTS gdp_country_year CASCADE;
DROP INDEX IF EXISTS gdp_year CASCADE;
DROP DOMAIN IF EXISTS year_domain CASCADE;
DROP DOMAIN IF EXISTS ppp_domain CASCADE;

---------------------


CREATE DOMAIN country_name_domain AS VARCHAR(100);
COMMENT ON DOMAIN country_name_domain IS 'Colloquial name of the country';
CREATE DOMAIN year_domain AS TIMESTAMP;
CREATE DOMAIN year_input_domain AS INTEGER;
CREATE DOMAIN ppp_domain AS FLOAT;

CREATE TABLE gdp (
  "id" SERIAL PRIMARY KEY
  , "country_name" country_name_domain NOT NULL
  , "year" year_domain NOT NULL
  , "ppp" ppp_domain NOT NULL
  , CONSTRAINT gdp_unique_country_code_year UNIQUE ("country_name", "year")
);
--* ANKI
COMMENT ON TABLE gdp IS 
'GDP PPP data for all countries
The data is produced by the World Bank';

CREATE INDEX gdp_year ON gdp("year");

CREATE TYPE insert_gdp_arguments AS (
  "country_name" country_name_domain 
  , "year" year_input_domain 
  , "ppp" ppp_domain 
);

CREATE TYPE insert_gdp_result AS (
  "id" INTEGER
  , "country_name" country_name_domain
  , "year" year_domain 
  , "ppp" ppp_domain 
);

CREATE OR REPLACE FUNCTION insert_gdp(ppp_rows insert_gdp_arguments[])
  RETURNS SETOF insert_gdp_result
  LANGUAGE plpgsql
  AS $$
BEGIN
  RETURN QUERY 
    INSERT INTO gdp ("country_name", "year", "ppp")
    SELECT
      r."country_name" AS "country_name"
      , (r."year" || '-01-01')::TIMESTAMP AS "year"
      , r."ppp" AS "ppp"
    FROM unnest(ppp_rows) AS r
    RETURNING
      "id"
      , "country_name"
      , "year"
      , "ppp"
  ;
END;
$$;


-- * ANKI
CREATE OR REPLACE FUNCTION insert_gdp_log_trigger()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  AS $$
BEGIN
  RAISE LOG 'Inserting % % %', NEW.country_name, NEW.year, NEW.ppp;
  RETURN NEW;
END;
$$;

-- * ANKI
-- CREATE TRIGGER insert_gdp_log
-- BEFORE INSERT OR UPDATE
-- ON gdp
-- FOR EACH ROW
-- EXECUTE FUNCTION insert_gdp_log_trigger();
