#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
export LC_ALL=C
for stage in restore build link describe fit ledger verify; do
  Rscript --vanilla "reproduction/$stage.R"
done
