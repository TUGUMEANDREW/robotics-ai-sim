"""Test world 'shapes': a Gazebo example world with no robots.
Use it only to test the browser view (step D1)."""
from launch import LaunchDescription
from launch.actions import ExecuteProcess


def generate_launch_description():
    return LaunchDescription([
        ExecuteProcess(cmd=['gz', 'sim', '-r', 'shapes.sdf'], output='screen'),
    ])
