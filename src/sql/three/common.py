import contextlib
import psycopg
import pandas as pd
from typing import TypedDict
from psycopg.sql import SQL, Identifier
from psycopg.types.composite import CompositeInfo, register_composite


@contextlib.contextmanager
def pd_context():
    with pd.option_context(
        "display.max_rows",
        None,
        "display.max_columns",
        None,
        "display.max_colwidth",
        None,
        "display.expand_frame_repr",
        None,
        "display.float_format",
        "{:.2F}".format,
    ):
        yield


# * ANKI
def get_postgres_credentials():
    # compose_abspath = (
    #     pathlib.Path(os.environ["PYTHONPATH"].split(";")[0]) / docker_relpath
    # )

    # with open(compose_abspath, "r") as f:
    #     compose_spec = yaml.safe_load(f.read())

    # service = compose_spec["services"]["backtesting-workshop-postgres"]
    # env = service["environment"]

    return {
        "host": "u-boulanger-postgres",
        "port": 5432,
        "user": "postgres",
        "password": "root",
        "dbname": "wb",
    }


# * ANKI
# @contextlib.contextmanager
# def pg_cursor():
#     docker_relpath = ".docker/docker-compose.dev.yml"
#     specs = get_postgres_credentials(docker_relpath)
#     with psycopg.Connection.connect(**specs) as conn:
#         with conn.cursor() as cur:
#             yield (conn, cur)


# * ANKI
@contextlib.contextmanager
def pg_cursor():
    specs = get_postgres_credentials()
    stack = contextlib.ExitStack()
    conn = stack.enter_context(psycopg.Connection.connect(**specs))
    cur = stack.enter_context(conn.cursor())
    yield conn, cur


# ANKI
# Also create questions for:
# dataclasses
# Named tuples
class PgInsertParams(TypedDict):
    df: pd.DataFrame
    sql_insert_function: str
    insert_type: str
    response_type: str
    df_indices: list[str]


# * ANKI
def pg_insert(inputs: PgInsertParams):
    with pg_cursor() as (conn, cur):
        gdp_args = CompositeInfo.fetch(conn, inputs["insert_type"])
        gdp_result = CompositeInfo.fetch(conn, inputs["response_type"])
        assert gdp_args is not None
        assert gdp_result is not None
        register_composite(gdp_args, conn)
        register_composite(gdp_result, conn)
        assert gdp_args.python_type is not None
        rows = [
            r
            # gdp_args.python_type(*r)
            for r in inputs["df"]
            .reset_index()
            .itertuples(index=False, name=None)
        ]
        sql_rows = [gdp_args.python_type(*r) for r in rows]
        response = cur.execute(
            SQL("SELECT * FROM {}(%s)").format(
                Identifier(inputs["sql_insert_function"])
            ),
            (sql_rows,),
        ).fetchall()
        conn.commit()
        response_df = pd.DataFrame(
            response,
            columns=gdp_result.field_names,  # type: ignore
        ).set_index(inputs["df_indices"])
        return response_df
