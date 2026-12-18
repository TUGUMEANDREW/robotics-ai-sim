#!/usr/bin/env bash
# Cloud rehearsal on a laptop: run the laser worlds with the sim container limited to 2 CPUs.
# 2 CPUs is the size of the cloud computer (AWS m7i-flex.large).
# Usage:  scripts/cloud_rehearsal.sh          (takes about 7 minutes)
# Output: docs/evidence/cloud_rehearsal_2cpu_log.txt
set -euo pipefail
LOG=docs/evidence/cloud_rehearsal_2cpu_log.txt
mkdir -p docs/evidence
{
    for WORLD in arena sandbox; do
        echo "=== World ${WORLD}: sim container limited to 2 CPUs, SCAN_TIMEOUT=3.0"
        WORLD="$WORLD" SCAN_TIMEOUT=3.0 docker compose up -d 2>&1 | tail -n 1
        docker update --cpus 2 robotics-ai-sim-sim-1 >/dev/null
        sleep 120
        docker stats --no-stream --format '{{.Name}} cpu={{.CPUPerc}} mem={{.MemUsage}}' | grep sim-1
        scripts/record_test.sh 60 2>&1 | tail -n 5
        docker compose logs --tail 3 agent1 | cut -c1-150
    done
} > "$LOG" 2>&1
# Go back to the settings in .env, with no CPU limit.
docker compose up -d --force-recreate sim >/dev/null 2>&1
echo "Done. Read $LOG"
