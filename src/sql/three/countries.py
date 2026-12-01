#!/opt/conda/envs/econ/bin/python

import wbdata
from src.sql.three.common import pd_context, pg_insert
import pandas as pd
import pprint

pp = pprint.PrettyPrinter()


def main():
    response = wbdata.get_countries()
    df = pd.DataFrame(
        [
            {
                "country_code": r["id"],
                "iso2code": r["iso2Code"],
                "country_name": r["name"],
                "lending_type": r["lendingType"]["id"],
                "region": r["region"]["value"],
                "income_level": r["incomeLevel"]["id"],
                "capital_city": r["capitalCity"],
                "longitude": r["longitude"] or 0,
                "latitude": r["latitude"] or 0,
            }
            for r in response
        ]
    ).set_index("country_code")
    # with pd_context():
    #     print(df.columns)
    # print(pp.pprint(df.head(1)))
    result = pg_insert(
        {
            "df": df,
            "insert_type": "insert_countries_arguments",
            "response_type": "insert_countries_result",
            "sql_insert_function": "insert_countries",
            "df_indices": ["id", "iso_2_code"],
        }
    )
    with pd_context():
        print(result.describe())


if __name__ == "__main__":
    main()
