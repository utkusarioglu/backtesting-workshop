#!/opt/conda/envs/econ/bin/python

import wbdata
from src.sql.three.common import pd_context, pg_insert


def main():
    df = wbdata.get_dataframe(
        indicators={"NY.GDP.MKTP.CD": "GDP-PPP"},
        date=("1980", "2025"),
        parse_dates=True,
    )
    # * ANKI
    df.index = df.index.set_levels(
        df.index.levels[1].year,
        level="date",
    )
    result = pg_insert(
        {
            "df": df,
            "insert_type": "insert_gdp_arguments",
            "response_type": "insert_gdp_result",
            "sql_insert_function": "insert_gdp",
            "df_indices": ["id", "country_name", "year"],
        }
    )
    with pd_context():
        print(result.describe())


if __name__ == "__main__":
    main()
