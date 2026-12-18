#!/usr/bin/env bash
# =============================================================================
# setup_robotics_stack.sh  (version 2.0)
# OneModel Robotics AI Simulation project - software setup for
# Ubuntu 24.04 (native) or Ubuntu 24.04 in WSL2 on Windows.
#
# What it does:
#   - Checks each item. Installs it if it is missing.
#   - Updates it to a suitable version if it is installed (or too old).
#   - Tries each install or update up to 3 times. If all tries fail, it skips
#     the item and continues.
#   - Writes a report (setup_report_*.txt) and a full log (setup_log_*.log).
#   - Items run in sequence from the smallest and quickest to the largest
#     and slowest.
#
# Usage:
#   bash setup_robotics_stack.sh                  check, install and update
#   bash setup_robotics_stack.sh --check-only     check only, change nothing
#   bash setup_robotics_stack.sh --no-update      install missing items only
#   bash setup_robotics_stack.sh --skip-terraform do not install Terraform
#   bash setup_robotics_stack.sh --skip-image     do not download the ROS 2 image
#   bash setup_robotics_stack.sh --retries 2      number of tries (1-5, default 3)
# =============================================================================
set -uo pipefail

SCRIPT_VERSION="2.0"

# ---- Suitable versions ------------------------------------------------------
ROS_IMAGE="osrf/ros:jazzy-desktop-full"   # ROS 2 Jazzy + Gazebo, Ubuntu 24.04
MIN_GIT="2.34"
MIN_PYTHON="3.10"        # Ubuntu 24.04 has 3.12. The script never replaces system Python.
MIN_TERRAFORM="1.5.0"
MIN_DOCKER="24.0"
MIN_COMPOSE="2.20"
MIN_DISK_GB=25           # total free space needed
MIN_IMAGE_DISK_GB=12     # free space needed before the image download (about 6.5 GB on disk + temporary space)
MIN_RAM_GB=8

# ---- Options ----------------------------------------------------------------
CHECK_ONLY=0; NO_UPDATE=0; SKIP_TF=0; SKIP_IMAGE=0; MAX_TRIES=3
usage() { sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'; }
while [ $# -gt 0 ]; do
  case "$1" in
    --check-only)     CHECK_ONLY=1 ;;
    --no-update)      NO_UPDATE=1 ;;
    --skip-terraform) SKIP_TF=1 ;;
    --skip-image)     SKIP_IMAGE=1 ;;
    --retries)        shift; MAX_TRIES="${1:-3}" ;;
    -h|--help)        usage; exit 0 ;;
    *) echo "Unknown option: $1"; usage; exit 2 ;;
  esac
  shift
done
case "$MAX_TRIES" in [1-5]) ;; *) echo "--retries must be 1 to 5"; exit 2 ;; esac

# ---- Files: report and log --------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="$SCRIPT_DIR"
touch "$OUT_DIR/.write_test" 2>/dev/null && rm -f "$OUT_DIR/.write_test" || OUT_DIR="$HOME"
STAMP="$(date +%Y%m%d_%H%M%S)"
HOST="$(hostname 2>/dev/null || echo host)"
REPORT="$OUT_DIR/setup_report_${HOST}_${STAMP}.txt"
LOG="$OUT_DIR/setup_log_${HOST}_${STAMP}.log"
# Screen output goes to the log too (without colour codes).
exec > >(trap '' INT TERM; tee >(trap '' INT TERM; sed -u 's/\x1b\[[0-9;]*m//g' >> "$LOG")) 2>&1

# ---- Only one copy at a time --------------------------------------------------
exec 9>"/tmp/setup_robotics_stack.lock"
if ! flock -n 9; then echo "Another copy of this script runs now. Wait for it to finish."; exit 1; fi

