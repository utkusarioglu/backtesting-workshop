-- Step 1: Create a dedicated "private" schema
CREATE SCHEMA private_internal;

-- Step 2: Move your internal function there
CREATE FUNCTION private_internal.do_secret_stuff()
RETURNS void AS $$
BEGIN
  RAISE NOTICE 'Only trusted code should call me!';
END;
$$ LANGUAGE plpgsql;

-- Step 3: Remove execute privileges from everyone
REVOKE ALL ON SCHEMA private_internal FROM PUBLIC;
REVOKE ALL ON FUNCTION private_internal.do_secret_stuff() FROM PUBLIC;

GRANT USAGE ON SCHEMA private_internal TO bigman;
GRANT EXECUTE ON FUNCTION private_internal.do_secret_stuff() TO bigman;

-- Step 4 (optional): Grant EXECUTE only to a trusted role
-- GRANT EXECUTE ON FUNCTION private_internal.do_secret_stuff() TO postgres;
