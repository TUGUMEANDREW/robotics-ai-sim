"""Logic tests for the agents and the stand-in robot. They need no ROS 2 and no Docker.
The folder stubs/ has small stand-ins for rclpy and the message types.

Run:   python3 tests/offline/run_agent_tests.py
The last line must be: ALL TESTS PASSED
"""
import importlib.util
import math
import os
import sys
import time
from pathlib import Path

sys.dont_write_bytecode = True   # the tests leave no __pycache__ folders in the project

HERE = Path(__file__).resolve().parent
REPO = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else HERE.parent.parent
sys.path.insert(0, str(HERE / 'stubs'))
sys.path.insert(0, str(REPO / 'agents'))

# A clock that the tests control: one "tick" moves the time 0.1 s forward.
NOW = [1000.0]
time.monotonic = lambda: NOW[0]
time._advance = lambda seconds: NOW.__setitem__(0, NOW[0] + seconds)
time.sleep = time._advance

import rclpy                          # noqa: E402  (the stand-in from stubs/)
from rclpy import node as stub        # noqa: E402

ROBOT_FILE = REPO / 'stand_in_robot' / 'fake_robot.py'
AGENTS = REPO / 'agents'
CMD_TOPIC = '/robot3/cmd_vel'
os.environ['ROBOT_NAME'] = 'robot3'


def load(path):
    """Load one Python file as a new module."""
    spec = importlib.util.spec_from_file_location(path.stem, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def new_world():
    """Remove all publishers, subscribers and timers of the test before."""
    stub.REG.update({'pubs': {}, 'subs': {}, 'timers': [], 'graph': {}})
    sys.modules.pop('robot_interface', None)


def tick(count):
    """Move the time forward and call each 10 Hz timer, 'count' times."""
    for _ in range(count):
        time._advance(0.1)
        for period, callback in list(stub.REG['timers']):
            if abs(period - 0.1) < 1e-9:
                callback()


def last_command():
    return stub.REG['pubs'][CMD_TOPIC].msgs[-1]


def test_agent_finds_the_command_type(robot_type):
    new_world()
    os.environ['CMD_TYPE'] = robot_type               # the robot uses this type
    robot = load(ROBOT_FILE).StandInRobot()
    os.environ['CMD_TYPE'] = 'auto'                   # the agent must find it
    agent = load(AGENTS / 'simple_agent.py').SimpleAgent()
    assert agent.sender.cmd_type == robot_type
    # Drive for 300 s. The robot must move a long way and must stay inside the room.
    distance, max_x, x, y = 0.0, 0.0, robot.x, robot.y
    for _ in range(3000):
        tick(1)
        distance += math.hypot(robot.x - x, robot.y - y)
        x, y, max_x = robot.x, robot.y, max(max_x, abs(robot.x))
    assert distance > 20 and max_x < 1.8
    print(f'PASS  robot uses {robot_type}: agent found it; drove {distance:.0f} m; stayed in the room')


def test_robot_stops_without_commands():
    new_world()
    os.environ['CMD_TYPE'] = 'auto'
    robot = load(ROBOT_FILE).StandInRobot()
    load(AGENTS / 'circle_agent.py').CircleAgent()
    tick(20)
    assert robot.speed > 0
    # The agent "dies": keep only the timers of the robot.
    stub.REG['timers'] = [t for t in stub.REG['timers'] if t[1].__self__ is robot]
    tick(6)
    x = robot.x
    tick(10)
    assert robot.speed == 0 and robot.x == x
    print('PASS  watchdog: the stand-in robot stops 0.5 s after the last command')


def test_agent_stops_without_laser_data():
    new_world()
    os.environ['CMD_TYPE'] = 'twist'
    agent = load(AGENTS / 'simple_agent.py').SimpleAgent()
    tick(5)
    assert last_command().linear.x == 0, 'no scan yet: the agent must not move'

    class Scan:                        # a laser scan with no object near the robot
        ranges = [3.0] * 360
        angle_min, angle_increment = -math.pi, 2 * math.pi / 360
        range_min, range_max = 0.1, 3.5
    agent.on_scan(Scan())
    tick(1)
    assert last_command().linear.x > 0, 'fresh scan, clear path: the agent must go forward'
    tick(15)
    assert last_command().linear.x == 0, 'scan is 1.5 s old: the agent must stop'
    print('PASS  safety: simple_agent moves only with fresh laser data')


def test_agent_uses_twist_if_no_robot_appears():
    new_world()
    os.environ['CMD_TYPE'] = 'auto'
    os.environ['CMD_TYPE_WAIT'] = '5'
    start = NOW[0]
    agent = load(AGENTS / 'circle_agent.py').CircleAgent()
    assert agent.sender.cmd_type == 'twist' and NOW[0] - start >= 5
    print('PASS  no robot: the agent waits CMD_TYPE_WAIT seconds, then uses Twist')


def test_agent_stops_the_robot_when_it_ends():
    new_world()
    os.environ['CMD_TYPE'] = 'twist'
    interface = load(AGENTS / 'robot_interface.py')
    sys.modules['robot_interface'] = interface
    circle = load(AGENTS / 'circle_agent.py')

    def spin_then_stop(node):          # 2 s of driving, then "docker stop"
        tick(20)
        raise KeyboardInterrupt
    rclpy.spin = spin_then_stop
    interface.run_agent(circle.CircleAgent)
    commands = stub.REG['pubs'][CMD_TOPIC].msgs
    assert commands[-2].linear.x > 0 and commands[-1].linear.x == 0 and commands[-1].angular.z == 0
    print('PASS  agent end: the last command is "stop"')


if __name__ == '__main__':
    test_agent_finds_the_command_type('twist')
    test_agent_finds_the_command_type('stamped')
    test_robot_stops_without_commands()
    test_agent_stops_without_laser_data()
    test_agent_uses_twist_if_no_robot_appears()
    test_agent_stops_the_robot_when_it_ends()
    print('ALL TESTS PASSED')
