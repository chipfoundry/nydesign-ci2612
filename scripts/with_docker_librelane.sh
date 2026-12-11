#!/usr/bin/env bash
# Run a command inside the LibreLane 3.0.0.dev40 Docker image (EDA tools + Python).
# Usage: with_docker_librelane.sh python3 -m librelane tt/rom/config.json
set -euo pipefail

IMAGE="${LIBRELANE_IMAGE:-ghcr.io/librelane/librelane:3.0.0.dev40}"
CHIP="${CHIP:-/Users/jeffdi/Projects/nydesign/nydesign-ci2612}"
PDK_ROOT="${PDK_ROOT:-/Users/jeffdi/Projects/pdk}"
PDK="${PDK:-sky130A}"
TT_CONFIG="${TT_CONFIG:-sky130.yaml:../../mux_overrides.yaml}"

if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  echo "Pulling $IMAGE ..."
  docker pull "$IMAGE"
fi

exec docker run --rm \
  --name "ci2612-ll-$$" \
  -e PDK_ROOT="$PDK_ROOT" \
  -e PDK="$PDK" \
  -e TT_CONFIG="$TT_CONFIG" \
  -e PYTHONUNBUFFERED=1 \
  -v "$CHIP:$CHIP" \
  -v "$PDK_ROOT:$PDK_ROOT" \
  -w "$PWD" \
  "$IMAGE" \
  "$@"
