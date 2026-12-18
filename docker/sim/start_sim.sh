#!/bin/bash
# Starts the virtual screen and the browser view, then the simulation world that WORLD selects.
# Browser view: http://localhost:6080   (cloud: use the SSH tunnel, see cloud/AWS_DEPLOY.md)
# HEADLESS=1: no browser view and no Gazebo window (less CPU, for long training runs).
#             The virtual screen still starts, because the laser sensors need it to draw their data.
export DISPLAY=:1

# 1. Virtual screen.
#    Remove the lock files of an earlier run first. Without this step, the screen does not
#    start again after "docker compose restart sim".
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
Xvfb :1 -screen 0 "${SCREEN_SIZE:-1280x720}x24" >/tmp/xvfb.log 2>&1 &
#    Wait until the screen is ready (max. 30 s).
for _ in $(seq 1 30); do
    [ -S /tmp/.X11-unix/X1 ] && break
    sleep 1
done
if [ ! -S /tmp/.X11-unix/X1 ]; then
    echo "ERROR: the virtual screen (Xvfb) did not start. Log:"
    cat /tmp/xvfb.log
    exit 1
fi

if [ "${HEADLESS:-0}" = "1" ]; then
    echo "HEADLESS=1: the browser view is off."
else
    # 2. Window manager. The file /root/.fluxbox/apps makes the Gazebo window fill the screen.
    fluxbox >/tmp/fluxbox.log 2>&1 &
    # 3. VNC server with a password
    if [ "${VNC_PASSWORD:-change-me}" = "change-me" ]; then
        echo "WARNING: VNC_PASSWORD is still 'change-me'. Change it in .env."
    fi
    x11vnc -storepasswd "${VNC_PASSWORD:-change-me}" /tmp/vncpass >/dev/null 2>&1
    x11vnc -display :1 -rfbauth /tmp/vncpass -forever -shared -rfbport 5900 -bg -o /tmp/x11vnc.log
    # 4. noVNC: makes the VNC screen available in a web browser on port 6080
    websockify --web=/usr/share/novnc/ 6080 localhost:5900 >/tmp/novnc.log 2>&1 &
fi

# 5. The simulation world
source /opt/ros/jazzy/setup.bash
WORLD_FILE="/sim/launch/${WORLD:-diff_drive}.launch.py"
if [ ! -f "$WORLD_FILE" ]; then
    echo "ERROR: $WORLD_FILE does not exist. Available worlds:"
    ls /sim/launch
    exit 1
fi
echo "Starting world '${WORLD:-diff_drive}'. Browser view: http://localhost:6080"
exec ros2 launch "$WORLD_FILE"