# ---- Output helpers ---------------------------------------------------------
if [ -t 1 ] || [ -t 2 ]; then G=$'\e[32m'; Y=$'\e[33m'; R=$'\e[31m'; C=$'\e[36m'; B=$'\e[1m'; N=$'\e[0m'
else G=""; Y=""; R=""; C=""; B=""; N=""; fi
info() { printf '%s\n' "$*"; }
ok()   { printf '  %sOK%s    %s\n' "$G" "$N" "$*"; }
warn() { printf '  %sWARN%s  %s\n' "$Y" "$N" "$*"; }
bad()  { printf '  %sFAIL%s  %s\n' "$R" "$N" "$*"; }

version_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" = "$2" ]; }   # $1 >= $2

SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
USER="${USER:-$(id -un 2>/dev/null || echo user)}"
IS_WSL=0; grep -qi microsoft /proc/version 2>/dev/null && IS_WSL=1
CODENAME="$(. /etc/os-release 2>/dev/null && echo "${UBUNTU_CODENAME:-${VERSION_CODENAME:-}}")"

# ---- Report data ------------------------------------------------------------
PREFLIGHT=(); ROWS=(); SUMROWS=(); SMOKE=()
N_FAILED=0; N_ACTION=0; N_SKIP=0; N_MISSING=0; N_WARN=0; STEP=0; TOTAL=0
REPORT_DONE=0; INTERRUPTED=0; START_TIME="$(date '+%Y-%m-%d %H:%M:%S')"
pf()  { PREFLIGHT+=("$(printf '%-6s %s' "$1" "$2")"); case "$1" in PASS) ok "$2";; WARN) warn "$2"; N_WARN=$((N_WARN+1));; FAIL) bad "$2";; esac; }
row() {
  SUMROWS+=("$(printf '%-28s %s' "$1" "$5")")
  ROWS+=("$(printf '[%s] %s\n    Status : %s\n    Before : %s\n    After  : %s\n    Action : %s\n    Time   : %ss' "$STEP" "$1" "$5" "$2" "$3" "$4" "$6")")
}

# ---- Package manager helpers (wait for apt lock, retry downloads) -----------
APT_OPTS=(-y -o DPkg::Lock::Timeout=300 -o Acquire::Retries=3)
APT_UPDATED=0
apt_update()       { [ "$APT_UPDATED" -eq 1 ] && return 0; $SUDO apt-get update "${APT_OPTS[@]}" && APT_UPDATED=1; }
apt_install()      { apt_update || return 1; $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install "${APT_OPTS[@]}" "$@"; }
apt_upgrade_only() { apt_update || return 1; $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install --only-upgrade "${APT_OPTS[@]}" "$@"; }
recover_pkg_manager() {
  $SUDO dpkg --configure -a >/dev/null 2>&1
  $SUDO env DEBIAN_FRONTEND=noninteractive apt-get -f install "${APT_OPTS[@]}" >/dev/null 2>&1
  APT_UPDATED=0
}

# Use "sudo docker" until the user logs in again after joining the docker group.
docker_cmd() { if docker info >/dev/null 2>&1; then docker "$@"; else $SUDO docker "$@"; fi; }
docker_ready() { command -v docker >/dev/null && docker_cmd info >/dev/null 2>&1; }

# ---- Return codes used by install/update functions --------------------------
# 0 = done, 2 = user action needed, 5 = skipped (a need is not met),
# 6 = not applicable here (managed elsewhere), other = failure (retry)
LAST_TRIES=0; NOTE=""
with_retry() {
  local label="$1" fn="$2" n rc
  for n in $(seq 1 "$MAX_TRIES"); do
    LAST_TRIES=$n
    if [ "$n" -gt 1 ]; then
      warn "Try $n of $MAX_TRIES for $label in $((n * 10)) s ..."
      sleep $((n * 10)); recover_pkg_manager
    fi
    "$fn"; rc=$?
    case "$rc" in 0|2|5|6) return "$rc" ;; esac
    warn "Try $n of $MAX_TRIES failed (exit code $rc)."
  done
  return 1
}

