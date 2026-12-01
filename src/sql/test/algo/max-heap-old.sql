DROP FUNCTION sort_check;
DROP PROCEDURE IF EXISTS log_heap;
DROP PROCEDURE IF EXISTS pop_show;
DROP FUNCTION IF EXISTS get_heap;
DROP PROCEDURE IF EXISTS try_once;
DROP PROCEDURE IF EXISTS create_data;
DROP PROCEDURE IF EXISTS internal.reorder;
DROP FUNCTION IF EXISTS pop;
DROP PROCEDURE IF EXISTS "insert";
DROP PROCEDURE IF EXISTS internal.swap_index;
DROP FUNCTION IF EXISTS "get_parent_index";
DROP SCHEMA IF EXISTS "internal" CASCADE;
DROP TABLE IF EXISTS heap;


CREATE SCHEMA "internal";

CREATE FUNCTION internal.get_parent_index(index INTEGER)
  RETURNS INTEGER
  LANGUAGE plpgsql
  AS $$
BEGIN
  RETURN index / 2;
END;
$$;

CREATE FUNCTION internal.get_child_left_index(index INTEGER)
  RETURNS INTEGER
  LANGUAGE plpgsql
  AS $$
BEGIN
  RETURN index * 2;
END;
$$;

CREATE FUNCTION internal.get_child_right_index(index INTEGER)
  RETURNS INTEGER
  LANGUAGE plpgsql
  AS $$
BEGIN
  return (index * 2) + 1;
END;
$$;

CREATE PROCEDURE internal.create_heap()
  LANGUAGE plpgsql
  AS $$
