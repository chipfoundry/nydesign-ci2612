#!/usr/bin/env bash
# Local CI2612 chip assembly: ROM, ctrl, mux, tt_top, foundry submission.
# LibreLane runs in Docker (ghcr.io/librelane/librelane:3.0.0.dev40).
set -euo pipefail

CHIP="/Users/jeffdi/Projects/nydesign/nydesign-ci2612"
PY="$CHIP/venv/bin/python"
TECH="/Users/jeffdi/Projects/pdk/ciel/sky130/versions/8afc8346a57fe1ab7934ba5a6056ea8b43078e71/sky130A/libs.tech/magic/sky130A.tech"
LL="$CHIP/scripts/with_docker_librelane.sh"

export PATH="$CHIP/venv/bin:$PATH"
export PDK=sky130A
export PDK_ROOT="${PDK_ROOT:-/Users/jeffdi/Projects/pdk}"
export TT_CONFIG=sky130.yaml:../../mux_overrides.yaml
export PYTHONUNBUFFERED=1
export CHIP

cd "$CHIP"

ll() {
  "$LL" "$@"
}

log() { printf '\n========== %s ==========\n' "$*"; }

last_gds() {
  ls -1d "$1"/runs/*/final/gds/"$2".gds 2>/dev/null | tail -1
}

if [[ -n "$(last_gds tt/rom tt_um_chip_rom)" ]]; then
  log "skip magic patch / replace_decap (ROM already hardened)"
else
log "patch magic DRC (FILLOBSM5 / rpm.1 / rpm.2)"
python3 - <<PY
from pathlib import Path
tech = Path("$TECH")
text = tech.read_text()
orig = text
text = text.replace(
    "spacing allm5  allm5,obsm5,m5fill 1600 touching_ok",
    "spacing allm5  allm5,m5fill 1600 touching_ok",
)
old = ' cifwidth rpm_generate 1270 "Width of RPM/URPM < %d (rpm.1)"'
new = '# DISABLED for false positives:  cifwidth rpm_generate 1270 "Width of RPM/URPM < %d (rpm.1)"'
if old in text and new not in text:
    text = text.replace(old, new)
if text != orig:
    tech.write_text(text)
    print("patched", tech)
else:
    print("magic tech already patched or pattern mismatch")
PY
# rpm.2 is a two-line rule; comment both if still active
if grep -q '^ cifspacing rpm_generate rpm_generate 840 ' "$TECH"; then
  python3 - <<'PY'
from pathlib import Path
p = Path("/Users/jeffdi/Projects/pdk/ciel/sky130/versions/8afc8346a57fe1ab7934ba5a6056ea8b43078e71/sky130A/libs.tech/magic/sky130A.tech")
lines = p.read_text().splitlines(True)
out = []
i = 0
while i < len(lines):
    if lines[i].startswith(" cifspacing rpm_generate rpm_generate 840 "):
        out.append("# DISABLED for false positives: " + lines[i])
        if i + 1 < len(lines):
            out.append("# " + lines[i + 1])
            i += 2
            continue
    out.append(lines[i])
    i += 1
p.write_text("".join(out))
print("commented rpm.2")
PY
fi

log "poly-density replace_decap on LibreLane tiles"
mkdir -p tt-multiplexer/ol2/tt_top
for project in projects/tt_um_*; do
  name=$(basename "$project")
  if [[ "$name" == "tt_um_chip_rom" ]]; then
    continue
  fi
  if [[ ! -f "$project/$name.oas" ]]; then
    continue
  fi
  if "$PY" "$CHIP/sky130_density_fix/replace_decap.py" \
    -n "$name" \
    --user-gds "$project/$name.oas" \
    --replacement-gds "$CHIP/sky130_density_fix/sky130_tt_sc_hd__newfill_3.gds" \
    -p 0.1 | tee -a tt-multiplexer/ol2/tt_top/gds/replace_decap.log; then
    :
  else
    echo "replace_decap already applied or skipped for $name"
  fi
done
fi

if [[ -n "$(last_gds tt/rom tt_um_chip_rom)" ]]; then
  log "skip chip ROM (already hardened)"
else
  log "harden chip ROM"
  ll python3 -m librelane tt/rom/config.json
fi

if [[ -n "$(last_gds tt-multiplexer/ol2/tt_ctrl tt_ctrl)" ]]; then
  log "skip tt_ctrl (already hardened)"
else
  log "harden tt_ctrl"
  ( cd tt-multiplexer/ol2/tt_ctrl && ll python3 build.py )
fi

if [[ -n "$(last_gds tt-multiplexer/ol2/tt_mux tt_mux)" ]]; then
  log "skip tt_mux (already hardened)"
else
  log "harden tt_mux"
  ( cd tt-multiplexer/ol2/tt_mux && ll python3 build.py )
fi

log "copy macros"
"$PY" tt/configure.py --copy-macros

log "harden tt_top (skip XOR)"
( cd tt-multiplexer/ol2/tt_top && ll python3 build.py --skip-xor-checks )

log "copy final results"
"$PY" tt/configure.py --copy-final-results

log "foundry submission"
"$PY" tt/configure.py --create-foundry-submission
sed -i '' 's/^ assign \(v[a-z0-9]*\) = \(v[a-z]*\);$/ assign \1 = \2; assign \2 = \1;/' \
  foundry_submission/verilog/gl/openframe_project_wrapper.v
mkdir -p foundry_submission/lvs/openframe_project_wrapper
cp lvs/openframe_project_wrapper/lvs_config.json \
  foundry_submission/lvs/openframe_project_wrapper/lvs_config.json

if [[ -f gds/openframe_project_wrapper.gds ]]; then
  log "gzip wrapper GDS"
  gzip -kf gds/openframe_project_wrapper.gds
  rm -f gds/openframe_project_wrapper.gds
fi

echo
echo "CHIP BUILD DONE"
ls -lh gds/openframe_project_wrapper.gds.gz foundry_submission/gds/*.gds foundry_submission/gds/*.gds.gz 2>/dev/null || true
