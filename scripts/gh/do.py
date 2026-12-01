
import vectorbt as vbt
import datetime as dt
import os
import sys
import pandas as pd
from pathlib import Path

if sys.argv[1] is None:
    raise RuntimeError("Param 2 needs to be the artifacts folder")

output_abspath = Path(sys.argv[1])
env_name = os.environ.get("CONDA_DEFAULT_ENV")

with open(output_abspath / "extra.txt", "w") as f:
    f.write(f"py evn: {env_name}")

end = dt.datetime.now()
start = end - dt.timedelta(days=2)

close = vbt.YFData.download(
    ["BTC-USD", "ETH-USD"], 
    start=start, 
    end=end, 
    interval="1m", 
    missing_index="drop"
).get("Close")

print("creating in:")
print(output_abspath / "close.txt")

with pd.option_context(
    "display.expand_frame_repr", None, 
    "display.max_columns", None, 
    "display.max_rows", None, 
    "display.max_colwidth", None
):
    close.to_string(output_abspath / "close.txt")
