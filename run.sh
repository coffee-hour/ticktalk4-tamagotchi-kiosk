#!/usr/bin/env bash
# Run this from the unzipped folder: bash run.sh  (or ./run.sh)
set -euo pipefail
cd "$(dirname "$0")"
bash ./ticktalk4/setup-ticktalk4.sh "$@"
