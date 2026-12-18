"""AI agent 'circle_agent': drives in a circle. It needs no sensors.
It shows that a second, different AI uses the same robot interface.
This is the shortest possible agent. Copy it to make a new agent.
Sends:  /<ROBOT_NAME>/cmd_vel  (geometry_msgs/Twist or TwistStamped, found automatically)
Settings: ROBOT_NAME (default robot2), CMD_TYPE (auto, twist or stamped; default auto)
"""
import os

from rclpy.node import Node

from robot_interface import CommandSender, run_agent

LINEAR_SPEED = 0.3    # metres per second
TURN_SPEED = 0.4      # radians per second


class CircleAgent(Node):
    def __init__(self):
        robot = os.environ.get('ROBOT_NAME', 'robot2')
        super().__init__(f'{robot}_circle_agent')
        self.sender = CommandSender(self, robot)
        self.create_timer(0.1, self.decide)   # 10 decisions each second
        self.get_logger().info(f'Circle agent ready. robot={robot}')

    def decide(self):
        self.sender.send(LINEAR_SPEED, TURN_SPEED)


if __name__ == '__main__':
    run_agent(CircleAgent)
