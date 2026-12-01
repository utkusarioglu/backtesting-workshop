-- DROP IF EXISTS
DROP FUNCTION IF EXISTS app.public;

DROP FUNCTION IF EXISTS app.__logic;

DROP ROLE IF EXISTS "app_role";

DROP SCHEMA IF EXISTS "app" CASCADE;

-- CREATE

CREATE SCHEMA "app";

CREATE ROLE "app_role" NOLOGIN;

SET ROLE "postgres";

CREATE FUNCTION app.__logic(val INTEGER)
  RETURNS INTEGER
  LANGUAGE plpgsql
  SECURITY DEFINER
  AS $$
BEGIN
  return val * 7;
END;
$$;

ALTER FUNCTION app.__logic OWNER TO "app_role";

REVOKE ALL ON FUNCTION app.__logic FROM public;


CREATE FUNCTION app.public()
  RETURNS INTEGER
  LANGUAGE plpgsql
  SECURITY DEFINER
  AS $$
BEGIN
  RETURN app.__logic(4);
END;
$$;

ALTER FUNCTION app.public OWNER TO "app_role";

GRANT USAGE ON SCHEMA "app" TO "bigman";
GRANT EXECUTE ON FUNCTION app.public TO "bigman";
