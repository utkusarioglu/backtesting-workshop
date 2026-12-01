DROP FUNCTION IF EXISTS pop_and_check;
DROP TYPE IF EXISTS type_pop_check;
DROP FUNCTION IF EXISTS pop;
DROP PROCEDURE IF EXISTS internal.reorder;
DROP FUNCTION IF EXISTS check_heap_integrity;
DROP FUNCTION IF EXISTS insert;
DROP PROCEDURE IF EXISTS create_data;
DROP FUNCTION IF EXISTS insert;
DROP PROCEDURE IF EXISTS internal.swap_index;
DROP FUNCTION IF EXISTS internal.get_parent_index;
DROP FUNCTION internal.get_left_child_index;
DROP FUNCTION internal.get_right_child_index;
DROP SCHEMA IF EXISTS internal CASCADE;

CREATE SCHEMA internal;

CREATE FUNCTION internal.get_parent_index(child_index INTEGER) 
  RETURNS INTEGER
  LANGUAGE plpgsql
  AS $$
BEGIN
  RETURN child_index / 2;
END;
$$;

CREATE FUNCTION internal.get_left_child_index(parent_index INTEGER) 
  RETURNS INTEGER
  LANGUAGE plpgsql
  AS $$
BEGIN
  RETURN parent_index * 2;
END;
$$;

CREATE FUNCTION internal.get_right_child_index(parent_index INTEGER)
  RETURNS INTEGER
  LANGUAGE plpgsql
  AS $$
BEGIN
  RETURN parent_index * 2 + 1;
END;
$$;

CREATE PROCEDURE internal.create_heap()
  LANGUAGE plpgsql
  AS $$
BEGIN
  DROP TABLE IF EXISTS heap;
  CREATE TEMP TABLE heap (
    id SERIAL PRIMARY KEY,
    val FLOAT NOT NULL
  );
END;
$$;

CREATE PROCEDURE internal.swap_index(
  index1 INTEGER,
  index2 INTEGER
)
  LANGUAGE plpgsql
  AS $$
DECLARE 
  temp FLOAT;
BEGIN
  SELECT val INTO temp FROM heap WHERE id = index1;
  UPDATE heap
    SET val = (
      SELECT val FROM heap WHERE id = index2
    )
    WHERE id = index1
  ;
  UPDATE heap SET val = temp WHERE id = index2;
END;
$$;

CREATE FUNCTION insert(new_val FLOAT)
  RETURNS INTEGER
  LANGUAGE plpgsql
  AS $$
DECLARE
  new_index INTEGER;
  current_index INTEGER;
  current_value FLOAT;
  parent_index INTEGER;
  parent_value FLOAT;
BEGIN
  RAISE INFO '-- INSERT';
  INSERT INTO heap (val)
    VALUES (new_val)
    RETURNING id
    INTO new_index
  ;
  current_index = new_index;
  WHILE current_index > 1 LOOP
    SELECT val INTO current_value FROM heap WHERE id = current_index;
    parent_index = internal.get_parent_index(current_index);
    SELECT val INTO parent_value FROM heap WHERE id = parent_index;
    IF parent_value > current_value THEN
      RAISE INFO 'continuing';
      RETURN new_index;
    END IF;
    CALL internal.swap_index(current_index, parent_index);
    current_index = parent_index;
  END LOOP;
  RETURN new_index;
END;
$$;

CALL internal.create_heap();

CREATE PROCEDURE create_data() 
  LANGUAGE plpgsql
  AS $$
DECLARE
-- [1000000, 110, 100, 40, 28, 20, 20, 10, 5, 2, 1, 0, -1, -100]
  val FLOAT[] = ARRAY[20.0, 5.0, 40.0, 10.0, 100.0, 110.0, 20.0, 1.0, 2.0, 0.0, -1.0, -100.0, 1000000.0, 2.0^31 - 1.0];
  v FLOAT;
BEGIN
  FOREACH v IN ARRAY val LOOP
    PERFORM insert(v);
  END LOOP;
END;
$$;

CALL create_data();
-- CREATE FUNCTION pop_check()
--   RETURNS BOOLEAN
--   LANGUAGE plpgsql
--   AS $$
-- DECLARE
--   vals_sorted FLOAT[];
--   popped FLOAT;
--   expected FLOAT;
-- BEGIN
--   SELECT array_agg(val ORDER BY val DESC)
--     INTO vals_sorted
--     FROM heap
--   ;
--   FOREACH expected IN ARRAY vals_sorted LOOP
--     popped 
--   END LOOP;
-- END;
-- $$;

