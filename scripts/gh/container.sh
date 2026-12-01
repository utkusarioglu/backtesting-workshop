#!/usr/bin/env bash

set -euo pipefail

echo "-------------------"
echo $LANG
echo "user: $(id -u)"
echo "group: $(id -g)"

env_name="${1:?'Env name needs to be param #1'}"
script_relpath="${2:?'Script relpath needs to be param #2'}"
output_replath="${3:?'Output relpath need to be param #3'}"

eval "$(micromamba shell hook --shell bash)"
micromamba activate $env_name

export MPLCONFIGDIR=.config

python "${script_relpath}" "${output_replath}" > "${output_replath}/logs.sh"

ls -al

echo $LANG
echo "-------------------"
