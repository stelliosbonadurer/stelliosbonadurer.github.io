#!/usr/bin/env bash
# Build the RGB Matrix browser demo in an rgb_Matrix checkout and copy it into
# public/demo/rgb-matrix/. The demo runs that checkout's own Python (controller and
# FFT runtime) in the visitor's browser, so re-run this after changing rgb_Matrix.
#
#   scripts/sync-rgb-demo.sh [path to rgb_Matrix checkout] [python]
#
# Defaults: ../rgb_Matrix-browser-demo and ../rgb_Matrix/.venv/bin/python (the venv
# with the Pi's NumPy pins; the build runs one controller session to check it).
set -euo pipefail

here="$(cd "$(dirname "$0")/.." && pwd)"
source_repo="$(cd "${1:-$here/../rgb_Matrix-browser-demo}" && pwd)"
python="${2:-$here/../rgb_Matrix/.venv/bin/python}"
demo="$source_repo/tools/browser_demo"
target="$here/public/demo/rgb-matrix"

"$python" "$demo/build_bundle.py"

rm -rf "$target"
mkdir -p "$target"
cp "$demo"/{index.html,demo.js,sw.js,runtime.worker.js,capture.worklet.js,synth.js} "$target/"
cp -R "$demo/dist" "$target/dist"

commit="$(git -C "$source_repo" rev-parse HEAD)"
dirty=false
if [ -n "$(git -C "$source_repo" status --porcelain)" ]; then dirty=true; fi
printf '{"source_commit": "%s", "source_dirty": %s, "branch": "%s"}\n' \
  "$commit" "$dirty" "$(git -C "$source_repo" rev-parse --abbrev-ref HEAD)" > "$target/SOURCE.json"
echo "Copied the demo to ${target#$here/} from $(basename "$source_repo") at ${commit:0:7} (dirty: $dirty)"