-- DROP FUNCTION IF EXISTS check_heap_integrity;
-- CREATE FUNCTION check_heap_integrity()
--   RETURNS BOOLEAN
--   LANGUAGE plpgsql
--   AS $$
-- DECLARE
--   index_length INTEGER;
--   current_index INTEGER;
--   left_child_index INTEGER;
--   right_child_index INTEGER;
--   max_preserved BOOLEAN;
--   min_int INT = -2147483648;
-- BEGIN
--   SELECT max(id) INTO index_length FROM heap;
--   FOR current_index IN 1..index_length LOOP
--     left_child_index := internal.get_left_child_index(current_index);
--     right_child_index := internal.get_right_child_index(current_index);
    
    
--     WITH
--       "left_child" AS (
--         SELECT val FROM heap WHERE id = left_child_index
--       ),
--       "right_child" AS (
--         SELECT val FROM heap WHERE id = right_child_index
--       ),
--       "parent" AS (
--         SELECT val FROM heap WHERE id = current_index
--       ),
--       "children_valid" as (
--         SELECT 
--           parent.val > coalesce("left_child".val, min_int) as "left_valid",
--           parent.val > coalesce("right_child".val, min_int) as "right_valid"
--         FROM parent, "left_child", "right_child"
--       )
--       SELECT 
--         left_valid AND right_valid AS max_preserved
--       INTO max_preserved
--       FROM children_valid;
--     RAISE INFO '% => %, % (%)', current_index, left_child_index, right_child_index, max_preserved;
--   END LOOP;
--   RETURN TRUE;
-- END;
-- $$;

CREATE FUNCTION check_heap_integrity()
  RETURNS BOOLEAN
  LANGUAGE plpgsql
AS $$
DECLARE
  violation_found BOOLEAN;
BEGIN
  WITH 
    heap_data AS (
      SELECT id, val FROM heap
    ),
    annotated AS (
      SELECT
        parent.id AS pid,
        parent.val AS pval,
        left_child.val AS lval,
        right_child.val AS rval
      FROM heap_data parent
      LEFT JOIN heap_data left_child
        ON left_child.id = internal.get_left_child_index(parent.id)
      LEFT JOIN heap_data right_child
        ON right_child.id = internal.get_right_child_index(parent.id)
    )
  SELECT EXISTS (
    SELECT 1 FROM annotated
    WHERE (lval IS NOT NULL AND pval <= lval)
       OR (rval IS NOT NULL AND pval <= rval)
  ) INTO violation_found;
  RETURN NOT violation_found;
END;
$$;

CREATE PROCEDURE internal.reorder(current_index INTEGER)
  LANGUAGE plpgsql
  AS $$
DECLARE
  left_index INTEGER;
  right_index INTEGER;
  current_index INTEGER;
  last_index INTEGER;
  left_value FLOAT;
  right_value FLOAT;
  current_value FLOAT;
  min_int CONSTANT INTEGER = -2 ^ 31;
BEGIN
  left_index := internal.get_left_child_index(current_index);
  SELECT max(id) INTO last_index FROM heap;
  IF left_index > last_index THEN
    RETURN;
  END IF;
  SELECT val INTO left_value FROM heap WHERE id = left_index;
  right_index := internal.get_right_child_index(current_index);
  SELECT COALESCE(
    (SELECT val FROM heap WHERE id = right_index),
    min_int
  )
    INTO right_value;
  -- Largest value is written to left. 
  IF right_value > left_value THEN
    left_value = right_value;
    left_index = right_index;
  END IF;
  SELECT val INTO current_value FROM heap WHERE id = current_index;
  IF left_value > current_value THEN
    CALL internal.swap_index(left_index, current_index);
  END IF;
END;
$$;

CREATE FUNCTION pop()
  RETURNS FLOAT
  LANGUAGE plpgsql
  AS $$
DECLARE
  heap_size INTEGER;
  head_value FLOAT;
BEGIN
  SELECT val INTO head_value FROM heap WHERE id = 1;
  SELECT max(id) INTO heap_size FROM heap;
  IF heap_size IS NULL THEN
    RETURN NULL;
  ELSIF heap_size = 1 THEN
    TRUNCATE TABLE heap;
    RETURN head_value;
  END IF;
  UPDATE heap
    SET val = (
      SELECT val FROM heap WHERE id = heap_size
    ) 
    WHERE id = 1;
  DELETE FROM heap WHERE id = heap_size;
  IF heap_size > 1 THEN
    CALL internal.reorder(1);
  END IF;
  RETURN head_value;
END;
$$;

CREATE TYPE type_pop_check AS (
  valid_before BOOLEAN,
  val FLOAT,
  valid_after BOOLEAN
);

CREATE FUNCTION pop_and_check()
  RETURNS type_pop_check
  LANGUAGE plpgsql
  AS $$
DECLARE
  popped FLOAT;
  valid_before BOOLEAN;
  valid_after BOOLEAN;
BEGIN
  valid_before := check_heap_integrity();
  popped := pop();
  valid_after := check_heap_integrity();
  RETURN ROW(
    valid_before,
    popped, 
    valid_after
  )::type_pop_check;
END;
$$;
