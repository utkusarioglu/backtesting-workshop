DROP PROCEDURE IF EXISTS vectorbt_tutorial__insert_array;

CREATE PROCEDURE vectorbt_tutorial__insert_array(
  arr vectorbt_tutorial__insert_array__input[]
) 
  LANGUAGE SQL
AS $$
  INSERT INTO 
    vectorbt_tutorial(symbol, ts, price_close, order_buy, order_sell)
  SELECT 
    a.*
  FROM 
    unnest(arr) AS a
  ;
$$
