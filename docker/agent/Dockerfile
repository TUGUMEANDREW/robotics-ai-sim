# Container for the AI agents and the stand-in robot (owner: Person 3)
# Base: the same ROS 2 Jazzy image as the simulation (no extra download).
FROM osrf/ros:jazzy-desktop-full

ENV PYTHONUNBUFFERED=1
COPY agents/ /agents/
COPY stand_in_robot/ /stand_in_robot/
# The base image runs /ros_entrypoint.sh, which loads ROS 2 before each command.
