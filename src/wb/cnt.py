#!/opt/conda/envs/econ/bin/python
import wbdata
import pandas as pd

# print(wbdata.get_countries())
# print(wbdata.get_indicators(source=1))

# countries = wbdata.get_countries(incomelevel="HIC")


# print(
#     wbdata.get_dataframe(
#         indicators={
#             "IC.ELC.ACS.COST": "elec",
#         },
#         country=[c["id"] for c in countries],
#         date=("2020"),
#         parse_dates=True,
#     )
# )
elec = "IC.ELC.ACS.COST"


def pull():
    indicators = {
        elec: "elec",
        # "GB.XPD.RSDV.GD.ZS": "ResearchGDP",
        # "IP.JRN.ARTC.SC": "Articles",
    }
    hic_countries = wbdata.get_countries(incomelevel="HIC")
    country_ids = [c["id"] for c in hic_countries]
    df = wbdata.get_dataframe(
        indicators=indicators,
        country=country_ids,
        date=("1980", "2025"),
    )
    mean = (
        df.groupby("country")
        .agg(
            {
                "elec": [
                    "max",
                    "min",
                    "std",
                    ("range", lambda a: a.max() - a.min()),
                ]
            }
        )
        # .agg(["min", "max", "mean", "std", "count"])
        .sort_values(by=("elec", "range"), ascending=False)
        .iloc[0:20, :]
    )
    with pd.option_context(
        "display.expand_frame_repr",
        None,
        "display.max_columns",
        None,
        "display.max_rows",
        None,
        "display.max_colwidth",
        None,
    ):
        print(mean)


print(wbdata.get_indicators(indicator=elec))
pull()
