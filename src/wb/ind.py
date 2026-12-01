#!/opt/conda/envs/econ/bin/python
import wbdata
import pandas as pd

inds = pd.DataFrame(wbdata.get_indicators(source=2))


def fertilizer():
    sr = inds.astype(str).agg("-".join, axis=1)
    mask = sr.str.contains("Fertilizer")
    ind = inds[mask].set_index("id")["name"].to_dict()

    hic_ids = [c["id"] for c in wbdata.get_countries(incomelevel="HIC")]

    d = wbdata.get_dataframe(
        indicators=ind, country=hic_ids, date=("2020", "2025")
    ).dropna()
    return d


with pd.option_context(
    "display.expand_frame_repr",
    None,
    "display.max_rows",
    None,
    "display.max_colwidth",
    None,
):
    print(fertilizer())
