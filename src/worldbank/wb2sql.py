#!/opt/conda/envs/econ/bin/python

import os
import pathlib
import wbdata
import pandas as pd
from psycopg.types.composite import CompositeInfo, register_composite
import psycopg
import yaml

# * ANKI
pd_context = pd.option_context(
    "display.max_columns",
    None,
    "display.max_rows",
    None,
    "display.max_colwidth",
    None,
    "display.float_format",
    "{:.2F}".format,
    "display.expand_frame_repr",
    None,
)


# * ANKI
def get_gdp():
    countries = wbdata.get_countries(incomelevel="HIC")
    country_ids = [c["id"] for c in countries]

    gdp = wbdata.get_dataframe(
        indicators={
            "NY.GDP.MKTP.CD": "GDPCurrent",
        },
        country=country_ids,
        date=("1980", "2025"),
        parse_dates=True,
    )

    return gdp


# * ANKI
def get_postgres_credentials():
    PYTHONPATH = pathlib.Path(os.environ["PYTHONPATH"].split(";")[0])
    docker_abspath = PYTHONPATH / ".docker/docker-compose.dev.yml"

    with open(docker_abspath, "r") as f:
        docker_compose = yaml.safe_load(f.read())

    SERVICE = docker_compose["services"]["backtesting-workshop-postgres"]

    return {
        "host": SERVICE["container_name"],
        "port": SERVICE["PGPORT"],
        "user": SERVICE["environment"]["POSTGRES_USER"],
        "password": SERVICE["environment"]["POSTGRES_PASSWORD"],
        "dbname": "postgres",
    }


# * ANKI
def save_gdp_current(df: pd.DataFrame):
    conn = psycopg.Connection.connect(
        **get_postgres_credentials()  # type: ignore
    )

    input_info = CompositeInfo.fetch(conn, "insert_input_type")
    output_info = CompositeInfo.fetch(conn, "insert_return_type")
    assert input_info is not None
    assert output_info is not None
    register_composite(input_info, conn)
    register_composite(output_info, conn)

    assert input_info.python_type is not None
    rows = [
        input_info.python_type(row[0], row[1].year, row[2])
        for row in df.reset_index().itertuples(index=False, name=None)
    ]
    print("Input size:", len(rows))

    cur = conn.cursor()
    response = cur.execute(
        "SELECT * FROM insert_gdp_current_row(%s)",
        (rows,),
    ).fetchall()
    cur.close()
    conn.commit()
    conn.close()

    print("Output size:", len(response))
    response_df = pd.DataFrame(
        response,
        columns=output_info.field_names,  # type: ignore
    ).set_index("id")
    with pd_context:
        print(response_df)


# save_gdp_current(get_gdp())

print(get_gdp())
