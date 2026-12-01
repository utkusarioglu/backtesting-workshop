-- * ANKI
DROP TABLE IF EXISTS gdp_current CASCADE;

CREATE TABLE gdp_current (
  id SERIAL
  , country country_domain
  , gdp_year gdp_year_domain
  , gdp_current gdp_current_domain
);