# ---- One item ---------------------------------------------------------------
# process_item NAME SIZE TIME CHECK_FN INSTALL_FN UPDATE_FN
# CHECK_FN prints a detail and returns 0 OK, 1 missing, 3 too old, 4 broken.
CHECK_RC=0
process_item() {
  local name="$1" size="$2" time="$3" check="$4" install="$5" update="$6"
  local before after rc arc t0 action status fn
  STEP=$((STEP + 1)); t0=$SECONDS; LAST_TRIES=0; NOTE=""
  info ""
  info "${C}${B}[$STEP/$TOTAL] $name${N}   (download about $size, about $time)"
  before="$($check 2>/dev/null)"; CHECK_RC=$?
  case "$CHECK_RC" in
    0) ok "Found: $before" ;;
    1) warn "Missing: $before" ;;
    3) warn "Too old: $before" ;;
    *) warn "Not working: $before" ;;
  esac

  if [ "$CHECK_ONLY" -eq 1 ]; then
    if [ "$CHECK_RC" -eq 0 ]; then status="OK"; else status="MISSING/OLD/BROKEN"; N_MISSING=$((N_MISSING+1)); fi
    row "$name" "$before" "-" "check only" "$status" "$((SECONDS - t0))"; return
  fi

  if [ "$CHECK_RC" -eq 0 ]; then
    if [ "$NO_UPDATE" -eq 1 ] || [ -z "$update" ]; then
      row "$name" "$before" "$before" "none" "OK" "$((SECONDS - t0))"; return
    fi
    info "  Looking for a newer suitable version ..."
    with_retry "$name update" "$update"; rc=$?
    after="$($check 2>/dev/null)"; arc=$?
    if [ "$rc" -eq 0 ] && [ "$arc" -eq 0 ]; then
      if [ "$after" != "$before" ]; then ok "Updated: $after"; status="UPDATED"; else ok "Already the newest suitable version."; status="UP TO DATE"; fi
    elif [ "$rc" -eq 6 ]; then ok "$NOTE"; status="OK (update managed elsewhere)"
    elif [ "$arc" -eq 0 ]; then warn "Update failed after $LAST_TRIES tries. The installed version stays."; status="OK (update failed, skipped)"; N_WARN=$((N_WARN+1))
    else bad "The item does not work after the update: $after"; status="FAILED"; N_FAILED=$((N_FAILED+1))
    fi
    row "$name" "$before" "$after" "update (tries: ${LAST_TRIES})" "$status" "$((SECONDS - t0))"; return
  fi

  # Missing (1) or broken (4): install. Too old (3): update (or install).
  if [ "$CHECK_RC" -eq 3 ] && [ -n "$update" ]; then fn="$update"; action="update"; else fn="$install"; action="install"; fi
  info "  Starting $action ..."
  with_retry "$name $action" "$fn"; rc=$?
  after="$($check 2>/dev/null)"; arc=$?
  if [ "$arc" -eq 0 ]; then
    ok "Ready: $after"; [ "$action" = "update" ] && status="UPDATED" || status="INSTALLED"
  elif [ "$rc" -eq 2 ]; then status="ACTION NEEDED"; N_ACTION=$((N_ACTION+1))
  elif [ "$rc" -eq 5 ]; then warn "Skipped: $NOTE"; status="SKIPPED ($NOTE)"; N_SKIP=$((N_SKIP+1))
  else bad "Failed after $LAST_TRIES tries. Skipped. Detail: $after"; status="FAILED (skipped)"; N_FAILED=$((N_FAILED+1))
  fi
  row "$name" "$before" "$after" "$action (tries: ${LAST_TRIES})" "$status" "$((SECONDS - t0))"
}

