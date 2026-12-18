#!/usr/bin/env bash
# Open monitoring windows in the browser view.
#   rqt_graph: a picture of which agent sends to which robot.
#   A text window: the message rate of /robot1/odom.
# Usage: scripts/monitor.sh        Close the windows with their X button in the browser view.
set -euo pipefail
docker compose exec -d sim bash -c "source /opt/ros/jazzy/setup.bash && DISPLAY=:1 rqt_graph"
docker compose exec -d sim bash -c "source /opt/ros/jazzy/setup.bash && DISPLAY=:1 xterm -geometry 70x8 -title 'robot1 odom rate' -e 'ros2 topic hz /robot1/odom'"
echo "Look at the browser view: two monitoring windows are open."
