DROP DOMAIN IF EXISTS trade_symbol CASCADE;
DROP TYPE IF EXISTS vectorbt_tutorial__insert_array__input CASCADE;


CREATE DOMAIN trade_symbol AS 
  VARCHAR(20)
  CONSTRAINT has_dash CHECK(VALUE ~ '-')
;

CREATE TYPE vectorbt_tutorial__insert_array__input AS (
  symbol trade_symbol,
  ts TIMESTAMPTZ,
  price_close FLOAT,
  order_buy BOOLEAN,
  order_sell BOOLEAN
);
