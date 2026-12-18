"""AI agent 'simple_agent': goes forward and turns away from objects.
Reads:  /<ROBOT_NAME>/scan     (sensor_msgs/LaserScan)
Sends:  /<ROBOT_NAME>/cmd_vel  (geometry_msgs/Twist or TwistStamped, found automatically)
Safety: the robot stops if no laser data arrived in the last SCAN_TIMEOUT seconds.
Settings (environment variables):
  ROBOT_NAME    robot to drive, for example robot1                      (default: robot1)
  SCAN_TIMEOUT  seconds; use a larger value if the simulation is slow   (default: 1.0)
  CMD_TYPE      auto, twist or stamped; see robot_interface.py          (default: auto)
"""
import math
import os
import time

from rclpy.node import Node
from rclpy.qos import qos_profile_sensor_data
from sensor_msgs.msg import LaserScan

from robot_interface import CommandSender, run_agent

SAFE_DISTANCE = 0.6   # metres: turn if an object is nearer than this
FORWARD_SPEED = 0.2   # metres per second
TURN_SPEED = 0.8      # radians per second
FRONT_ANGLE = 0.5     # radians (about 30 degrees) to the left and right of the front
SCAN_TIMEOUT = float(os.environ.get('SCAN_TIMEOUT', '1.0'))   # seconds


class SimpleAgent(Node):
    def __init__(self):
        robot = os.environ.get('ROBOT_NAME', 'robot1')
        super().__init__(f'{robot}_simple_agent')
        self.robot = robot
        self.sender = CommandSender(self, robot)
        self.create_subscription(
            LaserScan, f'/{robot}/scan', self.on_scan, qos_profile_sensor_data)
        self.front_distance = math.inf
        self.scans = 0
        self.last_scan_time = None
        self.create_timer(0.1, self.decide)   # 10 decisions each second
        self.create_timer(2.0, self.report)
        self.get_logger().info(f'Simple agent ready. robot={robot}')

    def on_scan(self, msg):
        """SENSE: find the nearest object in front of the robot."""
        nearest = math.inf
        for i, distance in enumerate(msg.ranges):
            angle = msg.angle_min + i * msg.angle_increment
            angle = math.atan2(math.sin(angle), math.cos(angle))   # keep the angle in -pi..pi
            if abs(angle) < FRONT_ANGLE and msg.range_min < distance < msg.range_max:
                nearest = min(nearest, distance)
        self.front_distance = nearest
        self.scans += 1
        self.last_scan_time = time.monotonic()

    def has_fresh_scan(self):
        return (self.last_scan_time is not None
                and time.monotonic() - self.last_scan_time <= SCAN_TIMEOUT)

    def decide(self):
        """DECIDE and ACT: three rules."""
        if not self.has_fresh_scan():
            self.sender.send(0.0, 0.0)              # no fresh laser data: stop
        elif self.front_distance < SAFE_DISTANCE:
            self.sender.send(0.0, TURN_SPEED)       # object ahead: turn on the spot
        else:
            self.sender.send(FORWARD_SPEED, 0.0)    # path is clear: go forward

    def report(self):
        if not self.has_fresh_scan():
            self.get_logger().info(f'No fresh laser data on /{self.robot}/scan. The robot waits.')
        else:
            self.get_logger().info(
                f'scans received: {self.scans}, nearest object ahead: {self.front_distance:.2f} m')


if __name__ == '__main__':
    run_agent(SimpleAgent)