# =============================================================================
# 1. Base tools  (< 5 MB, < 1 min)
# =============================================================================
BASE_PKGS=(ca-certificates curl gnupg lsb-release unzip)
check_base() {
  local missing=""
  for c in curl gpg lsb_release unzip; do command -v "$c" >/dev/null || missing="$missing $c"; done
  dpkg -s ca-certificates >/dev/null 2>&1 || missing="$missing ca-certificates"
  [ -z "$missing" ] && { echo "curl, gpg, ca-certificates, lsb-release, unzip"; return 0; }
  echo "missing:$missing"; return 1
}
install_base() { apt_install "${BASE_PKGS[@]}"; }
update_base()  { apt_upgrade_only "${BASE_PKGS[@]}"; }

# =============================================================================
# 2. Git  (about 10 MB, about 1 min)
# =============================================================================
check_git() {
  command -v git >/dev/null || { echo "git not installed"; return 1; }
  local v; v="$(git --version | awk '{print $3}')"
  version_ge "$v" "$MIN_GIT" || { echo "git $v (minimum $MIN_GIT)"; return 3; }
  echo "git $v"
}
install_git() { apt_install git; }
update_git()  { apt_install git; }   # installs the newest Ubuntu version

# =============================================================================
# 3. Python 3 with pip and venv  (about 20 MB, 1-2 min)
# =============================================================================
check_python() {
  command -v python3 >/dev/null || { echo "python3 not installed"; return 1; }
  local v; v="$(python3 -c 'import sys;print("%d.%d.%d"%sys.version_info[:3])')"
  version_ge "$v" "$MIN_PYTHON" || { echo "python $v (minimum $MIN_PYTHON)"; return 3; }
  python3 -m pip --version >/dev/null 2>&1 || { echo "python $v, pip missing"; return 4; }
  python3 -c 'import ensurepip' >/dev/null 2>&1 || { echo "python $v, venv missing"; return 4; }
  echo "python $v, pip, venv"
}
install_python() { apt_install python3 python3-pip python3-venv; }
update_python()  { apt_install python3 python3-pip python3-venv; }   # security updates only, same 3.x line

# =============================================================================
# 4. Terraform - optional in the brief  (about 30 MB, about 1 min)
# =============================================================================
check_terraform() {
  command -v terraform >/dev/null || { echo "terraform not installed"; return 1; }
  local v; v="$(terraform version 2>/dev/null | head -n1 | sed 's/^Terraform v//')"
  version_ge "$v" "$MIN_TERRAFORM" || { echo "terraform $v (minimum $MIN_TERRAFORM)"; return 3; }
  echo "terraform $v"
}
add_hashicorp_repo() {
  [ -f /etc/apt/sources.list.d/hashicorp.list ] && [ -s /usr/share/keyrings/hashicorp-archive-keyring.gpg ] && return 0
  curl -fsSL --retry 3 https://apt.releases.hashicorp.com/gpg \
    | $SUDO gpg --dearmor --yes -o /usr/share/keyrings/hashicorp-archive-keyring.gpg || return 1
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $CODENAME main" \
    | $SUDO tee /etc/apt/sources.list.d/hashicorp.list >/dev/null
  APT_UPDATED=0
}
install_terraform() { add_hashicorp_repo || return 1; apt_install terraform; }
update_terraform()  { install_terraform; }

