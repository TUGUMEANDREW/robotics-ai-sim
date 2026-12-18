"""Stand-in robot: acts like the driver software of a real robot (owner: Person 3).
We have no robot hardware. This program receives the same commands and sends the same
kind of data as a real ROS 2 robot. It is a robot in a square room (4 m x 4 m).
Reads:  /<ROBOT_NAME>/cmd_vel  (geometry_msgs/Twist; TwistStamped if CMD_TYPE=stamped)
Sends:  /<ROBOT_NAME>/odom     (nav_msgs/Odometry)   position and speed
        /<ROBOT_NAME>/scan     (sensor_msgs/LaserScan) distances to the walls
Safety: like a real robot driver, the robot stops if no command arrived in the last 0.5 s.
Settings: ROBOT_NAME (default robot3), CMD_TYPE (stamped = TwistStamped, any other value = Twist)
"""
import math
import os
import time

import rclpy
from geometry_msgs.msg import Twist, TwistStamped
from nav_msgs.msg import Odometry
from rclpy.executors import ExternalShutdownException
from rclpy.node import Node
from sensor_msgs.msg import LaserScan

ROOM_HALF_SIZE = 2.0   # metres: walls at x = +-2 and y = +-2
ROBOT_RADIUS = 0.2     # metres: the robot stops this far from a wall
SCAN_RAYS = 360
SCAN_MAX = 3.5         # metres
STEP_TIME = 0.1        # seconds (10 updates each second)
CMD_TIMEOUT = 0.5      # seconds: stop if no command arrived in this time (watchdog)


class StandInRobot(Node):
    def __init__(self):
        robot = os.environ.get('ROBOT_NAME', 'robot3')
        super().__init__(f'{robot}_stand_in_robot')
        self.robot_name = robot
        stamped = os.environ.get('CMD_TYPE', 'auto').lower() == 'stamped'
        if stamped:
            self.create_subscription(TwistStamped, f'/{self.robot_name}/cmd_vel',
                                     lambda msg: self.on_cmd(msg.twist), 10)
        else:
            self.create_subscription(Twist, f'/{self.robot_name}/cmd_vel', self.on_cmd, 10)
        self.odom_pub = self.create_publisher(Odometry, f'/{self.robot_name}/odom', 10)
        self.scan_pub = self.create_publisher(LaserScan, f'/{self.robot_name}/scan', 10)
        self.x = self.y = self.yaw = 0.0
        self.speed = self.turn = 0.0
        self.commands = 0
        self.last_cmd_time = None
        self.create_timer(STEP_TIME, self.step)
        self.create_timer(2.0, self.report)
        self.get_logger().info(f'Stand-in robot "{self.robot_name}" is ready.')

    def on_cmd(self, twist):
        self.speed = twist.linear.x
        self.turn = twist.angular.z
        self.commands += 1
        self.last_cmd_time = time.monotonic()

    def step(self):
        # Watchdog: no new command for CMD_TIMEOUT seconds -> stop
        if self.last_cmd_time is None or time.monotonic() - self.last_cmd_time > CMD_TIMEOUT:
            self.speed = self.turn = 0.0
        # Move the robot. It does not go through the walls.
        self.yaw = math.atan2(math.sin(self.yaw + self.turn * STEP_TIME),
                              math.cos(self.yaw + self.turn * STEP_TIME))
        new_x = self.x + self.speed * math.cos(self.yaw) * STEP_TIME
        new_y = self.y + self.speed * math.sin(self.yaw) * STEP_TIME
        limit = ROOM_HALF_SIZE - ROBOT_RADIUS
        if abs(new_x) < limit and abs(new_y) < limit:
            self.x, self.y = new_x, new_y
        now = self.get_clock().now().to_msg()
        self.odom_pub.publish(self.make_odom(now))
        self.scan_pub.publish(self.make_scan(now))

    def make_odom(self, stamp):
        odom = Odometry()
        odom.header.stamp = stamp
        odom.header.frame_id = f'{self.robot_name}/odom'
        odom.child_frame_id = f'{self.robot_name}/base_link'
        odom.pose.pose.position.x = self.x
        odom.pose.pose.position.y = self.y
        odom.pose.pose.orientation.z = math.sin(self.yaw / 2.0)
        odom.pose.pose.orientation.w = math.cos(self.yaw / 2.0)
        odom.twist.twist.linear.x = self.speed
        odom.twist.twist.angular.z = self.turn
        return odom

    def make_scan(self, stamp):
        scan = LaserScan()
        scan.header.stamp = stamp
        scan.header.frame_id = f'{self.robot_name}/base_scan'
        scan.angle_min = -math.pi
        scan.angle_max = math.pi
        scan.angle_increment = 2.0 * math.pi / SCAN_RAYS
        scan.range_min = 0.12
        scan.range_max = SCAN_MAX
        scan.ranges = [self.distance_to_wall(scan.angle_min + i * scan.angle_increment)
                       for i in range(SCAN_RAYS)]
        return scan

    def distance_to_wall(self, ray_angle):
        angle = self.yaw + ray_angle
        dx, dy = math.cos(angle), math.sin(angle)
        hits = []
        if dx > 1e-9:
            hits.append((ROOM_HALF_SIZE - self.x) / dx)
        if dx < -1e-9:
            hits.append((-ROOM_HALF_SIZE - self.x) / dx)
        if dy > 1e-9:
            hits.append((ROOM_HALF_SIZE - self.y) / dy)
        if dy < -1e-9:
            hits.append((-ROOM_HALF_SIZE - self.y) / dy)
        return float(min(min(hits), SCAN_MAX))

    def report(self):
        self.get_logger().info(
            f'commands received: {self.commands}, position x={self.x:.2f} y={self.y:.2f}')


def main():
    rclpy.init()
    node = StandInRobot()
    try:
        rclpy.spin(node)
    except (KeyboardInterrupt, ExternalShutdownException):
        pass
    finally:
        node.destroy_node()
        if rclpy.ok():
            rclpy.shutdown()


if __name__ == '__main__':
    main()
