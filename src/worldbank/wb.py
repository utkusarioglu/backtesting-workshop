#!/opt/conda/envs/econ/bin/python

import pandas as pd
import wbdata
import numpy as np

# print(wbdata.get_topics())
# print(wbdata.get_indicators(topic=14))


def researchGDP():
    hic_countries = wbdata.get_countries(incomelevel="HIC")
    country_ids = [c["id"] for c in hic_countries]
    research_gdp = wbdata.get_dataframe(
        indicators={"GB.XPD.RSDV.GD.ZS": "ResearchGDP"},
        country=country_ids,
        date=("1980", "2025"),
    )
    most = (
        research_gdp.groupby("country")
        .mean()
        .sort_values(
            by="ResearchGDP",
            ascending=False,
        )
        .head(10)
    )
    with pd.option_context(
        "display.expand_frame_repr",
        False,
        "display.max_rows",
        None,
        "display.max_columns",
        None,
        "display.max_colwidth",
        None,
        "display.float_format",
        "{:.2F}".format,
    ):
        print(most)


def researchVsArticles():
    indicators = {
        "GB.XPD.RSDV.GD.ZS": "ResearchGDP",
        "IP.JRN.ARTC.SC": "Articles",
    }
    hic_countries = wbdata.get_countries(incomelevel="HIC")
    country_ids = [c["id"] for c in hic_countries]
    df = wbdata.get_dataframe(
        indicators=indicators,
        country=country_ids,
        date=("1980", "2025"),
    )

    def corr_func(group):
        return group.corr().unstack()

    column = ("ResearchGDP", "Articles")
    grouped = df.dropna().groupby("country")
    corr = grouped.apply(corr_func, include_groups=False)[[column]].dropna()
    corr.columns = ["/".join(c) for c in corr.columns]

    means = grouped.mean()
    df = (
        corr.join(means, how="inner")
        .sort_values(by="ResearchGDP", ascending=False)
        .head(10)
    )

    with pd.option_context(
        "display.expand_frame_repr",
        False,
        "display.max_rows",
        None,
        "display.max_columns",
        None,
        "display.max_colwidth",
        None,
        "display.float_format",
        "{:.2F}".format,
    ):
        print(df)


researchVsArticles()
