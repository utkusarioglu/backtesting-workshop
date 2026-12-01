-- Expand JSON array into rows
SELECT 
  o.order_id, 
  o.order_date, 
  item.*
FROM customer_orders o
JOIN LATERAL (
  SELECT 
    (item->>'product_id') AS product_id,
    (item->>'name') AS product_name,
    (item->>'price')::DECIMAL(10,2) AS price,
    (item->>'quantity')::INT AS quantity
  FROM jsonb_array_elements(o.items) AS item
) item ON item.quantity > 2;


-- there is no window function version of this. lateral is the fastest
