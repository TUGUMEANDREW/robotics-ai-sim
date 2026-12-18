"""World 'diff_drive': Gazebo example world with two vehicles (owner: Person 2).
ROS 2 names (interface contract):
  robot1 = blue vehicle:  /robot1/cmd_vel (in), /robot1/odom (out)
  robot2 = green vehicle: /robot2/cmd_vel (in), /robot2/odom (out)
The vehicles have no laser, so use circle_agent in this world.
"""
import os

from launch import LaunchDescription
from launch.actions import ExecuteProcess
from launch_ros.actions import Node


def generate_launch_description():
    headless = os.environ.get('HEADLESS', '0') == '1'
    gz_cmd = ['gz', 'sim', '-r'] + (['-s'] if headless else []) + ['diff_drive.sdf']

    gazebo = ExecuteProcess(cmd=gz_cmd, output='screen')

    # Bridge: copies messages between Gazebo and ROS 2, and renames them to the contract names.
    # "]" = ROS 2 to Gazebo, "[" = Gazebo to ROS 2
    bridge = Node(
        package='ros_gz_bridge',
        executable='parameter_bridge',
        output='screen',
        arguments=[
            '/model/vehicle_blue/cmd_vel@geometry_msgs/msg/Twist]gz.msgs.Twist',
            '/model/vehicle_green/cmd_vel@geometry_msgs/msg/Twist]gz.msgs.Twist',
            '/model/vehicle_blue/odometry@nav_msgs/msg/Odometry[gz.msgs.Odometry',
            '/model/vehicle_green/odometry@nav_msgs/msg/Odometry[gz.msgs.Odometry',
        ],
        remappings=[
            ('/model/vehicle_blue/cmd_vel', '/robot1/cmd_vel'),
            ('/model/vehicle_green/cmd_vel', '/robot2/cmd_vel'),
            ('/model/vehicle_blue/odometry', '/robot1/odom'),
            ('/model/vehicle_green/odometry', '/robot2/odom'),
        ],
    )
    return LaunchDescription([gazebo, bridge])
