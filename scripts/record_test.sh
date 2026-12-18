#!/usr/bin/env bash
# Record one test run: the laser data (agent input), the commands (agent output)
# and the positions. Then export the recording to CSV files, a path plot and a summary.
# Output: tests/run_<date>_<time>/
# Usage:  scripts/record_test.sh [seconds]   (default: 60)
set -euo pipefail
SECONDS_TO_RECORD="${1:-60}"
NAME="run_$(date +%Y%m%d_%H%M%S)"
TOPICS="/robot1/scan /robot2/scan /robot1/cmd_vel /robot2/cmd_vel /robot1/odom /robot2/odom"
echo "Recording ${SECONDS_TO_RECORD} s to tests/${NAME} ..."
echo "(World diff_drive has no laser: the /scan topics stay empty there.)"
docker compose exec -T -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" sim bash -c "
source /opt/ros/jazzy/setup.bash
cd /tests
timeout -s INT ${SECONDS_TO_RECORD} ros2 bag record -o ${NAME} ${TOPICS}
RC=\$?
# 124 = the timeout stopped the recorder: this is the normal end.
if [ \$RC -ne 0 ] && [ \$RC -ne 124 ]; then echo \"ERROR: the recording failed (exit code \$RC).\"; exit \$RC; fi
python3 /scripts/export_run.py /tests/${NAME}
chown -R \"\$HOST_UID:\$HOST_GID\" /tests/${NAME}"
echo "Done. Open tests/${NAME}/summary.txt and tests/${NAME}/path.png"
