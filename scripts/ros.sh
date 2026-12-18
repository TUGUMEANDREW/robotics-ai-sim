#!/usr/bin/env bash
# Run a ROS 2 command inside a running container.
# Usage:   scripts/ros.sh <service> <command ...>
# Example: scripts/ros.sh sim ros2 topic list
set -euo pipefail
if [ $# -lt 2 ]; then
    echo "Usage: $0 <service> <command ...>   (services: sim, agent1, agent2, stand_in_robot, agent3)"
    exit 1
fi
SERVICE="$1"; shift
CMD="$(printf '%q ' "$@")"
# No terminal (for example in a pipe or a file): use -T, so the output has no Windows line endings.
EXEC_ARGS=()
if [ ! -t 0 ] || [ ! -t 1 ]; then EXEC_ARGS+=(-T); fi
docker compose exec "${EXEC_ARGS[@]}" "$SERVICE" bash -c "source /opt/ros/jazzy/setup.bash && $CMD"
