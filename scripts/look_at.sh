#!/usr/bin/env bash
# Move the camera of the Gazebo window near one robot, or make the camera follow it.
# Usage:   scripts/look_at.sh <robot>            example: scripts/look_at.sh robot1
#          scripts/look_at.sh <robot> follow     the camera stays with the robot
set -euo pipefail
ROBOT="${1:?Usage: scripts/look_at.sh <robot> [follow]}"
SERVICE="/gui/move_to"
if [ "${2:-}" = "follow" ]; then SERVICE="/gui/follow"; fi
docker compose exec -T sim bash -c "source /opt/ros/jazzy/setup.bash && \
    gz service -s $SERVICE --reqtype gz.msgs.StringMsg --reptype gz.msgs.Boolean \
    --timeout 3000 --req 'data: \"$ROBOT\"'"
