-- * ANKI
DROP DOMAIN IF EXISTS country_domain CASCADE;
DROP DOMAIN IF EXISTS gdp_year_domain CASCADE;
DROP DOMAIN IF EXISTS gdp_current_domain CASCADE;

CREATE DOMAIN country_domain AS 
  VARCHAR(100)
  CONSTRAINT country_name_length CHECK (length(VALUE) > 2)
;

CREATE DOMAIN gdp_year_domain AS TIMESTAMP;

CREATE DOMAIN gdp_current_domain AS FLOAT;
