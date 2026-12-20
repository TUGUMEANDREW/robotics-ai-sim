# Project Explainer: Robotics AI Simulation, from start to end

**Project:** OneModel — Robotics AI Simulation and Infrastructure Setup · **Group:** AI & Robotics Group 4 (data science students) · **Date:** 11 Dec 2026 · **Language check:** 15 Dec 2026

> This document explains the full project to each group member. It gives the objective, the tools, the setup, the plan, the folders and the implementation. It also tells you how to run the system, and how we know that the system meets the objective.
> The text uses ASD-STE100 (Simplified Technical English) where possible: short sentences, simple words, one idea in each sentence.
> GitHub shows the diagrams. To see them in VS Code, install the extension "Markdown Preview Mermaid Support".

## Table of contents

1. [The project in one minute](#1-the-project-in-one-minute)
2. [The objective, and where we meet it](#2-the-objective-and-where-we-meet-it)
3. [Words that you must know](#3-words-that-you-must-know)
4. [The tools, and why we use each one](#4-the-tools-and-why-we-use-each-one)
5. [The big picture: six layers](#5-the-big-picture-six-layers)
6. [How the parts talk: the sense, decide, act loop](#6-how-the-parts-talk-the-sense-decide-act-loop)
7. [Setup: from an empty laptop to a running system](#7-setup-from-an-empty-laptop-to-a-running-system)
8. [Planning: how we organised the work](#8-planning-how-we-organised-the-work)
9. [Folder structure: where each thing is](#9-folder-structure-where-each-thing-is)
10. [Implementation, part by part](#10-implementation-part-by-part)
    - [10.1 The containers](#101-the-containers)
    - [10.2 The simulation worlds](#102-the-simulation-worlds)
    - [10.3 The AI agents](#103-the-ai-agents)
    - [10.4 The stand-in robot](#104-the-stand-in-robot)
    - [10.5 The browser view](#105-the-browser-view)
    - [10.6 The test tools](#106-the-test-tools)
    - [10.7 The cloud](#107-the-cloud)
    - [10.8 The safety rules](#108-the-safety-rules)
11. [Run it: a 10-minute demo, step by step](#11-run-it-a-10-minute-demo-step-by-step)
12. [Results: what we measured and what we saw](#12-results-what-we-measured-and-what-we-saw)
13. [Objective achievement: the scorecard](#13-objective-achievement-the-scorecard)
14. [Problems that we found, and the fixes](#14-problems-that-we-found-and-the-fixes)
15. [Presentation plan for the oral exam](#15-presentation-plan-for-the-oral-exam)
16. [One-page summary to remember](#16-one-page-summary-to-remember)
17. [Where to read more](#17-where-to-read-more)

---

## 1. The project in one minute

**The project:** our group of 5 data science students got a project brief from the lecturer. The client in the brief is the company OneModel.

**Why it exists:** OneModel makes AI for dexterous robotics: one AI system for robots that do skilled work with their hands, for example robot arms in factories and warehouses (source: the website of OneModel, `onemodelforall.com`, read on 20 Dec 2026). The brief does not name a robot type; our sample robots are small mobile robots. Before an AI controls a real robot, someone must test it. Tests on real robots are slow and expensive, and they can cause damage.

**What we built: a test area on a computer.** It has a virtual world with virtual robots. AI agents (AI programs) drive the robots. People watch the result live in a web browser. The same system runs on a laptop or on a cloud computer. Later, the same agent can drive a real robot, and the agent does not change.

**Comparison:** the test area is like a flight simulator for robot software. A pilot trains in a simulator before the pilot flies a real aircraft.

**Status (18 Dec 2026):** the system does all five core tasks of the brief on a laptop, with evidence. On 18 Dec 2026 the team lead ran the system on an AWS EC2 computer, and the 2 robots moved in the browser view. The evidence picture is not saved yet. We did not test a real robot, and we did not test two computers. Sections 2 and 13 give the details. On 15 Dec 2026 we ran all the laptop tests again: 31 of 31 checks passed (section 12).

| In scope (the brief asks for it) | Out of scope (the brief does not ask for it) |
| --- | --- |
| Docker files that start the full system | A more intelligent AI |
| Many AI agents in one shared world | Robot hardware |
| ROS 2 messages between all parts | A new simulator |
| A small number of simulations ("a handful") | Production-level security |
| A live, interactive view in a browser | A commercial product |
| Two guides: add simulations and AI; connect a real robot | |

**Two fixed limits:** simulation only (we have no robot), and zero cost (free software, free cloud tier).

## 2. The objective, and where we meet it

**Objective (from the brief):** "Set up a Docker-based system for AI robotics testing, integrating simulations with real robots via ROS 2. Deliver scripts, sample simulations, and integration documentation."

The brief gives one objective, five core tasks and four deliverables. Figure 1 and the table show what we built for each item, and its status.

```mermaid
flowchart LR
    OBJ["OBJECTIVE<br/>A Docker-based test area<br/>for robot AI"]
    OBJ --> T1["Core task 1<br/>Docker infrastructure"]
    OBJ --> T2["Core task 2<br/>Many agents, one world"]
    OBJ --> T3["Core task 3<br/>Connect to real robots<br/>with ROS 2"]
    OBJ --> T4["Core task 4<br/>Suitable simulations"]
    OBJ --> T5["Core task 5<br/>Interactive view"]
    T1 --> O1["docker-compose.yml<br/>2 Dockerfiles, scripts"]
    T2 --> O2["3 different agents<br/>2 robots in 1 world"]
    T3 --> O3["Stand-in robot (robot3)<br/>+ Guide 4"]
    T4 --> O4["4 worlds:<br/>arena, diff_drive,<br/>sandbox, shapes"]
    T5 --> O5["Browser view (noVNC)<br/>+ rqt_graph"]
```

*Figure 1 — From the objective to what we built.*

| What the brief asks | What we built | Status |
| --- | --- | --- |
| Core task 1: Docker-based infrastructure | One compose file, two images, one command to start | ✅ Done, tested |
| Core task 2: many AI agents in a shared simulation | 3 agent programs; 2 run at the same time in one world, each drives its own robot | ✅ Done, tested |
| Core task 3: connect simulations to real robots with ROS 2 | A stand-in robot that acts like a real robot driver; the same agent drives it | 🟡 Proved on one computer. No hardware test. |
| Core task 4: select and implement suitable simulations | 4 worlds; one is our own | ✅ Done, tested |
| Core task 5: interactive view of the system while it runs | Live Gazebo window in a web browser; you can turn and zoom the view | ✅ Done on the laptop. 🟡 Cloud view seen on 18 Dec 2026; picture not saved. |
| "A means of training and testing" an AI | Reset, record, export to CSV, no-window mode | ✅ Done, tested |
| Deliverable 1: Docker scripts and configuration files | This project folder | ✅ Done |
| Deliverable 2: sample simulation and AI, locally and on the cloud | Local: done. Cloud: run on AWS EC2 on 18 Dec 2026 | 🟡 Cloud evidence not saved |
| Deliverable 3: guide to add simulations and AI | `docs/ADD_SIMULATION_AND_AI.md` | ✅ Done |
| Deliverable 4: guide to integrate physical robots | `docs/PHYSICAL_ROBOT_INTEGRATION.md` | ✅ Done |

## 3. Words that you must know

| Word | Meaning in simple words | Comparison from the data world |
| --- | --- | --- |
| **Docker** | Software that runs programs in isolated boxes (containers) | A virtual environment (`venv`), but for a full system |
| **Image** | A saved, read-only copy of a full software setup | A template file |
| **Container** | A copy of an image that runs | A report made from the template |
| **Docker Compose** | A tool that starts many containers from one file | A pipeline file that starts all jobs in the correct order |
| **ROS 2** | Software that lets robot programs send data to each other | A message queue (like Kafka) for robots |
| **Node** | One ROS 2 program | One job in the pipeline |
| **Topic** | A named channel for messages, for example `/robot1/scan` | A table name, or a Kafka topic |
| **Message** | One packet of data on a topic. Each topic has one message type. | One row. The type is the schema. |
| **Publisher / subscriber** | A node that sends / a node that receives on a topic | Writer / reader |
| **Gazebo** | A 3D simulator with physics, robots and sensors | A synthetic-data generator |
| **World** | One virtual place with its robots | One dataset |
| **SDF file** | A text file that describes a world or a robot | A schema definition file |
| **Launch file** | A Python file that starts a world and its helper programs | A run script |
| **Bridge** | A program that copies messages between Gazebo and ROS 2, and renames them | An ETL step that renames columns |
| **AI agent** | A program that reads sensor data and decides how a robot moves | A model that scores each new row and returns an action |
| **Laser scan** (`LaserScan`) | A list of distances to objects around the robot (180 or 360 values) | One row with 360 feature columns |
| **Odometry** (`Odometry`) | The robot's own measure of its position and speed | A cumulative sum |
| **Twist** | A speed command: forward speed and turn speed | The model output |
| **Stand-in robot** | Our program that acts like the driver software of a real robot | A mock API |
| **Watchdog** | A safety timer: the robot stops if no new command arrives in time | A timeout on a connection |
| **noVNC** | Software that shows a remote screen in a web browser | A dashboard in the browser |
| **Xvfb** | A virtual screen (a screen that exists only in memory) | — |
| **Headless** | With no window and no view; only calculation | A batch job |
| **WSL2** | Linux inside Windows | — |
| **EC2** | A computer that you rent from Amazon (AWS) by the hour | A cloud notebook server |
| **SSH tunnel** | An encrypted connection that brings a private port to your laptop | A VPN to a private database |
| **DDS** | The network layer below ROS 2. Nodes find each other automatically ("discovery"). | The network driver below a database client |
| **`ROS_DOMAIN_ID`** | A number. Only nodes with the same number see each other. Ours is 30. | A schema or workspace name |
| **Real-time factor** | Simulation speed ÷ real speed. 1.0 = real time. 0.5 = half speed. | Rows per second |
| **Bag** | A ROS 2 recording of messages | A log file |

## 4. The tools, and why we use each one

| Tool (version) | Role | Why this tool | Cost |
| --- | --- | --- | --- |
| Docker + Docker Compose (28 / v2) | Packages and starts all parts | The brief names Docker. One command starts the system on each computer. | Free |
| ROS 2 Jazzy | Message system between all parts | The brief names ROS 2. Jazzy is the long-term version for Ubuntu 24.04. | Free |
| Gazebo Harmonic (8.11) | 3D world, physics, sensors | It comes with ROS 2 Jazzy in one image. | Free |
| `osrf/ros:jazzy-desktop-full` | Base image for our two images | One download (about 2 GB) gives ROS 2 + Gazebo + tools. | Free |
| TurtleBot3 models (Nav2 minimal simulation) | A model of a real robot, with a laser | A standard robot for education | Free |
| Python 3.12 | Language of the agents and the stand-in robot | The group knows Python | Free |
| noVNC + Xvfb + x11vnc | Browser view | One tool for the laptop and the cloud. Interactive. No extra software for the viewer. | Free |
| Ubuntu 24.04 | Operating system: inside the containers, on the cloud computer, and in WSL2 on the Windows laptops | ROS 2 Jazzy is made for Ubuntu 24.04. Docker and the scripts need Linux. | Free |
| Git + GitHub | Stores and shares the files | Delivers deliverable 1; the cloud computer gets the files from it | Free |
| AWS EC2 `m7i-flex.large` | Cloud computer | Free tier or credits | Free tier / credits |
| GitHub Codespaces | Plan B for the cloud | 60 free hours each month, no payment card | Free |
| Terraform (optional) | Makes the cloud computer from a file | The brief lists it with a "?" | Free |

**Why no graphics card?** Docker Desktop gives no graphics card to the containers, and the low-cost cloud computer has none. The CPU draws the 3D picture (software "llvmpipe"). It is slower, but it works the same on each computer.

## 5. The big picture: six layers

Each layer uses the layer below it. Read the figure from the bottom to the top.

```mermaid
flowchart TB
    subgraph L5["Layer 5 - VIEW: people watch and control"]
        V["Web browser: live Gazebo window, rqt_graph"]
    end
    subgraph L4["Layer 4 - DECIDE: AI agents"]
        direction LR
        A1["simple_agent"] ~~~ A2["circle_agent"] ~~~ A3["square_agent"]
    end
    subgraph L3["Layer 3 - CARRY: ROS 2 messages"]
        R["Topics: /robotN/scan, /robotN/odom, /robotN/cmd_vel"]
    end
    subgraph L2["Layer 2 - ACT: robots and worlds"]
        direction LR
        S["Simulated robots: robot1, robot2"] ~~~ SI["Stand-in robot: robot3"] ~~~ RR["Real robot: future"]
    end
    subgraph L1["Layer 1 - PACKAGE: Docker containers"]
        direction LR
        K1["sim"] ~~~ K2["agent1, agent2"] ~~~ K3["stand_in_robot, agent3"]
    end
    subgraph L0["Layer 0 - POWER: the computer"]
        direction LR
        C1["Laptop: Windows + WSL2"] ~~~ C2["Cloud: AWS EC2"]
    end
    L5 --- L4
    L4 --- L3
    L3 --- L2
    L2 --- L1
    L1 --- L0
    classDef future stroke-dasharray: 5 5;
    class RR future;
```

*Figure 2 — The six layers. Memory aid from the bottom: **P**ower, **P**ackage, **A**ct, **C**arry, **D**ecide, **V**iew.*

## 6. How the parts talk: the sense, decide, act loop

The system does one loop for each robot. The agent decides 10 times each second. For each decision, it uses the newest laser scan. In world `arena`, a new scan arrives approximately 3 times each second (measured on the laptop).

```mermaid
sequenceDiagram
    participant SIM as Robot 1 (in Gazebo)
    participant ROS as ROS 2 topics
    participant AG as AI agent 1
    loop The agent decides 10 times each second
        SIM->>ROS: SENSE: laser distances on /robot1/scan
        ROS->>AG: the agent receives the scan
        Note over AG: DECIDE: is an object nearer than 0.6 m?
        AG->>ROS: ACT: speed command on /robot1/cmd_vel
        ROS->>SIM: robot 1 moves
    end
```

*Figure 3 — Sense, decide, act. Robot 2 and agent 2 do the same loop on the `/robot2/...` topics.*

**The interface contract.** All parts agree on these names. This is the most important table in the project.

| Item | Value | Who sends | Who receives |
| --- | --- | --- | --- |
| `/<robot>/scan` | Laser distances (`LaserScan`) | Robot | Agent |
| `/<robot>/odom` | Position and speed (`Odometry`) | Robot | Test tools (our agents do not read it; a new agent can) |
| `/<robot>/cmd_vel` | Speed command (`Twist`) | Agent | Robot |
| Robot names | `robot1`, `robot2` (simulation), `robot3` (stand-in) | | |
| `ROS_DOMAIN_ID` | `30` in all containers | | |
| `FASTDDS_BUILTIN_TRANSPORTS` | `UDPv4` in all containers (messages go through the network) | | |

**Why this matters:** the agent does not know if the robot is simulated or real. It only reads and writes these topics. **Comparison:** a dashboard that reads a table does not know if the table comes from a test database or the production database.

## 7. Setup: from an empty laptop to a running system

```mermaid
flowchart LR
    A["1. Run the setup script<br/>scripts/run_windows_setup.bat"] --> B["2. It installs:<br/>Git, WSL2 + Ubuntu,<br/>Docker Desktop"]
    B --> C["3. It downloads the<br/>ROS 2 + Gazebo image<br/>(about 2 GB)"]
    C --> D["4. Get the project<br/>git clone ..."]
    D --> E["5. cp .env.example .env"]
    E --> F["6. docker compose<br/>up -d --build"]
    F --> G["7. Open the browser:<br/>localhost:6080"]
```

*Figure 4 — The setup path. You do steps 1 to 3 one time only.*

| Step | Command (Ubuntu / WSL2 terminal) | Time | Check |
| --- | --- | --- | --- |
| 1–3 | Windows: double-click `scripts/run_windows_setup.bat`. Ubuntu: `bash scripts/setup_robotics_stack.sh` | 20 to 60 min | The report shows "ALL ITEMS READY" |
| 4 | `git clone <repository address> && cd robotics-ai-sim` | 1 min | `ls` shows the project files |
| 5 | `cp .env.example .env` | — | The file `.env` exists |
| 6 | `docker compose up -d --build` | First time: 5 to 15 min. Later: 1 min. | `docker compose ps` shows 3 services "Up" |
| 7 | Open `http://localhost:6080`. Type the password from `.env`. | — | You see a room with 2 robots that move |

**What the computer needs:** 8 GB of memory (16 GB is better), 15 GB of free disk space, and about 3 GB of internet data. You do **not** install ROS 2 or Gazebo: they are inside the Docker image.

The full instructions are in [SETUP_README.txt](../SETUP_README.txt).

## 8. Planning: how we organised the work

The work has **6 parts (A to F)**. Each part has steps with an ID (for example **B2**). The step IDs are the same in all documents. The full plan is in [WORKPLAN.md](WORKPLAN.md).

```mermaid
flowchart LR
    A["Part A<br/>GitHub repository"] --> B["Part B<br/>Simulation worlds"]
    A --> C["Part C<br/>AI agents and<br/>stand-in robot"]
    A --> D["Part D<br/>Browser view and<br/>test tools"]
    B --> INT["Integration:<br/>agents drive robots<br/>in each world"]
    C --> INT
    D --> INT
    INT --> E["Part E<br/>Cloud"]
    INT --> F["Part F<br/>Guides, checklist,<br/>report"]
    E --> F
```

*Figure 5 — The six parts and their order.*

| Part | Content | Main output | Brief item |
| --- | --- | --- | --- |
| A | GitHub repository, Git routine | One shared place for all files | Deliverable 1 |
| B | Worlds | `sim/launch/`, `sim/worlds/`, `sim/models/` | Core task 4 |
| C | Agents and stand-in robot | `agents/`, `stand_in_robot/` | Core tasks 2 and 3 |
| D | Browser view and test tools | `docker/sim/`, `scripts/` | Core task 5; "training and testing" |
| E | Cloud | `cloud/` | Deliverable 2 |
| F | Documents | `docs/`, `deliverables/` | Deliverables 3 and 4 |

**What happened, by date:**

| Date | Event |
| --- | --- |
| 23 Nov 2026 | The lecturer gave the brief |
| 30 Nov – 1 Dec | Concept guide; setup kit for each laptop |
| 2 Dec | Plan v1, outside technical review, plan v2.0 and starter code. The lecturer moved the deadline to 7 Dec. |
| 5 Dec | Members showed worlds `diff_drive` and `sandbox` in the browser |
| 11 Dec | Full review: 38 findings. Fixes, a third world, test tools, the two guides, the report. All parts ran end to end on a laptop. |
| Next | Cloud run on AWS; oral exam |

**Method:** first, make a plan. Then build the simplest solution that works. Then test it with the real tools. Then record the evidence. Each requirement of the brief has a line in the [delivery checklist](DELIVERY_CHECKLIST.md).

## 9. Folder structure: where each thing is

```text
robotics-ai-sim/
├── README.md                  quick start and daily commands
├── SETUP_README.txt           how to install the tools
├── requirements.txt           tools and versions
├── .env.example               settings: copy to .env
├── docker-compose.yml         all containers (services)
├── docker-compose.robot-host.yml   two-computer test (Linux only)
├── docker/
│   ├── sim/Dockerfile         image 1: Gazebo + browser view
│   ├── sim/start_sim.sh       starts the screen, the view and the world
│   └── agent/Dockerfile       image 2: agents and stand-in robot
├── sim/
│   ├── launch/                one launch file for each world
│   ├── worlds/arena.sdf       our own world
│   └── models/simple_robot/   our own robot model
├── agents/                    the AI programs
├── stand_in_robot/            the program that acts like a real robot
├── scripts/                   daily tools
├── cloud/                     AWS guide, Terraform file
├── tests/                     logic tests and test recordings
├── docs/                      guides, this explainer, evidence
└── deliverables/              the report and the FAQ (Word and PDF files; not in the GitHub repository)
```

**"I want to ... — which file do I open?"**

| I want to ... | Open this file |
| --- | --- |
| Change the world or the agents | `.env` |
| See which containers exist | `docker-compose.yml` |
| Change how an agent decides | `agents/simple_agent.py` |
| Write a new agent | Copy `agents/circle_agent.py` |
| Change the room or the objects | `sim/worlds/arena.sdf` |
| Change the robot (size, laser) | `sim/models/simple_robot/model.sdf` |
| See how the browser view starts | `docker/sim/start_sim.sh` |
| See what the stand-in robot does | `stand_in_robot/fake_robot.py` |
| Run on the cloud | `cloud/AWS_DEPLOY.md` |
| See the proof for each requirement | `docs/DELIVERY_CHECKLIST.md` |

## 10. Implementation, part by part

### 10.1 The containers

One file, `docker-compose.yml`, describes 5 containers ("services"). Two images are sufficient for all of them.

```mermaid
flowchart TB
    BASE["Base image (downloaded one time)<br/>osrf/ros:jazzy-desktop-full<br/>ROS 2 Jazzy + Gazebo Harmonic"]
    BASE --> IMG1["Image robotics-sim<br/>+ browser view + TurtleBot3 models"]
    BASE --> IMG2["Image robotics-agent<br/>+ our Python files"]
    IMG1 --> S["Container: sim"]
    IMG2 --> A1["Container: agent1"]
    IMG2 --> A2["Container: agent2"]
    IMG2 --> SR["Container: stand_in_robot<br/>(optional)"]
    IMG2 --> A3["Container: agent3<br/>(optional)"]
```

*Figure 6 — One base image, two project images, five containers.*

| Service | What runs in it | Starts with |
| --- | --- | --- |
| `sim` | Gazebo, the bridge, the browser view | `docker compose up -d` |
| `agent1` | The agent that `AGENT1` selects, for `robot1` | `docker compose up -d` |
| `agent2` | The agent that `AGENT2` selects, for `robot2` | `docker compose up -d` |
| `stand_in_robot` | `fake_robot.py` as `robot3` | `docker compose --profile robot up -d` |
| `agent3` | `simple_agent.py` for `robot3` | `docker compose --profile robot up -d` |

**Two design points:**

- Docker Compose **mounts** the folders `agents/`, `stand_in_robot/` and `sim/` into the containers. Thus a new agent file or a new world file works with no rebuild.
- All containers get the same two ROS 2 settings (`ROS_DOMAIN_ID=30`, `FASTDDS_BUILTIN_TRANSPORTS=UDPv4`). Without the second setting, ROS 2 tries to use shared memory, and messages do not pass between containers.

### 10.2 The simulation worlds

A world is one launch file in `sim/launch/`. The setting `WORLD` selects it.

| `WORLD=` | Picture | Robots | Laser | Source |
| --- | --- | --- | --- | --- |
| `arena` (default in `.env.example`) | A closed room with 3 objects | 2 × `simple_robot` | Yes | **Our own files** |
| `diff_drive` | An empty plane | 2 simple vehicles | No | Gazebo example |
| `sandbox` | A six-sided area with posts | 2 × TurtleBot3 Waffle (model of a real robot) | Yes | Nav2 package |
| `shapes` | Simple shapes | None | No | Gazebo example (view test) |

```mermaid
flowchart LR
    L["Launch file<br/>sim/launch/arena.launch.py"] --> GZ["Gazebo<br/>loads arena.sdf:<br/>room, objects, 2 robots"]
    L --> BR["Bridge<br/>ros_gz_bridge"]
    GZ <-->|"Gazebo names:<br/>/model/robot1/cmd_vel<br/>/model/robot1/odometry<br/>/world/arena/.../laser/scan"| BR
    BR <-->|"Contract names:<br/>/robot1/cmd_vel<br/>/robot1/odom<br/>/robot1/scan"| AG["Agents"]
```

*Figure 7 — What a launch file starts. The bridge renames the Gazebo topics to the contract names.*

**Why three robot worlds?** `diff_drive` is the lightest and the safest first test. `arena` is ours: it is small, it has lasers, and it is the example in Guide 3. `sandbox` uses a model of a real commercial robot (TurtleBot3).

### 10.3 The AI agents

An agent is one small Python file. The brief does not ask for an intelligent AI. It asks for a place to test one. Thus our agents are simple on purpose: they prove that **different** agents can use the **same** interface.

| Agent | Sensor | Rule | Proves |
| --- | --- | --- | --- |
| `simple_agent` | Laser | Go forward. Turn if an object is nearer than 0.6 m. Stop if the laser data is old. | A closed loop: sense → decide → act |
| `circle_agent` | None | Always: forward 0.3 m/s and turn 0.4 rad/s | A second, different AI on the same interface |
| `square_agent` | None | 5 s forward, then a turn of approximately 90 degrees; it does this again and again | A new agent runs with no rebuild |

```mermaid
flowchart TB
    START(["Each 0.1 s"]) --> Q1{"Is the newest laser data<br/>fresher than SCAN_TIMEOUT (1 s)?"}
    Q1 -->|No| STOP["STOP<br/>speed 0, turn 0"]
    Q1 -->|Yes| Q2{"Is an object nearer than 0.6 m<br/>in the front 57 degrees<br/>(0.5 rad to each side)?"}
    Q2 -->|Yes| TURN["TURN in place<br/>0.8 rad/s"]
    Q2 -->|No| GO["GO FORWARD<br/>0.2 m/s"]
```

*Figure 8 — The full logic of `simple_agent`: three rules.*

**The shared helper `agents/robot_interface.py`** has two things that each agent uses:

| Name | What it does |
| --- | --- |
| `CommandSender` | Finds the message type of the robot's command topic, and sends commands in that type |
| `run_agent` | Starts the agent. When the agent ends, it first sends a stop command to the robot. |

### 10.4 The stand-in robot

We have no real robot. `stand_in_robot/fake_robot.py` acts like the **driver software** of a real robot. It simulates a robot in a square room of 4 m × 4 m with simple mathematics (no Gazebo). It receives `/robot3/cmd_vel` and sends `/robot3/odom` and `/robot3/scan`.

```mermaid
stateDiagram-v2
    [*] --> Stopped
    Stopped --> Moving: a command arrives
    Moving --> Moving: a new command arrives in less than 0.5 s
    Moving --> Stopped: no command for 0.5 s (watchdog)
    Moving --> AtWall: the next position is in a wall
    AtWall --> Moving: the agent turns away
```

*Figure 9 — The stand-in robot. The watchdog stops it if the agent or the network fails.*

**What it proves:** `agent3` runs the same file as `agent1` (`simple_agent.py`). Only the setting `ROBOT_NAME` is different. The agent and the robot are in different containers, and only ROS 2 messages connect them. A real robot driver that uses the same three topics can replace the stand-in robot. [Guide 4](PHYSICAL_ROBOT_INTEGRATION.md) gives the procedure.

### 10.5 The browser view

The brief asks for "video streamed from the cloud" and "an interactive UI". We show the real Gazebo window in a web browser. You can turn and zoom the 3D view with the mouse.

```mermaid
flowchart LR
    GZ["Gazebo window"] --> XV["Xvfb<br/>virtual screen<br/>(CPU drawing)"]
    XV --> VNC["x11vnc<br/>shares the screen<br/>password"]
    VNC --> WS["websockify + noVNC<br/>changes it to a web page<br/>port 6080"]
    WS --> BR["Web browser<br/>http://localhost:6080"]
```

*Figure 10 — The chain inside the `sim` container, from the Gazebo window to your browser.*

**Monitoring:** `scripts/monitor.sh` opens two more windows in the same view: `rqt_graph` (a picture of which agent talks to which robot) and a window that shows the message rate of `/robot1/odom`.

### 10.6 The test tools

The brief says that the group must "provide a means of training and testing" an AI. Three scripts do this.

```mermaid
flowchart LR
    R["1. RESET<br/>scripts/reset_world.sh"] --> REC["2. RECORD<br/>scripts/record_test.sh 60"]
    REC --> EX["3. EXPORT (automatic)<br/>3 CSV files, path.png,<br/>summary.txt"]
    EX --> CMP["4. COMPARE<br/>pandas, Excel, Power BI"]
    CMP -->|"change the agent"| R
```

*Figure 11 — The test loop: one experiment after another.*

| File of one run | Columns | Meaning |
| --- | --- | --- |
| `scan.csv` | `time_s, robot, nearest_m` | What the agent **saw** |
| `cmd_vel.csv` | `time_s, robot, linear_x, angular_z` | What the agent **decided** |
| `odom.csv` | `time_s, robot, x, y, speed` | What the robot **did** |

For long training runs, `HEADLESS=1` turns off the Gazebo window and the browser view. The recording works the same.

### 10.7 The cloud

The cloud computer runs the same containers from the same files. The browser view stays private on the cloud computer. An SSH tunnel brings it to the laptop.

```mermaid
flowchart LR
    subgraph LAP["Laptop"]
        B["Browser<br/>localhost:6080"]
    end
    subgraph AWS["AWS EC2 computer"]
        S["sim + agent containers<br/>port 6080 is private"]
    end
    GH[("GitHub<br/>repository")] -->|git clone| AWS
    B ==>|"SSH tunnel (encrypted)"| S
```

*Figure 12 — The cloud setup. Only the SSH port is open, and only for your IP address.*

**Zero cost:** free tier or credits, a zero-spend budget alert, and "stop the computer after each session". Plan B is GitHub Codespaces. The procedure is in the [cloud guide](../cloud/AWS_DEPLOY.md). **Status: the group must still do the AWS run.**

### 10.8 The safety rules

| Rule | Where | Value | Tested |
| --- | --- | --- | --- |
| The agent stops the robot if the laser data is old | `simple_agent.py` | 1 s (`SCAN_TIMEOUT`) | Yes |
| The stand-in robot stops if no command arrives | `fake_robot.py` | 0.5 s | Yes |
| An agent stops its robot before the agent ends | `robot_interface.py` | — | Yes |
| The browser view is open only to this computer | `docker-compose.yml` | `127.0.0.1:6080` | Yes |
| The view has a password; a warning shows if it is the default | `start_sim.sh` | `VNC_PASSWORD` | Yes |
| No secrets in GitHub | `.gitignore` | `.env`, `*.pem`, `*.tfstate` | — |

## 11. Run it: a 10-minute demo, step by step

Do these steps in the Ubuntu (WSL2) terminal, in the project folder. Docker Desktop must run.

| No. | Say | Do | The audience sees |
| --- | --- | --- | --- |
| 1 | "One command starts the full system." | `docker compose up -d` then `docker compose ps` | 3 services "Up" |
| 2 | "The view is in a normal web browser." | Open `http://localhost:6080` | A room, 2 robots that move |
| 3 | "Two different agents drive the two robots." | `docker compose logs --tail 3 agent1 agent2` | `simple_agent` reads scans; `circle_agent` sends commands |
| 4 | "This picture shows who talks to whom." | `scripts/monitor.sh` | `rqt_graph`: 2 agents, 1 bridge, the topics |
| 5 | "The view is interactive." | Turn and zoom with the mouse; `scripts/look_at.sh robot1` | The camera moves to robot 1 |
| 6 | "We can test an agent like an experiment." | `scripts/reset_world.sh` then `scripts/record_test.sh 30` | A summary table; open `path.png` |
| 7 | "A new agent needs no rebuild." | `AGENT2=square_agent docker compose up -d` | Robot 2 now drives a square |
| 8 | "We change the simulation with one setting." | `WORLD=sandbox docker compose up -d` (wait 1 minute) | The TurtleBot3 world |
| 9 | "The same agent drives a robot outside the simulation." | `docker compose --profile robot up -d` then `docker compose logs --tail 4 agent3 stand_in_robot` | Agent 3 drives robot 3 |
| 10 | "Safety: if the agent stops, the robot stops." | `docker compose stop agent3` then `docker compose logs --tail 2 stand_in_robot` | The position does not change |
| 11 | "We stop all containers with one command." | `docker compose --profile robot down` | All containers stop |

**Tested on 16 Dec 2026:** we did the 11 steps in this sequence on the laptop, and all steps worked. The commands need 3 to 4 minutes; the remaining time is for your words. Two effects are important for the demo:

- A setting on the command line (for example `AGENT2=square_agent`) applies only to that command. In step 8, Docker Compose makes `sim` and `agent2` again, and `agent2` goes back to the agent of `.env`. To keep the square agent, type `AGENT2=square_agent WORLD=sandbox docker compose up -d`.
- In step 9, Docker Compose makes `sim` again with the world of `.env` (`arena`). This is not an error. The world is back after approximately 30 seconds.

## 12. Results: what we measured and what we saw

All numbers are from Andrew's laptop on 11 Dec 2026 (16 CPU threads, 8 GB for Docker, no graphics card in Docker).

| Test | Result |
| --- | --- |
| Build of the two images | Passed |
| World `arena`: 2 agents drive 2 robots | Passed. Laser data: about 3 scans each second. Speed: about 0.5 of real time. |
| World `diff_drive`: 2 agents drive 2 vehicles | Passed. Real time (1.0). |
| World `sandbox`: 2 agents drive 2 TurtleBot3 robots | Passed. Speed: 0.5 to 0.7 of real time. Start time: about 20 s. |
| World `shapes`: view test | Passed |
| New agent with no rebuild (`square_agent`) | Passed |
| Stand-in robot with `agent3` | Passed: 239 commands; the position stayed in the room |
| Watchdog of the stand-in robot | Passed: the speed was 0.0 after the agent stopped |
| Agent stop → simulated robot stops | Passed: the speed went from 0.3 to 0.0 |
| Reset, record, export | Passed in all 3 robot worlds; 6 test runs saved |
| No-window mode (`HEADLESS=1`) | Passed: no view on port 6080; the recording worked |
| Restart of the `sim` container | Passed after the fix (bug B1) |
| Logic tests (6 tests, no Docker) | ALL TESTS PASSED |
| Cloud rehearsal: `sim` limited to 2 CPUs, `SCAN_TIMEOUT=3.0` | Passed in `arena` (1.3 scans each second) and `sandbox` (2.1 scans each second). The robots moved 3.1 m to 7.5 m in 60 s. Log: `evidence/cloud_rehearsal_2cpu_log.txt` |
| Run on AWS (18 Dec 2026) | The 2 robots moved in the cloud browser view. **The evidence picture is not saved yet.** |

**Re-test of 15 Dec 2026.** We built the two images again with no cache, and we ran all these tests again on the same laptop. **31 of 31 checks passed.** The numbers agree with the numbers of 11 Dec:

| Test (15 Dec 2026) | Result |
| --- | --- |
| World `arena`, 30 s | Robot 1: 2.95 m. Robot 2: 5.04 m. Laser: 84 scans for each robot (2.8 each second). |
| World `diff_drive`, 30 s | 6.56 m and 6.89 m |
| World `sandbox`, 30 s | 4.38 m and 7.24 m. Laser: 121 scans for each robot (4.0 each second). |
| Stand-in robot with `agent3` | 255 commands; the watchdog held the robot |
| `docker-compose.robot-host.yml` on one computer | New test. It starts, and the agent drives the robot (273 commands). The test with two computers is not done. |
| Cloud rehearsal with 2 CPUs, 60 s | `arena`: 3.86 m and 6.33 m (1.8 scans each second). `sandbox`: 3.02 m and 5.05 m (1.4 scans each second). |

The full record is `evidence/retest_2026-12-15_log.txt`. The re-test did not include the run on AWS, a real robot, or two computers.

**Evidence pictures** (folder `docs/evidence/`):

| Two agents in world `arena` | The robot and its laser, near view |
| --- | --- |
| ![arena](evidence/arena_two_agents.png) | ![close view](evidence/arena_close_view.png) |

| `rqt_graph`: who talks to whom | World `sandbox` with two TurtleBot3 robots |
| --- | --- |
| ![rqt graph](evidence/rqt_graph_arena.png) | ![sandbox](evidence/sandbox_two_agents.png) |

| World `diff_drive` | Path plot of one test run |
| --- | --- |
| ![diff drive](evidence/diff_drive_two_agents.png) | ![path plot](evidence/path_plot_arena.png) |

## 13. Objective achievement: the scorecard

| No. | Requirement of the brief | Met? | Evidence |
| --- | --- | --- | --- |
| 1 | Docker-based infrastructure | ✅ Yes | One command starts 3 to 5 containers |
| 2 | Many AI agents in a shared simulation | ✅ Yes | `evidence/rqt_graph_arena.png` |
| 3 | Connect to real robots with ROS 2 | 🟡 In part | Stand-in robot on one computer; Guide 4. No hardware, no two-computer test. |
| 4 | Suitable simulations | ✅ Yes | 4 worlds |
| 5 | Interactive view, streamed | 🟡 In part | Works in the browser on the laptop. Cloud view seen on 18 Dec 2026; picture not saved. |
| 6 | Means of training and testing | ✅ Yes | 6 test runs with CSV files and plots |
| 7 | Docker scripts and configuration files | ✅ Yes | This folder |
| 8 | Sample simulation and AI, locally and on the cloud | 🟡 In part | Local: yes. Cloud: run on 18 Dec 2026; evidence not saved. |
| 9 | Guide: add simulations and AI | ✅ Yes | `ADD_SIMULATION_AND_AI.md` |
| 10 | Guide: integrate physical robots | ✅ Yes | `PHYSICAL_ROBOT_INTEGRATION.md` |

**In one sentence:** the system does all five core tasks on a laptop, with evidence; the system also ran on AWS on 18 Dec 2026; the evidence of that run is not saved yet.

## 14. Problems that we found, and the fixes

The review on 11 Dec found 38 findings. The full list is in [REVIEW_FINDINGS.md](REVIEW_FINDINGS.md). The table shows the five most important findings.

| Problem | Fix |
| --- | --- |
| After a restart of the `sim` container, the simulation did not start (an old lock file) | The start script removes the old lock files |
| A simulated robot continued to move after its agent stopped | The agent now sends a stop command before it ends |
| On a slow computer, the robot stopped and started again and again (laser data older than 1 s) | New setting `SCAN_TIMEOUT` |
| CPU drawing used all CPU threads and made the simulation slow | One drawing thread: about 2 times faster |
| The two guides that the brief asks for did not exist | We wrote the two guides and tested the main procedures |

## 15. Presentation plan for the oral exam

The lecturer said: "Do not allow only the team lead to present." The lecturer also wants real output and code, not slides. The group has 5 members. This plan has 5 parts and takes about 25 minutes. The names are in the private plan of the group (not in GitHub).

| Part | Minutes | Topic | Live output and code | Key sentence |
| --- | --- | --- | --- | --- |
| 1 | 5 | The project: the client, the problem, the scope, the tools | Demo step 2 (the live view); `README.md` | "We built a flight simulator for robot software." |
| 2 | 5 | How the system is built: Docker, the browser view, the ROS 2 contract | Demo steps 1, 5, 4; `docker-compose.yml`, `docker/sim/start_sim.sh` | "One command starts the full system. All parts talk through three ROS 2 topics." |
| 3 | 5 | The AI agents | Demo steps 3, 7; `agents/simple_agent.py`, `agents/robot_interface.py`, `agents/square_agent.py` | "Different agents use the same interface. A new agent needs no image build." |
| 4 | 5 | The test tools, the data, the code tests and the worlds | Demo steps 6, 8; `scripts/record_test.sh`, `scripts/check_all.sh` | "Each test run gives data, like an experiment." |
| 5 | 5 | The real-robot path, the cloud run and the status | Demo steps 9, 10, 11; live cloud view; `stand_in_robot/fake_robot.py` | "The same agent drives a robot outside the simulation. If the agent stops, the robot stops." |

**Each member must be able to:** start the system, open the browser view, read an agent log, and explain the three topics (`scan`, `odom`, `cmd_vel`). The 58 likely questions, with answers, are in `deliverables/Lecturer_FAQ.docx`. To practise, open the presentation preparation pack `presentation/Presentation_Prep_Pack.html` in a web browser. The FAQ and the pack are not in the GitHub repository. The repository is private. The diagrams for the slides are in `docs/diagrams/`.

## 16. One-page summary to remember

```mermaid
mindmap
  root((Robot AI test area))
    Why
      Real robot tests are slow and expensive
      Test in simulation first
    What
      4 worlds
      3 AI agents
      1 stand-in robot
      Browser view
      Test tools
    How
      Docker packages
      ROS 2 carries messages
      Gazebo simulates
      noVNC shows
    Contract
      scan: robot to agent
      odom: robot to test tools
      cmd_vel: agent to robot
    Proof
      Evidence pictures
      Test recordings as CSV
      6 logic tests pass
    Open
      Cloud run on AWS
      Two-computer test
```

*Figure 13 — The project on one page.*

**Five numbers:** **1** command to start · **2** images · **3** topics for each robot · **4** worlds · **5** containers.

**Three topics:** `scan` = what the robot sees · `cmd_vel` = what the AI decides · `odom` = what the robot did.

**One loop:** sense → decide → act. The agent decides 10 times each second; a new laser scan arrives approximately 3 times each second in `arena`.

**One sentence for each tool:** Docker **packages**. ROS 2 **carries**. Gazebo **simulates**. The agent **decides**. noVNC **shows**.

## 17. Where to read more

| Document | Content |
| --- | --- |
| [README.md](../README.md) | Quick start and daily commands |
| [SETUP_README.txt](../SETUP_README.txt) | Install the tools |
| [ADD_SIMULATION_AND_AI.md](ADD_SIMULATION_AND_AI.md) | Guide 3: add a world, an agent, a robot; test an AI |
| [PHYSICAL_ROBOT_INTEGRATION.md](PHYSICAL_ROBOT_INTEGRATION.md) | Guide 4: connect a real robot |
| [AWS_DEPLOY.md](../cloud/AWS_DEPLOY.md) | Run on the cloud |
| [DELIVERY_CHECKLIST.md](DELIVERY_CHECKLIST.md) | Each requirement, its status and its evidence |
| [REVIEW_FINDINGS.md](REVIEW_FINDINGS.md) | All review findings and fixes |
| [PROJECT_OVERVIEW.md](PROJECT_OVERVIEW.md), [WORKPLAN.md](WORKPLAN.md) | The plan documents (version 2.0, 2 Dec 2026) |
| `presentation/Presentation_Prep_Pack.html` | The presentation preparation pack for the group: notes, the six parts, the demo script, questions, flashcards (open it in a web browser). Not in the GitHub repository. |
| [docs/diagrams/readme/](diagrams/readme/) | The workflow diagrams of the README, as SVG and PNG files, for slides |
