#!/usr/bin/env bash
# Put the robots back at the start. Use it between training or test runs.
#   World sandbox:  moves robot1 and robot2 to their start positions (set_pose).
#                   The robots are added after the world starts, so a full reset does not move them.
#   Other worlds:   resets the full world (time, positions and odometry).
# Usage: scripts/reset_world.sh
set -euo pipefail
docker compose exec -T sim bash -c '
source /opt/ros/jazzy/setup.bash
CONTROL=$(gz service -l | grep -E "^/world/[^/]+/control$" | head -n1)
if [ -z "$CONTROL" ]; then echo "No running world found."; exit 1; fi
PREFIX=${CONTROL%/control}
if [ "${WORLD:-}" = "sandbox" ]; then
    # Same start positions as sim/launch/sandbox.launch.py
    for ROBOT in "robot1 -2.0 -0.5" "robot2 -2.0 0.5"; do
        read -r NAME X Y <<< "$ROBOT"
        echo "Move $NAME to x=$X y=$Y"
        gz service -s "$PREFIX/set_pose" --reqtype gz.msgs.Pose --reptype gz.msgs.Boolean \
            --timeout 3000 --req "name: \"$NAME\", position: {x: $X, y: $Y, z: 0.01}, orientation: {w: 1.0}"
    done
else
    echo "Reset: $CONTROL"
    gz service -s "$CONTROL" --reqtype gz.msgs.WorldControl --reptype gz.msgs.Boolean \
        --timeout 3000 --req "reset: {all: true}"
fi'
