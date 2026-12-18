# Simulation container with a browser view.
# Base: the ROS 2 Jazzy image that the setup kit already downloaded.
# This base image already has Gazebo Harmonic and the ros_gz packages.
FROM osrf/ros:jazzy-desktop-full

# No graphics card in Docker Desktop or on the cloud computer: draw with the CPU (Mesa llvmpipe).
# LP_NUM_THREADS=1: our test showed that more drawing threads make the simulation slower
# (they compete with the physics for the CPU).
ENV DEBIAN_FRONTEND=noninteractive \
    QT_X11_NO_MITSHM=1 \
    LIBGL_ALWAYS_SOFTWARE=1 \
    GALLIUM_DRIVER=llvmpipe \
    LP_NUM_THREADS=1

# Browser desktop (virtual screen + VNC + noVNC) and the TurtleBot3 simulation package
RUN apt-get update && apt-get install -y --no-install-recommends \
        xvfb x11vnc novnc websockify fluxbox xterm \
        ros-jazzy-nav2-minimal-tb3-sim \
    && rm -rf /var/lib/apt/lists/*

# Browser view start page: http://localhost:6080 opens the view and fits it to the browser window.
RUN echo '<meta http-equiv="refresh" content="0; url=vnc.html?autoconnect=1&resize=scale">' \
        > /usr/share/novnc/index.html

# Window manager rule: the Gazebo window fills the screen and has no title bar.
RUN mkdir -p /root/.fluxbox && printf '%s\n' \
        '[app] (name=gz-sim-gui)' '  [Maximized] {yes}' '  [Deco] {NONE}' '[end]' \
        > /root/.fluxbox/apps

COPY sim/ /sim/
COPY docker/sim/start_sim.sh /start_sim.sh
RUN chmod +x /start_sim.sh

EXPOSE 6080
CMD ["/start_sim.sh"]
