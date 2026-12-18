"""World 'arena': our own small world. A closed room with objects and two robots with lasers.
World file:  sim/worlds/arena.sdf         Robot model: sim/models/simple_robot/model.sdf
ROS 2 names (interface contract), for each robot in ROBOTS:
  /<robot>/cmd_vel (in), /<robot>/odom (out), /<robot>/scan (out)
This file is the example for the guide docs/ADD_SIMULATION_AND_AI.md.
"""
import os

from launch import LaunchDescription
from launch.actions import AppendEnvironmentVariable, ExecuteProcess
from launch_ros.actions import Node

# The robot names in sim/worlds/arena.sdf. Add a name here when you add a robot there.
ROBOTS = ['robot1', 'robot2']


def generate_launch_description():
    headless = os.environ.get('HEADLESS', '0') == '1'
    gz_cmd = ['gz', 'sim', '-r'] + (['-s'] if headless else []) + ['/sim/worlds/arena.sdf']

    # Bridge: copies messages between Gazebo and ROS 2, and renames them to the contract names.
    # "]" = ROS 2 to Gazebo, "[" = Gazebo to ROS 2
    arguments = []
    remappings = []
    for robot in ROBOTS:
        gz_cmd_vel = f'/model/{robot}/cmd_vel'
        gz_odom = f'/model/{robot}/odometry'
        gz_scan = f'/world/arena/model/{robot}/link/chassis/sensor/laser/scan'
        arguments += [
            f'{gz_cmd_vel}@geometry_msgs/msg/Twist]gz.msgs.Twist',
            f'{gz_odom}@nav_msgs/msg/Odometry[gz.msgs.Odometry',
            f'{gz_scan}@sensor_msgs/msg/LaserScan[gz.msgs.LaserScan',
        ]
        remappings += [
            (gz_cmd_vel, f'/{robot}/cmd_vel'),
            (gz_odom, f'/{robot}/odom'),
            (gz_scan, f'/{robot}/scan'),
        ]

    return LaunchDescription([
        # Tell Gazebo where the robot model is
        AppendEnvironmentVariable('GZ_SIM_RESOURCE_PATH', '/sim/models'),
        ExecuteProcess(cmd=gz_cmd, output='screen'),
        Node(package='ros_gz_bridge', executable='parameter_bridge', output='screen',
             arguments=arguments, remappings=remappings),
    ])
