#!/opt/conda/envs/econ/bin/python

import os
import json
import pprint
from pathlib import Path

cwd = Path(os.getcwd())

file_relpath = "artifacts/country-stats.json"

with open(cwd / file_relpath, "r") as f:
    countries = json.loads(f.read())

pprint.pprint({c: {"avg": v["avg_value"]} for c, v in countries.items()})
