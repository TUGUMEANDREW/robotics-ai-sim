"""AI agent 'square_agent': drives a square path. It needs no sensors.
It is the example of a NEW agent in the guide docs/ADD_SIMULATION_AND_AI.md:
this file was added after the Docker image was built, and it runs with no rebuild.
Sends:  /<ROBOT_NAME>/cmd_vel  (geometry_msgs/Twist or TwistStamped, found automatically)
Settings: ROBOT_NAME (default robot2)
"""
import os

from rclpy.node import Node

from robot_interface import CommandSender, run_agent

SIDE_SPEED = 0.2      # metres per second on a side of the square
SIDE_STEPS = 50       # 50 decisions x 0.1 s = 5 s for each side
TURN_SPEED = 0.5      # radians per second in a corner
TURN_STEPS = 31       # 31 decisions x 0.1 s x 0.5 rad/s = about 90 degrees


class SquareAgent(Node):
    def __init__(self):
        robot = os.environ.get('ROBOT_NAME', 'robot2')
        super().__init__(f'{robot}_square_agent')
        self.sender = CommandSender(self, robot)
        self.step = 0
        self.create_timer(0.1, self.decide)   # 10 decisions each second
        self.get_logger().info(f'Square agent ready. robot={robot}')

    def decide(self):
        if self.step < SIDE_STEPS:
            self.sender.send(SIDE_SPEED, 0.0)    # drive one side
        else:
            self.sender.send(0.0, TURN_SPEED)    # turn in the corner
        self.step = (self.step + 1) % (SIDE_STEPS + TURN_STEPS)


if __name__ == '__main__':
    run_agent(SquareAgent)