# =============================================================================
# 5. Docker Engine + Compose plugin  (about 120 MB download, 3-5 min)
# =============================================================================
docker_is_desktop() { grep -qi 'docker desktop' < <(docker_cmd info --format '{{.OperatingSystem}}' 2>/dev/null); }
check_docker() {
  command -v docker >/dev/null || { echo "docker not installed"; return 1; }
  local v c
  v="$(docker --version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -n1)"
  version_ge "$v" "$MIN_DOCKER" || { echo "docker $v (minimum $MIN_DOCKER)"; return 3; }
  c="$(docker compose version --short 2>/dev/null | sed 's/^v//')"
  [ -n "$c" ] || { echo "docker $v, compose plugin missing"; return 4; }
  version_ge "$c" "$MIN_COMPOSE" || { echo "docker $v, compose $c (minimum $MIN_COMPOSE)"; return 3; }
  docker_cmd info >/dev/null 2>&1 || { echo "docker $v, compose $c, service not running"; return 4; }
  echo "docker $v, compose $c, running"
}
wsl_docker_message() {
  warn "You are in WSL2. Docker comes from Docker Desktop on Windows."
  warn "1. Run the Windows script (run_windows_setup.bat). It installs, updates and starts Docker Desktop."
  warn "2. In Docker Desktop: Settings > Resources > WSL integration > turn on Ubuntu-24.04 > Apply."
  warn "3. Close this terminal, open it again, and run this script again."
}
start_docker_service() {
  $SUDO systemctl enable --now docker >/dev/null 2>&1 || $SUDO service docker start >/dev/null 2>&1
  local _; for _ in $(seq 1 12); do docker_cmd info >/dev/null 2>&1 && return 0; sleep 5; done
  return 1
}
add_docker_repo() {
  $SUDO install -m 0755 -d /etc/apt/keyrings
  $SUDO curl -fsSL --retry 3 https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc || return 1
  $SUDO chmod a+r /etc/apt/keyrings/docker.asc
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $CODENAME stable" \
    | $SUDO tee /etc/apt/sources.list.d/docker.list >/dev/null
  APT_UPDATED=0
}
DOCKER_PKGS=(docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin)
install_docker() {
  if [ "$IS_WSL" -eq 1 ]; then wsl_docker_message; return 2; fi
  # Installed, new enough, only the service is off: start it.
  if [ "$CHECK_RC" -eq 4 ] && command -v docker >/dev/null && docker compose version >/dev/null 2>&1; then
    info "  Docker is installed. Starting the Docker service ..."
    start_docker_service; return $?
  fi
  # Remove unofficial packages that conflict with Docker Engine (Docker docs).
  local p
  for p in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do
    dpkg -s "$p" >/dev/null 2>&1 && $SUDO apt-get remove -y "$p"
  done
  add_docker_repo || return 1
  apt_install "${DOCKER_PKGS[@]}" || return 1
  start_docker_service || return 1
  if [ -n "$SUDO" ] && ! grep -qw docker < <(id -nG "$USER"); then
    $SUDO usermod -aG docker "$USER"
    warn "You are now in the 'docker' group. Log out and log in again to use docker without sudo."
  fi
}
update_docker() {
  if [ "$IS_WSL" -eq 1 ] || docker_is_desktop; then
    NOTE="Docker Desktop is updated from Windows (run_windows_setup.bat)."
    [ "$CHECK_RC" -eq 0 ] && return 6
    wsl_docker_message; return 2
  fi
  if dpkg -s docker-ce >/dev/null 2>&1; then
    add_docker_repo || return 1
    apt_install "${DOCKER_PKGS[@]}" || return 1
  elif dpkg -s docker.io >/dev/null 2>&1; then
    # Ubuntu's own Docker package: keep it, apply Ubuntu updates only.
    apt_upgrade_only docker.io || return 1
    [ "$CHECK_RC" -eq 3 ] && { install_docker || return 1; }
  else
    install_docker || return 1
  fi
  docker_ready || start_docker_service
}

