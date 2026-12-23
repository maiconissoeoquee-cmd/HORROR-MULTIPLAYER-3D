#!/usr/bin/env bash
set -euo pipefail
mkdir -p assets
for packed in assets/*.glb.gz; do
  [ -e "$packed" ] || continue
  target="${packed%.gz}"
  if [ ! -s "$target" ]; then
    gzip -dc "$packed" > "$target"
  fi
done
