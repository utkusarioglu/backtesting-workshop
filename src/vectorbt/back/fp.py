from datetime import datetime, timedelta
import vectorbt as vbt
from scipy.stats import linregress
import matplotlib.pyplot as plt
from matplotlib.dates import date2num
import matplotlib
import sys
from pathlib import Path

if sys.argv[1] is None:
    raise RuntimeError("Param 1 needs to be the artifacts path")

output_path = Path(sys.argv[1])

matplotlib.use("agg")

end = datetime.now()
start = end - timedelta(2)

print(start, end)
close = vbt.YFData.download(
    ["BTC-USD"],
    start=start,
    end=end,
    interval="1m",
    missing_index="drop",
).get("Close")

num = date2num(close.index)
slope, intercept, *_ = linregress(num, close.values)


with plt.style.context(
    {
        "axes.edgecolor": "red",
        "axes.facecolor": "green",
        "figure.edgecolor": "purple",
        "figure.facecolor": "black",
        "text.color": "yellow",
        # "axes.textcolor": "pink",
        # "axes.xtickcolor": "orange",
        # "axes.ytickcolor": "orange",
    }
):
    fig, ax = plt.subplots()
    ax.plot(close)
    ax.plot(num, intercept + num * slope)
    fig.savefig(output_path / "final.png")

# print("\n".join(plt.rcParams.keys()))
