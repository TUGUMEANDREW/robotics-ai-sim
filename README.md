# robotics-ai-sim

**Robotics AI Simulation and Infrastructure Setup** for the client **OneModel**

A Docker-based test area for robot AI. One command starts a 3D world (Gazebo), virtual robots and rule-based AI agents. The agents drive the robots through ROS 2 Jazzy messages. You watch the world in a web browser. The same containers run on a laptop and on an AWS EC2 computer.

> Student group project: AI & Robotics Group 4, BSc Data Science and AI, Year 3.
> The documents use ASD-STE100 (Simplified Technical English).

![Two AI agents drive two robots in our own world "arena", seen in the browser view](docs/evidence/arena_two_agents.png)

## Contents

| Part | Topic |
| --- | --- |
| 1 | [What the project does](#what-the-project-does) |
| 2 | [Screenshots of real output](#screenshots-of-real-output) |
| 3 | [How it works](#how-it-works) |
| 4 | [Quick start on a laptop](#quick-start-on-a-laptop) |
| 5 | [Quick start on the cloud (AWS EC2)](#quick-start-on-the-cloud-aws-ec2) |
| 6 | [Test an AI and get data](#test-an-ai-and-get-data) |
| 7 | [Add your own agent or world](#add-your-own-agent-or-world) |
| 8 | [Project status](#project-status) |
| 9 | [Folder structure](#folder-structure) |
| 10 | [Documents](#documents) |
| 11 | [Security rules](#security-rules) |

## What the project does

| Item | Description |
| --- | --- |
| Problem | The client OneModel makes AI for robots that do skilled work with their hands, for example robot arms in factories (source: its website). A robot AI must be tested before it drives a real robot. A real robot is expensive, slow to reset and can break. |
| Solution | Docker containers start a 3D world, virtual robots and AI agents with one command. All parts use one fixed set of ROS 2 topics (the interface contract). |
| Result | 2 agents drive 2 robots at the same time. The project has 4 worlds. Each test run gives CSV files and a path picture. A stand-in robot shows that a different robot works with no change to the agent. |
| Scope | A means to train and to test a robot AI. We do not make a better AI. Simulation only: no robot hardware. Zero cost. Of the 11 lines of the brief, 8 are done and 3 are done in part (see [Project status](#project-status)). |

| Tool | Version | Use |
| --- | --- | --- |
| Ubuntu | 24.04 LTS | Operating system: inside the containers, on the cloud computer, and in WSL 2 on Windows |
| ROS 2 | Jazzy | Messages between agents and robots |
| Gazebo | Harmonic (gz-sim 8) | 3D world and physics |
| Docker and Docker Compose | 24+ and v2 | One container for each part |
| noVNC | in the `sim` image | Browser view on port 6080 |
| Python | 3.12 (in the containers) | Agents, stand-in robot, test export |
| AWS EC2 and Terraform | `m7i-flex.large`, Terraform 1.x | Cloud run (guide and file) |

You install nothing in Python on your computer. All code runs inside the containers.

## Screenshots of real output

All pictures come from runs on a laptop (Windows 11, WSL 2, Docker Desktop). They are in [docs/evidence/](docs/evidence/).

| World `arena` (our own world and robot model) | World `sandbox` (TurtleBot3 world) |
| --- | --- |
| ![Two robots in the arena world](docs/evidence/arena_two_agents.png) | ![Two TurtleBot3 robots in the sandbox world](docs/evidence/sandbox_two_agents.png) |
| **World `diff_drive` (2 vehicles, no laser)** | **ROS 2 node graph and position rate (`rqt_graph`)** |
| ![Two vehicles in the diff_drive world](docs/evidence/diff_drive_two_agents.png) | ![rqt_graph shows two agents connected to the bridge](docs/evidence/rqt_graph_arena.png) |

**Path of each robot in one test run** (from the position data, exported by `scripts/record_test.sh`). `robot2` runs `circle_agent`. `robot1` runs `simple_agent`: it goes forward and turns before the wall.

![Robot paths from odometry: robot2 drives a circle, robot1 drives straight and turns before the wall](docs/evidence/path_plot_arena.png)

**Summary of a 60-second test run** (file `summary.txt`, run of 18 Dec 2026, world `arena`):

```text
robot   positions  commands  scans  distance_m  nearest_object_m
robot1        155       277     78        2.75  0.36
robot2        155       276     78        4.62  0.40
```

**Stand-in robot** (a program that acts like a real robot driver, with no hardware). The same `simple_agent` drives it as `robot3` (from [docs/evidence/stand_in_robot_log.txt](docs/evidence/stand_in_robot_log.txt)):

```text
stand_in_robot-1  | [robot3_stand_in_robot]: commands received: 132, position x=1.65 y=0.80
agent3-1          | [robot3_simple_agent]: scans received: 140, nearest object ahead: 0.78 m
```

## How it works

### The idea: one interface contract

![An AI agent connects through one interface contract of three ROS 2 topics to a simulated robot, the stand-in robot or a real robot](docs/diagrams/readme/01-idea.svg)

An agent only knows three topics. A topic is like a table name in a database: the agent writes to `cmd_vel` and reads from `scan`. Any robot that uses the same topic names can replace the simulated robot.

| Item | Value |
| --- | --- |
| Command topic (agent → robot) | `/<robot>/cmd_vel` |
| Laser topic (robot → agent) | `/<robot>/scan` |
| Position topic (robot → test tools) | `/<robot>/odom` |
| Robot names | `robot1`, `robot2` (simulation), `robot3` (stand-in robot) |
| ROS 2 settings in all containers | `ROS_DOMAIN_ID=30`, `FASTDDS_BUILTIN_TRANSPORTS=UDPv4` |

### The containers

![Container sim holds the browser desktop, the Gazebo world and the bridge. The agent containers and the stand-in robot connect to one ROS 2 network](docs/diagrams/readme/02-architecture.svg)

The system has 2 images and up to 5 containers. `agent3` and `stand_in_robot` start only with `--profile robot`.

```mermaid
flowchart LR
    subgraph SIM["container: sim"]
        GZ["Gazebo world"] <--> BR["ros_gz bridge"]
        GZ --> VNC["Xvfb + VNC + noVNC"]
    end
    A1["container: agent1<br/>simple_agent"] -- "/robot1/cmd_vel" --> BR
    BR -- "/robot1/scan, /robot1/odom" --> A1
    A2["container: agent2<br/>circle_agent"] -- "/robot2/cmd_vel" --> BR
    VNC -- "port 6080 (localhost only)" --> WB["Your web browser"]
```

| Order | Part | What it does |
| --- | --- | --- |
| 1 | `docker/sim/start_sim.sh` | Starts a virtual screen (Xvfb). If `HEADLESS=0`, it also starts the VNC server and noVNC (port 6080). |
| 2 | `ros2 launch` | Starts the world in `WORLD` and the bridge. The bridge changes Gazebo topic names to the contract names. |
| 3 | `agents/robot_interface.py` | Waits for the command topic and finds its message type (Twist or TwistStamped). |
| 4 | The agent | Sends 10 commands each second. |

### The control loop of an agent

![The sense, decide, act loop: the robot sends laser and position data, the agent decides 10 times each second, the command topic moves the robot; two safety timers stop the robot](docs/diagrams/readme/05-control-loop.svg)

The rules of `simple_agent` (file `agents/simple_agent.py`):

| Condition | Command |
| --- | --- |
| The newest laser scan is older than `SCAN_TIMEOUT` (default 1.0 s) | Stop. |
| An object is nearer than 0.6 m in front of the robot | Turn at 0.8 rad/s. |
| The path is clear | Go forward at 0.2 m/s. |

`circle_agent` and `square_agent` use no sensor. When an agent stops, it sends a stop command to its robot.

## Quick start on a laptop

**Necessary:** Docker Desktop (Windows with WSL 2 and Ubuntu 24.04) or Docker Engine (Linux), Git, about 8 GB of memory for Docker. The full install steps are in [SETUP_README.txt](SETUP_README.txt). On Windows, type the commands in the Ubuntu (WSL 2) terminal.

```bash
git clone https://github.com/TUGUMEANDREW/robotics-ai-sim.git
cd robotics-ai-sim
cp .env.example .env            # then set your own VNC_PASSWORD in .env
docker compose up -d --build    # the first build takes 5 to 15 minutes
docker compose ps               # 3 rows: sim, agent1, agent2, each "Up"
```

Open `http://localhost:6080` in a web browser (http, not https). Type the `VNC_PASSWORD` from `.env`. You see 2 robots that move.

To stop: `docker compose down`.

![The workflow of a user in 8 steps: install, configure, build and start, watch, test, analyse, change and stop](docs/diagrams/readme/03-workflow.svg)

**Settings in `.env`** (after a change, type `docker compose up -d`; no new build is necessary):

| Setting | Values | Meaning |
| --- | --- | --- |
| `WORLD` | `arena`, `diff_drive`, `sandbox`, `shapes` | The simulation world |
| `AGENT1`, `AGENT2` | `simple_agent`, `circle_agent`, `square_agent`, or your file | The AI program for robot 1 and robot 2 |
| `HEADLESS` | `0` or `1` | `1` = no browser view (for long runs) |
| `VNC_PASSWORD` | your text | The password of the browser view |
| `SCAN_TIMEOUT` | `1.0` (default) | On a slow computer or on the cloud, use `3.0` |

**Daily commands:**

| Task | Command |
| --- | --- |
| Read an agent log | `docker compose logs -f agent1` |
| Run a ROS 2 command | `scripts/ros.sh sim ros2 topic list` |
| Put the robots back at the start | `scripts/reset_world.sh` |
| Record a test run (60 s) and export CSV | `scripts/record_test.sh 60` |
| Start the stand-in robot (robot 3) | `docker compose --profile robot up -d` |
| Run all checks | `scripts/check_all.sh` |

## Quick start on the cloud (AWS EC2)

![The laptop browser connects through an SSH tunnel on port 22 to the sim container on an AWS EC2 computer; port 6080 stays closed to the internet](docs/diagrams/readme/08-cloud.svg)

The cloud computer runs the same containers. The browser view does not go through an open port. It goes through an SSH tunnel, like a VPN to a private database. The full guide is [cloud/AWS_DEPLOY.md](cloud/AWS_DEPLOY.md).

| Step | Where | Action |
| --- | --- | --- |
| 1 | AWS console | Make an EC2 computer: `m7i-flex.large` (2 CPUs, 8 GB), Ubuntu 24.04, 30 GiB gp3 disk. Firewall: SSH (port 22) from your IP address only. |
| 2 | Laptop | `ssh -i ~/.ssh/robotics-key.pem ubuntu@<PUBLIC-IP>` |
| 3 | Cloud computer | Install Docker (guide, part 3). Then `git clone https://github.com/TUGUMEANDREW/robotics-ai-sim.git && cd robotics-ai-sim` |
| 4 | Cloud computer | `cp .env.example .env`. Set your own `VNC_PASSWORD` and `SCAN_TIMEOUT=3.0`. Then `docker compose up -d --build`. |
| 5 | Laptop | `ssh -i ~/.ssh/robotics-key.pem -L 6080:localhost:6080 ubuntu@<PUBLIC-IP>`, then open `http://localhost:6080` |
| 6 | Cloud computer | After each session: `docker compose down`, then stop the computer in the AWS console. |

Other options: GitHub Codespaces (Plan B, guide part 7), Google Cloud ([cloud/GCP_DEPLOY.md](cloud/GCP_DEPLOY.md)), Terraform ([cloud/terraform/main.tf](cloud/terraform/main.tf)).

**Speed on 2 CPUs** (measured on the laptop with the `sim` container limited to 2 CPUs, [log](docs/evidence/cloud_rehearsal_2cpu_log.txt)): in the world `arena`, laser data arrives about 1.3 times each second. The robots move slowly but correctly. Thus use `SCAN_TIMEOUT=3.0` on the cloud.

## Test an AI and get data

![A test run as a data pipeline: reset, record, export to CSV files, then compare the runs](docs/diagrams/readme/06-test-pipeline.svg)

`scripts/record_test.sh 60` records the topics for 60 seconds and exports them to `tests/run_<date>_<time>/`:

| File | Columns or content |
| --- | --- |
| `odom.csv` | `time_s`, `robot`, `x`, `y`, `speed` |
| `cmd_vel.csv` | `time_s`, `robot`, `linear_x`, `angular_z` |
| `scan.csv` | `time_s`, `robot`, `nearest_m` |
| `path.png` | A picture of the path of each robot |
| `summary.txt` | One line of numbers for each robot |

Example with pandas: `pandas.read_csv('odom.csv').groupby('robot').speed.mean()`

## Add your own agent or world

![Six steps add a new AI agent and three steps add a new world, with no image build](docs/diagrams/readme/09-extend.svg)

| Task | Command or file |
| --- | --- |
| Copy the example agent | `cp agents/circle_agent.py agents/my_agent.py` |
| Write the logic | Put your rules in `decide()`. Send commands with `self.sender.send(...)` (`CommandSender` in `agents/robot_interface.py`). |
| Select and start the agent | Set `AGENT2=my_agent` in `.env`. Then `docker compose up -d`. |
| Add a world | Copy `sim/worlds/arena.sdf` and `sim/launch/arena.launch.py` with a new name. Set `WORLD=my_world` in `.env`. |

The folders `agents/` and `sim/` are mounted into the containers. Thus a new agent or world does not need a new image build. Full procedure: [docs/ADD_SIMULATION_AND_AI.md](docs/ADD_SIMULATION_AND_AI.md). To connect a real robot: [docs/PHYSICAL_ROBOT_INTEGRATION.md](docs/PHYSICAL_ROBOT_INTEGRATION.md).

## Project status

The status comes from [docs/DELIVERY_CHECKLIST.md](docs/DELIVERY_CHECKLIST.md) (status of 18 Dec 2026; section 8 says if each deliverable is ready to hand in). On 15 Dec 2026, a full re-test on a laptop passed 31 of 31 checks ([log](docs/evidence/retest_2026-12-15_log.txt)). Of the 11 lines of the brief, 8 are done and 3 are done in part.

| Requirement | Status | Note |
| --- | --- | --- |
| Docker infrastructure | ✅ Done | One command starts all containers. |
| More than one AI agent | ✅ Done | 2 agents drive 2 robots in 1 world. Tested in 3 worlds. |
| Connect real robots through ROS 2 | 🟡 In part | The stand-in robot is tested on one computer. Two computers and real hardware are not tested. |
| Simulations | ✅ Done | 4 worlds. The world `arena` and its robot model are our own work. |
| Interactive user interface | 🟡 In part | The browser view is tested on the laptop. On 18 Dec 2026 the team lead saw the 2 robots move in the view from the cloud. No cloud screenshot is saved yet. |
| Training and testing | ✅ Done | Recorded test runs with CSV files, a path picture and a summary. |
| Sample simulation and AI, on a laptop and on the cloud | 🟡 In part | Laptop: done. Cloud: on 18 Dec 2026 the team lead ran the system on an AWS EC2 computer, and the 2 robots moved. No cloud screenshot is in `docs/evidence/` yet. |
| Documents to add simulations, AI and physical robots | ✅ Done | [docs/ADD_SIMULATION_AND_AI.md](docs/ADD_SIMULATION_AND_AI.md), [docs/PHYSICAL_ROBOT_INTEGRATION.md](docs/PHYSICAL_ROBOT_INTEGRATION.md) |

**Not tested:** real robot hardware (not in the scope), the two-computer test, Codespaces, and `terraform apply`. **Not saved:** the picture of the cloud view (`docs/evidence/cloud_view.png`).

## Folder structure

```text
robotics-ai-sim/
├── README.md                       this file
├── SETUP_README.txt                how to install the tools (one time)
├── RUN_COMMANDS_README.txt         the main commands to start and stop
├── requirements.txt                tools and tested versions
├── .env.example                    settings: copy to .env (never commit .env)
├── docker-compose.yml              all containers (services)
├── docker-compose.robot-host.yml   two-computer test (Linux only)
├── .devcontainer/                  GitHub Codespaces configuration
├── docker/
│   ├── sim/                        image: Gazebo + browser view, start script
│   └── agent/                      image: agents and stand-in robot
├── sim/
│   ├── launch/                     one launch file for each world
│   ├── worlds/arena.sdf            our own world
│   └── models/simple_robot/        our own robot model
├── agents/                         the AI programs and robot_interface.py
├── stand_in_robot/fake_robot.py    acts like a real robot driver
├── scripts/                        setup, test, record and view tools
├── cloud/                          AWS and Google Cloud guides, Terraform file
├── tests/offline/                  logic tests (no Docker necessary)
└── docs/                           guides, plan, findings, evidence, diagrams
```

## Documents

| Document | Content |
| --- | --- |
| [docs/PROJECT_EXPLAINER.md](docs/PROJECT_EXPLAINER.md) | The full project, from setup to result, with diagrams |
| [docs/ADD_SIMULATION_AND_AI.md](docs/ADD_SIMULATION_AND_AI.md) | How to add a world, an agent or a robot, and how to test an AI |
| [docs/PHYSICAL_ROBOT_INTEGRATION.md](docs/PHYSICAL_ROBOT_INTEGRATION.md) | How to connect a real robot |
| [cloud/AWS_DEPLOY.md](cloud/AWS_DEPLOY.md) | How to run on AWS EC2 |
| [docs/DELIVERY_CHECKLIST.md](docs/DELIVERY_CHECKLIST.md) | Each requirement, its status and its evidence |
| [docs/REVIEW_FINDINGS.md](docs/REVIEW_FINDINGS.md) | The findings of the review (gaps, bugs, inefficiencies) and the fixes |
| [docs/PROJECT_OVERVIEW.md](docs/PROJECT_OVERVIEW.md), [docs/WORKPLAN.md](docs/WORKPLAN.md) | The plan documents |

## Security rules

- Never commit `.env`, `*.pem`, tokens, AWS keys or `*.tfstate`. The file `.gitignore` blocks them.
- Never open port 6080 to the internet (`0.0.0.0/0`). Use the SSH tunnel.
- Do not delete the Docker image `osrf/ros:jazzy-desktop-full`. The project images use it.
