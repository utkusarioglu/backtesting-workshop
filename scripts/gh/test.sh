#!/usr/bin/env bash

set -euo pipefail

echo "-------------------"
echo $LANG
echo "user: $(id -u)"
echo "group: $(id -g)"

env_name="${1:?`Env name needs to be the first param`}"
output_abspath="${2:?'Output abspath need to be the second param'}"

eval "$(micromamba shell hook --shell bash)"
micromamba activate $env_name

export MPLCONFIGDIR=.config

python scripts/gh/do.py "${output_abspath}"

# echo "end" >> output.log

# echo "--"
# cat "output.log"
# echo "--"

ls -al

echo $LANG
echo "-------------------"