# =============================================================================
# 6. ROS 2 Jazzy + Gazebo Docker image  (about 1.5-2.5 GB download, about 6.5 GB on disk, 10-40 min)
# =============================================================================
check_image() {
  docker_ready || { echo "Docker not ready"; return 1; }
  docker_cmd image inspect "$ROS_IMAGE" >/dev/null 2>&1 || { echo "$ROS_IMAGE not downloaded"; return 1; }
  local id size
  id="$(docker_cmd image inspect --format '{{.Id}}' "$ROS_IMAGE" | cut -c8-19)"
  size="$(docker_cmd image inspect --format '{{.Size}}' "$ROS_IMAGE")"
  echo "image $id, $(awk "BEGIN{printf \"%.1f\", $size/1073741824}") GB"
}
pull_image() {
  docker_ready || { NOTE="Docker is not ready"; return 5; }
  local root free
  root="$(docker_cmd info --format '{{.DockerRootDir}}' 2>/dev/null)"
  if [ -n "$root" ] && $SUDO test -d "$root"; then
    free="$($SUDO df -BG --output=avail "$root" | tail -n1 | tr -dc '0-9')"
    if [ "${free:-0}" -lt "$MIN_IMAGE_DISK_GB" ]; then NOTE="only ${free} GB free, ${MIN_IMAGE_DISK_GB} GB needed"; return 5; fi
  fi
  info "  Downloading $ROS_IMAGE. A new try continues from the last complete layer."
  docker_cmd pull "$ROS_IMAGE"
}

# =============================================================================
# Report
# =============================================================================
write_report() {
  [ "$REPORT_DONE" -eq 1 ] && return; REPORT_DONE=1
  local result
  if [ "$INTERRUPTED" -eq 1 ]; then result="STOPPED BEFORE THE END"
  elif [ "$N_FAILED" -gt 0 ]; then result="SOME ITEMS FAILED OR WERE SKIPPED"
  elif [ "$N_ACTION" -gt 0 ] || [ "$N_SKIP" -gt 0 ]; then result="ACTION NEEDED, THEN RUN AGAIN"
  elif [ "$N_MISSING" -gt 0 ]; then result="CHECK ONLY: ITEMS ARE MISSING"
  else result="ALL ITEMS READY"; fi
  {
    echo "ROBOTICS SETUP REPORT (Ubuntu/WSL2 script $SCRIPT_VERSION)"
    echo "======================================================================"
    echo "Computer : $HOST   User: ${USER:-?}"
    echo "System   : ${PRETTY_NAME:-unknown} $( [ "$IS_WSL" -eq 1 ] && echo '(WSL2)')"
    echo "Started  : $START_TIME     Ended: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Mode     : $( [ "$CHECK_ONLY" -eq 1 ] && echo 'check only' || echo 'install and update')$( [ "$NO_UPDATE" -eq 1 ] && echo ', no update'), tries: $MAX_TRIES"
    echo "RESULT   : $result"
    echo "Counts   : failed=$N_FAILED  action needed=$N_ACTION  skipped (waiting for another item)=$N_SKIP  warnings=$N_WARN"
    echo
    echo "PRE-FLIGHT CHECKS"
    echo "----------------------------------------------------------------------"
    printf '%s\n' "${PREFLIGHT[@]}"
    echo
    echo "SUMMARY (in run sequence)"
    echo "----------------------------------------------------------------------"
    printf '%-28s %s\n' "Item" "Status"
    [ "${#SUMROWS[@]}" -gt 0 ] && printf '%s\n' "${SUMROWS[@]}"
    echo
    echo "DETAILS"
    echo "----------------------------------------------------------------------"
    [ "${#ROWS[@]}" -gt 0 ] && printf '%s\n\n' "${ROWS[@]}"
    echo
    echo "SMOKE TESTS"
    echo "----------------------------------------------------------------------"
    if [ "${#SMOKE[@]}" -gt 0 ]; then printf '%s\n' "${SMOKE[@]}"; else echo "Not run"; fi
    echo
    echo "Full log: $LOG"
  } > "$REPORT"
  info ""; info "${B}REPORT${N}"; cat "$REPORT"
  info ""; info "Report saved: $REPORT"
}
on_exit() {
  [ -n "${KEEPALIVE_PID:-}" ] && kill "$KEEPALIVE_PID" 2>/dev/null
  write_report
}
trap on_exit EXIT
trap 'INTERRUPTED=1; echo; warn "Stopped by the user."; exit 130' INT TERM

