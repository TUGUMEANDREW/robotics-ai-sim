"""World 'sandbox': TurtleBot3 sandbox world with two TurtleBot3 Waffle robots (owner: Person 2).
Each robot has a laser sensor. Namespaces: robot1, robot2.
Based on the Nav2 TurtleBot3 simulation launch files for ROS 2 Jazzy (Apache-2.0).
Check after start: /robot1/scan, /robot1/cmd_vel, /robot1/odom (and the same for robot2).
Settings (environment variables):
  HEADLESS=1       no Gazebo window (the world file also leaves out the GUI scene broadcaster)
  SPAWN_DELAY=10   seconds to wait after the Gazebo server starts, before the robots are added
"""
import os
import tempfile
from pathlib import Path

from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import (AppendEnvironmentVariable, ExecuteProcess,
                            IncludeLaunchDescription, OpaqueFunction,
                            RegisterEventHandler, TimerAction)
from launch.event_handlers import OnProcessExit, OnShutdown
from launch.launch_description_sources import PythonLaunchDescriptionSource

# Names and start positions of the robots. Add a line to add a robot.
# scripts/reset_world.sh uses the same positions.
ROBOTS = [
    {'name': 'robot1', 'x': '-2.0', 'y': '-0.5'},
    {'name': 'robot2', 'x': '-2.0', 'y': '0.5'},
]


def _remove_file(path):
    if os.path.exists(path):
        os.remove(path)


def generate_launch_description():
    sim_dir = get_package_share_directory('nav2_minimal_tb3_sim')
    world_xacro = os.path.join(sim_dir, 'worlds', 'tb3_sandbox.sdf.xacro')
    robot_sdf = os.path.join(sim_dir, 'urdf', 'gz_waffle.sdf.xacro')
    world_sdf = tempfile.mktemp(prefix='sandbox_', suffix='.sdf')
    headless = os.environ.get('HEADLESS', '0') == '1'
    spawn_delay = float(os.environ.get('SPAWN_DELAY', '10'))

    # 1. Make the world file from the xacro template
    make_world = ExecuteProcess(
        cmd=['xacro', '-o', world_sdf, f'headless:={headless}', world_xacro], output='screen')

    # 2. After the world file exists: start the Gazebo server and (if not headless) the Gazebo window
    after_world = [ExecuteProcess(cmd=['gz', 'sim', '-r', '-s', world_sdf], output='screen')]
    if not headless:
        after_world.append(ExecuteProcess(cmd=['gz', 'sim', '-g'], output='screen'))

    # 3. Wait until the server has loaded the world, then add the robots
    spawn_robots = []
    for robot in ROBOTS:
        spawn_robots.append(IncludeLaunchDescription(
            PythonLaunchDescriptionSource(os.path.join(sim_dir, 'launch', 'spawn_tb3.launch.py')),
            launch_arguments={
                'namespace': robot['name'],
                'use_sim_time': 'True',
                'robot_name': robot['name'],
                'robot_sdf': robot_sdf,
                'x_pose': robot['x'],
                'y_pose': robot['y'],
                'z_pose': '0.01',
                'roll': '0.0',
                'pitch': '0.0',
                'yaw': '0.0',
            }.items()))
    after_world.append(TimerAction(period=spawn_delay, actions=spawn_robots))

    return LaunchDescription([
        AppendEnvironmentVariable('GZ_SIM_RESOURCE_PATH', os.path.join(sim_dir, 'models')),
        AppendEnvironmentVariable('GZ_SIM_RESOURCE_PATH', str(Path(sim_dir).parent.resolve())),
        make_world,
        RegisterEventHandler(OnProcessExit(target_action=make_world, on_exit=after_world)),
        RegisterEventHandler(OnShutdown(on_shutdown=[
            OpaqueFunction(function=lambda _context: _remove_file(world_sdf))])),
    ])
