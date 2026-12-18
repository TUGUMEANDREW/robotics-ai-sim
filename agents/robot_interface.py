"""Shared helper for all AI agents. A new agent uses these two things:

  CommandSender   sends movement commands to one robot.
  run_agent       starts the agent, and stops the robot when the agent ends.

The type of /<robot>/cmd_vel can be Twist or TwistStamped. The type depends on the world.
Settings (environment variables):
  CMD_TYPE=auto (default)  the agent asks ROS 2 which type the robot uses, and uses the same type.
  CMD_TYPE=twist|stamped   the agent uses this type.
  CMD_TYPE_WAIT=180        maximum seconds to wait for the robot to appear (auto only).
"""
import os
import signal
import time

import rclpy
from geometry_msgs.msg import Twist, TwistStamped
from rclpy.signals import SignalHandlerOptions

TWIST = 'geometry_msgs/msg/Twist'
TWIST_STAMPED = 'geometry_msgs/msg/TwistStamped'


def detect_cmd_type(node, topic):
    """Return 'twist' or 'stamped' for the command topic of the robot."""
    setting = os.environ.get('CMD_TYPE', 'auto').lower()
    if setting in ('twist', 'stamped'):
        return setting
    wait = float(os.environ.get('CMD_TYPE_WAIT', '180'))
    deadline = time.monotonic() + wait
    next_message = 0.0
    while time.monotonic() < deadline:
        for name, types in node.get_topic_names_and_types():
            if name == topic:
                if TWIST_STAMPED in types:
                    return 'stamped'
                if TWIST in types:
                    return 'twist'
        if time.monotonic() >= next_message:
            node.get_logger().info(f'Waiting for the robot to announce {topic} ...')
            next_message = time.monotonic() + 10.0
        rclpy.spin_once(node, timeout_sec=0.5)
    node.get_logger().warning(f'{topic} not found after {wait:.0f} s. Using Twist.')
    return 'twist'


class CommandSender:
    """Sends speed commands to /<robot>/cmd_vel with the message type that the robot uses."""

    def __init__(self, node, robot):
        topic = f'/{robot}/cmd_vel'
        self.node = node
        self.cmd_type = detect_cmd_type(node, topic)
        msg_type = TwistStamped if self.cmd_type == 'stamped' else Twist
        self.publisher = node.create_publisher(msg_type, topic, 10)
        node.get_logger().info(f'Sending {msg_type.__name__} messages on {topic}')

    def send(self, linear_x, angular_z):
        """linear_x = forward speed (m/s). angular_z = turn speed (rad/s, positive = left)."""
        cmd = Twist()
        cmd.linear.x = float(linear_x)
        cmd.angular.z = float(angular_z)
        if self.cmd_type == 'stamped':
            out = TwistStamped()
            out.header.stamp = self.node.get_clock().now().to_msg()
            out.twist = cmd
            self.publisher.publish(out)
        else:
            self.publisher.publish(cmd)


def run_agent(agent_class):
    """Run one agent until someone stops it. Then send a stop command to the robot.

    A simulated robot continues with its last command. Thus an agent must stop its robot
    before the agent ends ("docker compose stop" or Ctrl+C).
    The agent class must be a ROS 2 Node with a CommandSender in "self.sender".
    """
    # We handle the stop signals ourselves, so that ROS 2 still works for the last command.
    rclpy.init(signal_handler_options=SignalHandlerOptions.NO)
    signal.signal(signal.SIGTERM, signal.default_int_handler)   # docker stop -> KeyboardInterrupt
    node = None
    try:
        node = agent_class()
        rclpy.spin(node)
    except KeyboardInterrupt:
        if node is not None:
            node.sender.send(0.0, 0.0)
            time.sleep(0.2)   # give the message time to leave
            node.get_logger().info('Agent stopped. Stop command sent to the robot.')
    finally:
        rclpy.shutdown()
