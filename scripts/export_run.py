"""Change one test recording (a ROS 2 "bag") into files that a data analyst can use.

It runs inside the sim container (scripts/record_test.sh starts it).
Usage:  python3 /scripts/export_run.py /tests/run_<date>_<time>

Output files in the run folder:
  odom.csv      time_s, robot, x, y, speed        positions (what each robot did)
  cmd_vel.csv   time_s, robot, linear_x, angular_z  commands (what each AI agent decided)
  scan.csv      time_s, robot, nearest_m          nearest object in each laser scan (what the agent saw)
  path.png      the path of each robot, seen from above (odometry: measured from its start point)
  summary.txt   one line of numbers for each robot

Example with pandas:   df = pandas.read_csv('odom.csv'); df.groupby('robot').speed.mean()
"""
import csv
import math
import sys
from pathlib import Path

import matplotlib
matplotlib.use('Agg')            # draw to a file; no screen is necessary
import matplotlib.pyplot as plt
import rosbag2_py
from rclpy.serialization import deserialize_message
from rosidl_runtime_py.utilities import get_message


def read_bag(folder):
    """Give (topic, message, time in seconds from the start) for each message in the recording."""
    reader = rosbag2_py.SequentialReader()
    reader.open(rosbag2_py.StorageOptions(uri=str(folder)), rosbag2_py.ConverterOptions('', ''))
    types = {topic.name: get_message(topic.type) for topic in reader.get_all_topics_and_types()}
    start = None
    while reader.has_next():
        topic, data, time_ns = reader.read_next()
        start = time_ns if start is None else start
        yield topic, deserialize_message(data, types[topic]), (time_ns - start) / 1e9


def main(folder):
    odom, cmd, scan = [], [], []
    for topic, msg, t in read_bag(folder):
        _, robot, kind = topic.split('/')            # '/robot1/odom' -> 'robot1', 'odom'
        if kind == 'odom':
            odom.append((round(t, 3), robot, msg.pose.pose.position.x,
                         msg.pose.pose.position.y, msg.twist.twist.linear.x))
        elif kind == 'cmd_vel':
            twist = getattr(msg, 'twist', msg)       # TwistStamped has the Twist inside
            cmd.append((round(t, 3), robot, twist.linear.x, twist.angular.z))
        elif kind == 'scan':
            good = [r for r in msg.ranges if msg.range_min < r < msg.range_max]
            scan.append((round(t, 3), robot, min(good) if good else ''))

    tables = {'odom.csv': (('time_s', 'robot', 'x', 'y', 'speed'), odom),
              'cmd_vel.csv': (('time_s', 'robot', 'linear_x', 'angular_z'), cmd),
              'scan.csv': (('time_s', 'robot', 'nearest_m'), scan)}
    for name, (header, rows) in tables.items():
        with open(folder / name, 'w', newline='') as file:
            csv.writer(file).writerows([header] + rows)

    # Path plot and summary, one robot at a time
    lines = [f'Test run: {folder.name}',
             'robot   positions  commands  scans  distance_m  nearest_object_m']
    plt.figure(figsize=(6, 6))
    for robot in sorted({row[1] for row in odom + cmd + scan}):
        xs = [row[2] for row in odom if row[1] == robot]
        ys = [row[3] for row in odom if row[1] == robot]
        distance = sum(math.hypot(xs[i + 1] - xs[i], ys[i + 1] - ys[i]) for i in range(len(xs) - 1))
        nearest = [row[2] for row in scan if row[1] == robot and row[2] != '']
        nearest_text = f'{min(nearest):.2f}' if nearest else 'no laser'
        lines.append(f'{robot}  {len(xs):9d}  {sum(r[1] == robot for r in cmd):8d}  '
                     f'{sum(r[1] == robot for r in scan):5d}  {distance:10.2f}  {nearest_text}')
        if xs:
            plt.plot(xs, ys, label=robot)
            plt.plot(xs[0], ys[0], 'o', color='black')    # black dot = start
    plt.axis('equal')
    plt.grid(True)
    plt.xlabel('x (m)')
    plt.ylabel('y (m)')
    plt.title(f'Robot paths, each from its own start point - {folder.name}')
    plt.legend()
    plt.savefig(folder / 'path.png', dpi=120)
    (folder / 'summary.txt').write_text('\n'.join(lines) + '\n')
    print('\n'.join(lines))


if __name__ == '__main__':
    main(Path(sys.argv[1]))
