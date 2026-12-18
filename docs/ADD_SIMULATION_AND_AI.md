# Guide 3: How to add a new simulation and a new AI agent

> Deliverable 3 of the brief: "Documentation for how to add new simulations and AI".
> The text uses ASD-STE100 (Simplified Technical English) where possible.
> **What we tested on 11 Dec 2026:** sections 2, 3 and 5. We added a new agent with no rebuild (section 2). We made the world `arena` with the method of section 3. We used the test tools (section 5). We did not test section 4 (a third robot). See [the delivery checklist](DELIVERY_CHECKLIST.md).

## Contents

1. [The one rule: the interface contract](#1-the-one-rule-the-interface-contract)
2. [Add an AI agent](#2-add-an-ai-agent)
3. [Add a simulation (a world)](#3-add-a-simulation-a-world)
4. [Add a robot to a world](#4-add-a-robot-to-a-world)
5. [Train and test an AI: reset, record, compare](#5-train-and-test-an-ai-reset-record-compare)
6. [Checks before you share your change](#6-checks-before-you-share-your-change)

## 1. The one rule: the interface contract

All parts agree on a small set of names. A new world or a new agent works with the other parts if it uses these names. **Comparison from the data world:** the contract is like a table schema. If each pipeline writes the same column names and types, each report can read the table.

| Item | Value | Direction |
| --- | --- | --- |
| Robot names | `robot1`, `robot2` (simulation), `robot3` (stand-in robot) | — |
| Command topic | `/<robot>/cmd_vel` — `geometry_msgs/msg/Twist` | Agent → robot |
| Laser topic | `/<robot>/scan` — `sensor_msgs/msg/LaserScan` | Robot → agent |
| Position topic | `/<robot>/odom` — `nav_msgs/msg/Odometry` | Robot → agent |
| `ROS_DOMAIN_ID` | `30` in all containers | — |
| `FASTDDS_BUILTIN_TRANSPORTS` | `UDPv4` in all containers | — |

```mermaid
flowchart LR
    AG["AI agent<br/>agents/your_agent.py"] -->|"/robotN/cmd_vel<br/>speed command"| RB["Robot<br/>simulated, stand-in or real"]
    RB -->|"/robotN/scan<br/>laser distances"| AG
    RB -->|"/robotN/odom<br/>position"| AG
```

*Figure 1 — The contract: three named channels for each robot.*

## 2. Add an AI agent

An agent is one Python file in the folder `agents/`. Docker Compose mounts this folder into the agent containers. Thus a new file works **with no rebuild**.

**Tested example:** we added `agents/square_agent.py` after we built the Docker image. It ran at once with the command in step 4.

| Step | What to do | Command or text |
| --- | --- | --- |
| 1 | Copy the shortest agent | `cp agents/circle_agent.py agents/my_agent.py` |
| 2 | Change the class name and the node name | `class MyAgent(Node)` and `super().__init__(f'{robot}_my_agent')` |
| 3 | Write your logic in `decide()` | `self.sender.send(forward_speed, turn_speed)` |
| 4 | Start it for robot 2 (no rebuild) | `AGENT2=my_agent docker compose up -d` |
| 5 | Read its log | `docker compose logs -f agent2` |

**The three parts of each agent:**

```python
from robot_interface import CommandSender, run_agent

class MyAgent(Node):
    def __init__(self):
        robot = os.environ.get('ROBOT_NAME', 'robot1')
        super().__init__(f'{robot}_my_agent')
        self.sender = CommandSender(self, robot)      # 1. the sender finds the message type
        self.create_timer(0.1, self.decide)           # 2. decide 10 times each second

    def decide(self):
        self.sender.send(0.2, 0.0)                    # 3. forward 0.2 m/s, no turn

if __name__ == '__main__':
    run_agent(MyAgent)                                # starts the agent; stops the robot at the end
```

**Rules for a new agent:**

- Use `CommandSender` and `run_agent` from `agents/robot_interface.py`. Do not make your own publisher for `cmd_vel`.
- To use the laser, copy the `create_subscription(LaserScan, ...)` line and the `on_scan` function from `agents/simple_agent.py`.
- Stop the robot if your sensor data is old (see `has_fresh_scan` in `simple_agent.py`).
- To make the choice permanent, set `AGENT1=` or `AGENT2=` in the file `.env`.

**The agents that are in the project:**

| File | What it does | Sensor | Lines of logic |
| --- | --- | --- | --- |
| `circle_agent.py` | Drives in a circle | None | 1 |
| `square_agent.py` | Drives a square path | None | 5 |
| `simple_agent.py` | Goes forward; turns if an object is nearer than 0.6 m; stops if it has no fresh laser data | Laser | 6 |

## 3. Add a simulation (a world)

A world is one launch file `sim/launch/<name>.launch.py`. The setting `WORLD=<name>` selects it. Docker Compose mounts the folder `sim/` into the `sim` container. Thus a new world also works **with no rebuild**.

**Worked example in the project:** the world `arena` is our own world. Read its three files before you make a new world.

| File | Role |
| --- | --- |
| `sim/worlds/arena.sdf` | The world: walls, objects, light, and the list of robots |
| `sim/models/simple_robot/model.sdf` | One robot model: body, 2 wheels, laser, drive system |
| `sim/launch/arena.launch.py` | Starts Gazebo with the world, and starts the bridge |

```mermaid
flowchart LR
    W["World file (.sdf)<br/>walls, objects, robots"] --> GZ["Gazebo<br/>physics + sensors"]
    GZ <-->|"Gazebo topic names<br/>/model/robot1/cmd_vel ..."| BR["Bridge<br/>ros_gz_bridge"]
    BR <-->|"Contract names<br/>/robot1/cmd_vel ..."| ROS["ROS 2<br/>agents"]
```

*Figure 2 — The bridge changes the Gazebo names into the contract names.*

**Procedure:**

1. Copy the example: `cp sim/launch/arena.launch.py sim/launch/my_world.launch.py` and `cp sim/worlds/arena.sdf sim/worlds/my_world.sdf`.
2. In `my_world.sdf`: change `<world name="arena">` to `<world name="my_world">`. Change the walls and objects.
3. In `my_world.launch.py`: change `arena.sdf` to `my_world.sdf`. In the laser topic name, change `/world/arena/` to `/world/my_world/`.
4. Start it: `WORLD=my_world docker compose up -d`. Open `http://localhost:6080`.
5. Check the contract names: `scripts/ros.sh sim ros2 topic list`. You must see `/robot1/cmd_vel`, `/robot1/odom` and `/robot1/scan`.
6. Add the world name to the list in `.env.example`.

**To use a ready-made Gazebo world:** copy `sim/launch/diff_drive.launch.py`. Change the world file name. Change the Gazebo topic names in the bridge. To find these names, use `scripts/ros.sh sim gz topic -l`.

**The worlds that are in the project:**

| `WORLD=` | Source | Robots | Laser | Speed (measured, laptop) | Use it for |
| --- | --- | --- | --- | --- | --- |
| `diff_drive` | Gazebo example | 2 simple vehicles | No | Real time (1.0) | The first test; agents with no sensor |
| `arena` | **Our own file** | 2 `simple_robot` | Yes | About 0.5 of real time | Daily work; the cloud |
| `sandbox` | Nav2 TurtleBot3 package | 2 TurtleBot3 Waffle | Yes | About 0.5 to 0.7 of real time | A model of a real commercial robot |
| `shapes` | Gazebo example | None | No | Real time | Test of the browser view only |

## 4. Add a robot to a world

| World | Step 1 | Step 2 | Step 3 |
| --- | --- | --- | --- |
| `arena` | In `sim/worlds/arena.sdf`: copy one `<include>` block; set `<name>robot3</name>` and a new `<pose>` | In `sim/launch/arena.launch.py`: add `'robot3'` to `ROBOTS` | In `docker-compose.yml`: copy the `agent2` block to a new service with `ROBOT_NAME: robot3` |
| `sandbox` | In `sim/launch/sandbox.launch.py`: add a line to `ROBOTS` | In `scripts/reset_world.sh`: add the same name and position | Same as above |

**Note:** if you also start the stand-in robot, give the third simulated robot the name `robot4`. The stand-in robot also uses the name `robot3`.

## 5. Train and test an AI: reset, record, compare

The brief asks for "a means of training and testing" an AI. The project gives three tools. **Comparison from the data world:** one test run is one experiment. The tools make a clean start, save the raw data, and export tidy CSV tables.

```mermaid
flowchart LR
    R["1. Reset<br/>scripts/reset_world.sh<br/>robots back to the start"] --> RUN["2. Run and record<br/>scripts/record_test.sh 60"]
    RUN --> EX["3. Export (automatic)<br/>odom.csv, cmd_vel.csv, scan.csv<br/>path.png, summary.txt"]
    EX --> CMP["4. Compare<br/>pandas, Excel or Power BI"]
    CMP -->|"change the agent, do it again"| R
```

*Figure 3 — The test loop.*

| Step | Command | Result |
| --- | --- | --- |
| 1. Reset | `scripts/reset_world.sh` | The robots go back to the start positions |
| 2. Record | `scripts/record_test.sh 60` | 60 s of data in `tests/run_<date>_<time>/` |
| 3. Read | Open `summary.txt` and `path.png` in the run folder | Distance, number of messages, nearest object, path picture |
| 4. Compare | Load the CSV files | See the example below |

**The data of one run:**

| File | Columns | Meaning |
| --- | --- | --- |
| `scan.csv` | `time_s, robot, nearest_m` | What the agent **saw** (input) |
| `cmd_vel.csv` | `time_s, robot, linear_x, angular_z` | What the agent **decided** (output) |
| `odom.csv` | `time_s, robot, x, y, speed` | What the robot **did** (result) |

```python
import pandas as pd
odom = pd.read_csv('tests/run_20261211_231851/odom.csv')
print(odom.groupby('robot')['speed'].mean())      # mean speed of each robot
```

**Notes:**

- `x` and `y` are **odometry**: the robot measures them from its own start point with its wheels. Thus two robots each start near (0, 0) in the data.
- In world `sandbox`, a reset moves the robots to the start positions, but their odometry does not go back to zero. Thus `x` and `y` of two runs do not start at the same value. For runs that you compare, use world `arena`: its reset is full.
- For long runs, set `HEADLESS=1` in `.env`. Then there is no Gazebo window and no browser view, and the simulation uses less CPU. The recording tools work the same.
- World `diff_drive` has no laser, so `scan.csv` is empty there. Its blue vehicle sends its position only 1 time each second. The Gazebo example file sets this rate.
- If an agent stops (`docker compose stop agent1`), it first sends a stop command. The robot does not continue alone.

## 6. Checks before you share your change

```bash
scripts/check_all.sh
```

It runs ShellCheck, a Python syntax check, a check of the compose files, and the agent logic tests. The last line must be `ALL CHECKS PASSED`. If ShellCheck is not installed, the script runs it from its container (`koalaman/shellcheck:stable`). The first time, Docker downloads this small image.
