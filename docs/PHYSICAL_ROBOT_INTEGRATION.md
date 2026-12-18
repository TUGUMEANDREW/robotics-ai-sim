# Guide 4: How to integrate a physical robot

> Deliverable 4 of the brief: "Documentation on how to integrate with physical robots".
> The text uses ASD-STE100 (Simplified Technical English) where possible.
>
> **Read this first.** The group has no robot hardware. We proved the connection with a **stand-in robot** program on one computer (tested on 11 Dec 2026). We did **not** test a physical robot, and we did **not** test two computers. Sections 5 and 6 are procedures for OneModel to do with a real robot.

## Contents

1. [The idea: the AI does not know what robot it drives](#1-the-idea-the-ai-does-not-know-what-robot-it-drives)
2. [What we proved, and what we did not prove](#2-what-we-proved-and-what-we-did-not-prove)
3. [Run the stand-in robot test](#3-run-the-stand-in-robot-test)
4. [What a real robot must supply](#4-what-a-real-robot-must-supply)
5. [Network: how the agent and the robot find each other](#5-network-how-the-agent-and-the-robot-find-each-other)
6. [Procedure: connect a real robot](#6-procedure-connect-a-real-robot)
7. [Safety for the first test with a real robot](#7-safety-for-the-first-test-with-a-real-robot)
8. [Problems and fixes](#8-problems-and-fixes)

## 1. The idea: the AI does not know what robot it drives

An AI agent only reads messages and sends messages on three named channels (topics). It does not know what is on the other end. Thus the same agent program can drive a simulated robot, the stand-in robot, or a real robot.

**Comparison from the data world:** a dashboard reads a table. It does not know if the table comes from a test database or the production database. If the column names and types are the same, the dashboard works with both tables.

```mermaid
flowchart LR
    AG["AI agent<br/>simple_agent.py<br/>(the same file each time)"]
    AG <-->|"ROBOT_NAME=robot1"| S["Simulated robot<br/>in Gazebo"]
    AG <-->|"ROBOT_NAME=robot3"| F["Stand-in robot<br/>fake_robot.py"]
    AG <-.->|"ROBOT_NAME=<real robot>"| R["Real robot<br/>its ROS 2 driver<br/>(future work)"]
    classDef future stroke-dasharray: 5 5;
    class R future;
```

*Figure 1 — One agent program, three kinds of robot. Only the setting `ROBOT_NAME` changes.*

## 2. What we proved, and what we did not prove

| Claim | Status | Evidence |
| --- | --- | --- |
| The same agent file drives a simulated robot and the stand-in robot | **Proved** | `docker-compose.yml`: `agent1` and `agent3` run `simple_agent.py`; only `ROBOT_NAME` is different |
| The agent and the robot are separate programs in separate containers, and only ROS 2 messages connect them | **Proved** | `docs/evidence/stand_in_robot_log.txt` |
| The robot stops if the agent stops (watchdog, 0.5 s) | **Proved** | Test on 11 Dec: after `docker compose stop agent3`, the speed was 0.0 and the position did not change |
| The agent stops the robot if the laser data stops | **Proved** | Logic test `tests/offline/run_agent_tests.py` |
| The agent and the robot on **two computers** | **Not tested** | Procedure in section 5. Needs two Linux computers. On 15 Dec 2026, the host-network file started correctly on **one** computer. |
| A **physical** robot | **Not tested** | We have no hardware. Procedure in section 6. |

## 3. Run the stand-in robot test

The stand-in robot (`stand_in_robot/fake_robot.py`) acts like the driver software of a real robot in a square room of 4 m × 4 m. It receives speed commands, moves, and sends its position and laser distances to the walls.

```bash
docker compose --profile robot up -d
docker compose logs -f agent3 stand_in_robot      # Ctrl+C stops the log
```

**Correct result:** in the robot log, the number after `commands received` increases and the position changes. In the agent log, the number after `scans received` increases. The position stays between -1.8 m and 1.8 m (the robot does not go through the walls).

**Watchdog test:** type `docker compose stop agent3`. Then type `docker compose logs --tail 2 stand_in_robot`. The number of commands and the position must not change.

## 4. What a real robot must supply

| Item | Requirement | Why |
| --- | --- | --- |
| ROS 2 version | Jazzy (or a version that can talk to Jazzy) | Same message formats |
| Command input | Receives `/<robot>/cmd_vel` as `geometry_msgs/msg/Twist` or `TwistStamped` | The agent finds the type automatically (`CMD_TYPE=auto`) |
| Laser output | Sends `/<robot>/scan` as `sensor_msgs/msg/LaserScan` | Input of `simple_agent` |
| Position output | Sends `/<robot>/odom` as `nav_msgs/msg/Odometry` | Monitoring and test recordings |
| Watchdog | Stops if no command arrives for about 0.5 s | Safety if the agent or the network fails |
| Same settings | `ROS_DOMAIN_ID=30` | The agent and the robot must be in the same ROS 2 domain |

**If the robot uses different topic names:** most robot drivers use the topics `/scan`, `/cmd_vel` and `/odom` with no robot name. Start the driver in a namespace (`ros2 launch ... namespace:=robot4`, or `--ros-args -r __ns:=/robot4`), or remap each topic (`-r /scan:=/robot4/scan`). Do not change the agent.

**Example:** a real TurtleBot3 has a ROS 2 driver (`turtlebot3_bringup`) that sends `scan` and `odom` and receives `cmd_vel`. The world `sandbox` uses a simulated model of this robot with the same three topics.

## 5. Network: how the agent and the robot find each other

ROS 2 programs find each other automatically ("discovery") if the network lets their messages pass. This is the difficult part of the connection to a real robot.

```mermaid
flowchart TB
    Q1{"Are the agent and the robot<br/>on the same computer?"}
    Q1 -->|Yes| A1["Use the normal compose file.<br/>Tested: stand-in robot."]
    Q1 -->|No| Q2{"Does the agent run on Linux<br/>(not Docker Desktop on Windows)?"}
    Q2 -->|No| A2["Windows + Docker Desktop keeps containers<br/>behind an internal network (NAT).<br/>The robot cannot find them.<br/>Move the agent to a Linux computer."]
    Q2 -->|Yes| Q3{"Same local network,<br/>and multicast passes?"}
    Q3 -->|Yes| A3["Use docker-compose.robot-host.yml<br/>(host network)."]
    Q3 -->|"No, or not sure<br/>(for example cloud)"| A4["Also set ROS_STATIC_PEERS<br/>to the IP address of the other computer.<br/>Open UDP between the two computers."]
```

*Figure 2 — Which network setup to use.*

| Case | Setup | Status |
| --- | --- | --- |
| Same computer | `docker compose --profile robot up -d` | Tested |
| Two Linux computers, same network | Add `-f docker-compose.robot-host.yml`. The container then uses the network of the computer itself. | Not tested between two computers. Tested on one computer (15 Dec 2026). |
| Two Linux computers, cloud or different networks | Same, and `ROS_STATIC_PEERS=<IP of the other computer>` in `.env` on each computer. The firewall must allow UDP between them. | Not tested |
| Agent on Windows + Docker Desktop | Does not work directly (WSL2 NAT). Use a Linux computer, or a ROS 2 discovery server, or a Zenoh bridge. | Future work |

**Two-computer test with the stand-in robot** (do this before you use a real robot):

```bash
# Computer A acts as the robot. In .env: ROS_STATIC_PEERS=<IP of computer B>
docker compose -f docker-compose.yml -f docker-compose.robot-host.yml --profile robot up -d --no-deps stand_in_robot
# Computer B runs the AI agent. In .env: ROS_STATIC_PEERS=<IP of computer A>
docker compose -f docker-compose.yml -f docker-compose.robot-host.yml --profile robot up -d --no-deps agent3
docker compose logs --tail 5 agent3
```

**Correct result:** in the agent log on computer B, the number after `scans received` increases.

## 6. Procedure: connect a real robot

1. Do the two-computer test of section 5 with the stand-in robot. Continue only if it passes.
2. On the robot: set `ROS_DOMAIN_ID=30`. Start the robot driver in a namespace, for example `robot4`.
3. On the agent computer, type `scripts/ros.sh agent3 ros2 topic list`. Use `agent3`, because this container is on the host network (step 1 started it). The containers `agent1` and `agent2` are on the internal Docker network, and they cannot see a robot on a different computer. You must see `/robot4/cmd_vel`, `/robot4/scan` and `/robot4/odom`. If you do not see them, the network is the cause: go to section 8.
4. Check the data: `scripts/ros.sh agent3 ros2 topic hz /robot4/scan`.
5. Do the safety steps of section 7.
6. Start the agent for the real robot:
   - In `docker-compose.yml`, copy the `agent3` block to a new service `agent4` with `ROBOT_NAME: robot4`. Remove the `depends_on` lines from the copy: the real robot is not a container.
   - In `docker-compose.robot-host.yml`, copy the `agent3` block to a new block `agent4`. Without this block, `agent4` stays on the internal Docker network.
   - Start it: `docker compose -f docker-compose.yml -f docker-compose.robot-host.yml --profile robot up -d --no-deps agent4`.
7. Record a test run and compare it with a run in simulation. **Note:** `scripts/record_test.sh` records only `/robot1/...` and `/robot2/...`, in the `sim` container. For the real robot, record in the `agent4` container: `scripts/ros.sh agent4 ros2 bag record -o /tmp/run_robot4 /robot4/scan /robot4/cmd_vel /robot4/odom`. Stop the recording with Ctrl+C.

**Status:** steps 2 to 7 are not tested, because the project has no real robot.

## 7. Safety for the first test with a real robot

| No. | Rule |
| --- | --- |
| 1 | Put the robot on a block, with the wheels off the floor, for the first test. |
| 2 | One person stays at the emergency stop or the power switch during each test. |
| 3 | Use low speeds: in `simple_agent.py`, set `FORWARD_SPEED = 0.05` and `TURN_SPEED = 0.3`. |
| 4 | Check the watchdog first: stop the agent. The wheels must stop in less than 1 second. |
| 5 | Use a clear area with no people, no stairs and no cables on the floor. |
| 6 | Keep `SCAN_TIMEOUT=1.0` (the default) for a real robot. A larger value is only for a slow simulation. |

## 8. Problems and fixes

| Problem | Cause | Fix |
| --- | --- | --- |
| The agent log shows "Waiting for the robot to announce ..." | The agent cannot find the robot | Check `ROS_DOMAIN_ID` (30) on the robot and the agent. Check the network case in section 5. |
| `ros2 topic list` shows the robot topics, but `topic hz` shows no data | Discovery passes, data does not | Open the UDP ports in the firewall. Set `ROS_STATIC_PEERS`. |
| The robot topics have no robot name (`/scan`) | The driver has no namespace | Start the driver with a namespace or remaps (section 4) |
| The log shows "No fresh laser data" | The laser driver is off, or the topic name is different | `ros2 topic info /<robot>/scan`; check the publisher count |
| The robot moves in jerks | Commands arrive late (network delay), and the watchdog stops the robot | Use a cable or a better Wi-Fi link. Run the agent on the robot's computer. |
