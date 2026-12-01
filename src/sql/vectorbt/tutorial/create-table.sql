-- TRUNCATE TABLE IF EXISTS vectorbt_tutorial;

DROP TABLE IF EXISTS vectorbt_tutorial CASCADE;

CREATE TABLE vectorbt_tutorial (
  id SERIAL PRIMARY KEY,
  symbol trade_symbol NOT NULL,
  ts TIMESTAMPTZ NOT NULL,
  price_close FLOAT NOT NULL,
  order_buy BOOLEAN,
  order_sell BOOLEAN
);
