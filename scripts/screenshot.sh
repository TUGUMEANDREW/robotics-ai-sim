#!/usr/bin/env bash
# Save a picture of the browser view as evidence.
# Usage:   scripts/screenshot.sh <name>
# Output:  docs/evidence/<name>.png
set -euo pipefail
NAME="${1:?Usage: scripts/screenshot.sh <name>}"
mkdir -p docs/evidence
# The picture is made inside the sim container, then sent to a file on this computer.
docker compose exec -T sim python3 -c "
import sys
from PIL import ImageGrab
ImageGrab.grab(xdisplay=':1').save(sys.stdout.buffer, 'PNG')" > "docs/evidence/${NAME}.png"
echo "Saved docs/evidence/${NAME}.png"