# =============================================================================
# Pre-flight self-checks
# =============================================================================
info "${B}OneModel Robotics AI Simulation - software setup (script $SCRIPT_VERSION)${N}"
info "Report: $REPORT"
[ "$CHECK_ONLY" -eq 1 ] && info "Mode: check only. The script changes nothing."
info ""; info "${B}Pre-flight checks${N}"

. /etc/os-release 2>/dev/null || true
if [ "${ID:-}" != "ubuntu" ]; then pf FAIL "This script is for Ubuntu. This system is '${PRETTY_NAME:-unknown}'."; exit 1; fi
if [ "${VERSION_ID:-}" = "24.04" ]; then pf PASS "Ubuntu 24.04"; else pf WARN "Ubuntu 24.04 is recommended. This system is ${PRETTY_NAME}."; fi
[ "$IS_WSL" -eq 1 ] && pf PASS "Environment: WSL2 on Windows" || pf PASS "Environment: native Ubuntu"
case "$(uname -m)" in x86_64|aarch64) pf PASS "CPU architecture: $(uname -m)";; *) pf WARN "CPU architecture $(uname -m) is not tested.";; esac

if [ -n "$SUDO" ]; then
  if ! command -v sudo >/dev/null; then pf FAIL "sudo is not installed."; exit 1; fi
  if [ "$CHECK_ONLY" -eq 0 ]; then
    info "  Some steps need your password (sudo)."
    # Try sudo with no password first (AWS EC2: user "ubuntu" has no password), then ask.
    if sudo -n true 2>/dev/null || sudo -v; then
      pf PASS "sudo works"
      ( while kill -0 $$ 2>/dev/null; do sudo -n true 2>/dev/null; sleep 50; done ) & KEEPALIVE_PID=$!
    else pf FAIL "sudo did not accept the password."; exit 1; fi
  fi
fi

DISK_GB="$(df -BG --output=avail / | tail -n1 | tr -dc '0-9')"
[ "${DISK_GB:-0}" -ge "$MIN_DISK_GB" ] && pf PASS "Free disk: ${DISK_GB} GB" \
  || pf WARN "Free disk: ${DISK_GB} GB. ${MIN_DISK_GB} GB is recommended."
RAM_GB="$(awk '/MemTotal/{printf "%d", $2/1048576+0.5}' /proc/meminfo)"
[ "${RAM_GB:-0}" -ge "$MIN_RAM_GB" ] && pf PASS "RAM: ${RAM_GB} GB" \
  || pf WARN "RAM: ${RAM_GB} GB. Gazebo needs ${MIN_RAM_GB} GB or more (16 GB recommended)."
[ "$(date +%Y)" -ge 2025 ] && pf PASS "System clock: $(date '+%Y-%m-%d %H:%M')" \
  || pf WARN "The system clock looks wrong ($(date)). Downloads can fail. Correct the date."

reach() { local code; code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "$1" 2>/dev/null)"; [ -n "$code" ] && [ "$code" != "000" ]; }
if command -v curl >/dev/null; then
  for url in http://archive.ubuntu.com https://download.docker.com https://apt.releases.hashicorp.com https://registry-1.docker.io/v2/; do
    if reach "$url"; then pf PASS "Can reach $url"; else pf WARN "Cannot reach $url. Items that need it can fail."; fi
  done
else
  pf WARN "curl is not installed yet. The internet check is skipped (step 1 installs curl)."
fi

if grep -q . < <(dpkg --audit 2>/dev/null); then
  pf WARN "The package system has half-installed packages. The script tries to repair them."
  [ "$CHECK_ONLY" -eq 0 ] && recover_pkg_manager
else pf PASS "Package system is healthy"; fi
if command -v snap >/dev/null && snap list docker >/dev/null 2>&1; then
  pf WARN "Docker from Snap is installed. It can conflict. Remove it with: sudo snap remove docker"
