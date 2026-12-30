#!/usr/bin/env bash
# Run from the unzipped folder: bash run.sh  (or ./run.sh). Options are passed through, e.g. bash run.sh --connect 192.168.1.50:5555
set -euo pipefail
cd "$(dirname "$0")"
bash ./ticktalk4/setup-ticktalk4.sh "$@"
