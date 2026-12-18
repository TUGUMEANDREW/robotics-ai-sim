#!/usr/bin/env bash
# Run all the checks that need no running simulation. Run it after each code change.
# Usage: scripts/check_all.sh
# The last line must be: ALL CHECKS PASSED
set -euo pipefail
cd "$(dirname "$0")/.."

echo "1. Shell scripts (ShellCheck)"
if command -v shellcheck >/dev/null; then
    shellcheck -S warning scripts/*.sh docker/sim/start_sim.sh
else
    # ShellCheck is not installed: run it from its container (Docker downloads it the first time).
    docker run --rm -v "$PWD:/mnt" -w /mnt koalaman/shellcheck:stable -S warning scripts/*.sh docker/sim/start_sim.sh
fi

echo "2. Python files (syntax)"
# The compiled files go to a temporary folder, not into the project folders.
PYTHONPYCACHEPREFIX="$(mktemp -d)" python3 -m py_compile agents/*.py stand_in_robot/*.py sim/launch/*.py scripts/*.py tests/offline/run_agent_tests.py

echo "3. Compose files"
docker compose config --quiet
docker compose -f docker-compose.yml -f docker-compose.robot-host.yml --profile robot config --quiet

echo "4. Agent logic tests (no ROS 2 necessary)"
python3 tests/offline/run_agent_tests.py

echo "ALL CHECKS PASSED"