fi
for t in git terraform docker; do
  paths="$(type -a -p "$t" 2>/dev/null | xargs -r -n1 readlink -f | sort -u)"
  [ "$(printf '%s' "$paths" | grep -c .)" -gt 1 ] && pf WARN "More than one '$t' is on PATH: $(echo "$paths" | tr '\n' ' ')"
done

TOTAL=4; [ "$SKIP_TF" -eq 0 ] && TOTAL=$((TOTAL + 1)); [ "$SKIP_IMAGE" -eq 0 ] && TOTAL=$((TOTAL + 1))

# =============================================================================
# Items, in sequence from the smallest and quickest to the largest and slowest
# =============================================================================
process_item "Base tools"                 "5 MB"       "1 min"     check_base      install_base      update_base
process_item "Git"                        "10 MB"      "1 min"     check_git       install_git       update_git
process_item "Python 3 + pip + venv"      "20 MB"      "1-2 min"   check_python    install_python    update_python
[ "$SKIP_TF" -eq 0 ] && \
process_item "Terraform (optional)"       "30 MB"      "1 min"     check_terraform install_terraform update_terraform
process_item "Docker Engine + Compose"    "120 MB"     "3-5 min"   check_docker    install_docker    update_docker
[ "$SKIP_IMAGE" -eq 0 ] && \
process_item "ROS 2 Jazzy + Gazebo image" "1.5-2.5 GB" "10-40 min" check_image     pull_image        pull_image

# =============================================================================
# Smoke tests
# =============================================================================
if [ "$CHECK_ONLY" -eq 0 ]; then
  info ""; info "${B}Smoke tests${N}"
  if docker_ready; then
    if docker_cmd run --rm hello-world >/dev/null 2>&1; then ok "Docker runs a test container."; SMOKE+=("PASS   docker run hello-world")
    else bad "Docker cannot run a test container."; SMOKE+=("FAIL   docker run hello-world"); N_FAILED=$((N_FAILED+1)); fi
    if docker_cmd image inspect "$ROS_IMAGE" >/dev/null 2>&1; then
      out="$(docker_cmd run --rm "$ROS_IMAGE" bash -c 'source /opt/ros/jazzy/setup.bash && echo "ROS_DISTRO=$ROS_DISTRO" && if command -v gz >/dev/null; then echo "GZ=$(gz sim --versions 2>/dev/null | head -n1)"; else echo "GZ=missing"; fi' 2>&1)"
      if grep -q 'ROS_DISTRO=jazzy' <<<"$out"; then ok "ROS 2 Jazzy starts in the container."; SMOKE+=("PASS   ROS 2 Jazzy starts in $ROS_IMAGE")
      else bad "ROS 2 does not start in the container."; SMOKE+=("FAIL   ROS 2 in $ROS_IMAGE: $out"); N_FAILED=$((N_FAILED+1)); fi
      if grep -q 'GZ=missing' <<<"$out"; then warn "Gazebo (gz) is not in the image."; SMOKE+=("WARN   Gazebo (gz) not found in the image")
      else gz_v="$(echo "$out" | sed -n 's/^GZ=//p')"; ok "Gazebo found: ${gz_v:-version not shown}"; SMOKE+=("PASS   Gazebo found: ${gz_v:-version not shown}"); fi
    fi
  else
    warn "Docker is not ready. Smoke tests skipped."; SMOKE+=("SKIP   Docker is not ready")
  fi
fi

# =============================================================================
# Exit code: 0 ready, 1 failed/skipped items, 3 action needed, 4 check-only found gaps
# =============================================================================
if   [ "$N_FAILED" -gt 0 ]; then exit 1
elif [ "$N_ACTION" -gt 0 ] || [ "$N_SKIP" -gt 0 ]; then exit 3
elif [ "$N_MISSING" -gt 0 ]; then exit 4
else exit 0; fi
