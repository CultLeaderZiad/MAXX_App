#!/usr/bin/env bash
# Regenerates docs/screenshots/*.png with the real fonts.
set -euo pipefail
cd "$(dirname "$0")/../.."
FLUTTER_ROOT="$(dirname "$(dirname "$(readlink -f "$(command -v flutter)")")")"
export FLUTTER_ROOT
flutter test tool/screenshots/capture_test.dart --update-goldens

# The native splash is drawn by Android/iOS before Flutter starts, so compose
# it from the same inputs flutter_native_splash uses (color + centered logo,
# assets drawn at 4x, shown here at 2x).
python3 - <<'PY'
from PIL import Image
canvas = Image.new("RGB", (780, 1688), "#0B0B0C")
logo = Image.open("assets/branding/splash_logo.png").convert("RGBA")
logo = logo.resize((logo.width // 2, logo.height // 2), Image.LANCZOS)
canvas.paste(logo, ((780 - logo.width) // 2, (1688 - logo.height) // 2), logo)
canvas.save("docs/screenshots/01_splash.png", optimize=True)
PY