BEGIN
  DROP TABLE IF EXISTS heap;
  CREATE TEMP TABLE heap (
    id SERIAL PRIMARY KEY,
    val INTEGER NOT NULL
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
  temp INTEGER;
BEGIN
  SELECT "val" INTO temp FROM heap WHERE "id" = index1;
  UPDATE 
    heap 
  SET 
    "val" = (
      SELECT "val" FROM heap WHERE "id" = index2
    ) 
  WHERE 
    "id" = index1;
  UPDATE heap SET "val" = temp WHERE "id" = index2;
END;
$$;

CREATE PROCEDURE insert(new_val INTEGER)
  LANGUAGE plpgsql
  AS $$
DECLARE
  current_index INTEGER;
  current_value INTEGER;
  parent_index INTEGER;
  parent_value INTEGER;
BEGIN
  RAISE INFO 'STARTING INSERT %', new_val;
  INSERT INTO heap ("val")
    VALUES (new_val)
    RETURNING "id"
    INTO current_index
  ;
  CALL log_heap();
  -- SELECT max("id") INTO current_index FROM heap;
  WHILE current_index > 1 LOOP
    RAISE INFO 'current_index: %', current_index;
    SELECT "val" INTO current_value FROM heap WHERE "id" = current_index;
    RAISE INFO 'current_value: %', current_value;
    parent_index := internal.get_parent_index(current_index);
    RAISE INFO 'parent_index: %', parent_index;
    SELECT "val" INTO parent_value FROM heap WHERE "id" = parent_index;
    RAISE INFO 'parent_value: %', parent_value;
    IF parent_value > current_value THEN
      RAISE INFO 'Parent larger than current';
      RETURN;
    END IF;
    RAISE INFO 'Parent smaller than current';
    CALL internal.swap_index(current_index, parent_index);
    RAISE INFO 'Swap done';
    CALL log_heap();
    current_index = parent_index;
    RAISE INFO 'INSERT FINISHED';
  END LOOP;
END;
$$;

CREATE PROCEDURE internal.reorder(current_index INTEGER) 
  LANGUAGE plpgsql
  AS $$
DECLARE
  left_child_index INTEGER;
  left_child_value INTEGER;
  right_child_index INTEGER;
  right_child_value INTEGER;
  largest_child_index INTEGER;
  largest_child_value INTEGER;
  last_index INTEGER;
  current_value INTEGER;
  -- MAX_INT CONSTANT INTEGER = 2 ^ 31 - 1; 
  MIN_INT CONSTANT INTEGER = -2 ^ 31;
BEGIN
  left_child_index := internal.get_child_left_index(current_index);
  RAISE INFO 'left_child_index %', left_child_index;
  SELECT max("id") INTO last_index FROM heap;
  RAISE INFO 'last_index %', last_index;
  IF left_child_index > last_index THEN
    RAISE INFO 'returning';
    RETURN;
  END IF;
  RAISE INFO 'not return';
  SELECT "val" INTO left_child_value FROM heap WHERE "id" = left_child_index;
  RAISE INFO 'left_child_value %', left_child_value;
  right_child_index := internal.get_child_right_index(current_index);
  RAISE INFO 'right_child_index %', right_child_index;
  SELECT COALESCE("val", MIN_INT)
    INTO right_child_value
    FROM heap
    WHERE "id" = right_child_index;
  RAISE INFO 'right_child_value %', right_child_value;
  IF right_child_value > left_child_value THEN
    largest_child_index = right_child_index;
    largest_child_value = right_child_value;
  ELSE
    largest_child_index = left_child_index;
    largest_child_value = left_child_value;
  END IF;
  RAISE INFO 'largest_child_index %', largest_child_index;
  RAISE INFO 'largest_child_value %', largest_child_value;
  SELECT "val" INTO current_value FROM heap WHERE "id" = current_index;
  IF largest_child_value > current_value THEN
    RAISE INFO 'calling with %, %', largest_child_index, largest_child_value;
    CALL internal.swap_index(largest_child_index, current_index);
  END IF;
END;
$$;

CREATE FUNCTION pop()
  RETURNS INTEGER
  LANGUAGE plpgsql
  AS $$
DECLARE
  heap_size INTEGER;
  head_value INTEGER;
BEGIN
  SELECT "val" INTO head_value FROM heap WHERE "id" = 1;
  SELECT max("id") INTO heap_size FROM heap;
  IF heap_size IS NULL THEN
    RETURN NULL;
  ELSIF heap_size = 1 THEN
    TRUNCATE TABLE heap;
    RETURN head_value;
  END IF;
  UPDATE heap SET "val" = (
    SELECT "val" FROM heap WHERE "id" = heap_size
  ) WHERE "id" = 1;
  DELETE FROM heap WHERE "id" = heap_size;
  IF heap_size > 1 THEN
    CALL internal.reorder(1);
  END IF;
  RETURN head_value;
END;
$$;

CALL internal.create_heap();

CREATE PROCEDURE log_heap()
  LANGUAGE plpgsql
  AS $$
DECLARE
  row heap;
BEGIN
  -- FOREACH is for arrays, apparently
  FOR row IN SELECT "id", "val" FROM heap ORDER BY "id" LOOP
    RAISE INFO '%: %', row.id, row.val;
  END LOOP;
END;
$$;

CREATE PROCEDURE create_data() 
  LANGUAGE plpgsql
  AS $$
DECLARE
-- [1000000, 110, 100, 40, 28, 20, 20, 10, 5, 2, 1, 0, -1, -100]
  val INTEGER[] = ARRAY[20, 5, 40, 10, 100, 110, 20, 1, 2, 0, -1, -100, 1000000, 2^31 - 1];
  v INTEGER;
BEGIN
  FOREACH v IN ARRAY val LOOP
    CALL insert(v);
  END LOOP;
END;
$$;

CALL create_data();

CREATE PROCEDURE pop_show()
  LANGUAGE plpgsql
  AS $$
DECLARE
  rec heap;
  popped_value INTEGER;
BEGIN
  RAISE INFO 'BEFORE POP:';
  CALL log_heap();
  popped_value := pop();
  RAISE INFO '';
  RAISE INFO 'Popped: %', popped_value;
  RAISE INFO '';
  RAISE INFO 'AFTER POP:';
  CALL log_heap();
END;
$$;

CREATE FUNCTION sort_check()
  RETURNS BOOLEAN
  LANGUAGE plpgsql
  AS $$
DECLARE
  -- vals INT[];
  vals_sorted INT[];
  popped INT;
  expected INT;
BEGIN
  SELECT array_agg("val" ORDER BY "val" DESC) 
    INTO vals_sorted 
    FROM heap 
  ;
  FOREACH expected IN ARRAY vals_sorted LOOP
    popped := pop();
    RAISE INFO 'Ex: %, Pop: %', expected, popped;
    IF expected != popped THEN
      RAISE INFO 'Returning false';
      RETURN FALSE;
    END IF;
  END LOOP;
  RETURN TRUE;
END;
$$;
