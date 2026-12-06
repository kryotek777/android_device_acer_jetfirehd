#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ]; then
    echo "Usage: $0 <input.mp4> [width] [height] [fps] [loop_count]"
    echo "Example: $0 boot.mp4 800 1280 24 1"
    exit 1
fi

INPUT="$1"
WIDTH="${2:-800}"
HEIGHT="${3:-1280}"
FPS="${4:-24}"
LOOP_COUNT="${5:-1}"   # 1 = play once, 0 = loop until boot completes

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

mkdir -p "$WORK_DIR/part0"

ffmpeg -loglevel error -i "$INPUT" \
    -vf "fps=${FPS},scale=${WIDTH}:${HEIGHT}" \
    "$WORK_DIR/part0/%05d.png"

# desc.txt requires LF line endings and no trailing blank lines issues
printf "%s %s %s\np %s 0 part0\n" "$WIDTH" "$HEIGHT" "$FPS" "$LOOP_COUNT" > "$WORK_DIR/desc.txt"

OUT_ZIP="$(pwd)/bootanimation.zip"
rm -f "$OUT_ZIP"

(
    cd "$WORK_DIR"
    zip -0 -r "$OUT_ZIP" desc.txt part0 >/dev/null
)

echo "Created: $OUT_ZIP ($(ls -lh "$OUT_ZIP" | awk '{print $5}'))"
