# Robotics AI Simulation Project — Project Overview

**Client:** OneModel · **Team:** 5 data science students · **Time:** 2 days · **Version:** 2.0, 2 Dec 2026 (after technical review)

> Written in ASD-STE100 (Simplified Technical English) where possible. The diagrams show on GitHub. In VS Code, install the extension "Markdown Preview Mermaid Support" to see them. This overview and the [Work Plan](WORKPLAN.md) replace the earlier Concept Guide.

## 1. The project in short

OneModel makes AI software that controls robots. Before an AI controls a real robot, someone must test it. Tests on real robots are slow and expensive, and they can cause damage. Thus OneModel needs a test area on a computer.

We build this test area. It has a virtual world with virtual robots. AI programs drive the robots. People watch the result live in a web browser. The same system runs on a laptop or on a cloud computer. Later, the same AI can drive a real robot, and the AI does not change.

We do not make the AI more intelligent. We build the place where a team trains and tests an AI. **Comparison:** a flight simulator, but for robot software.

**Out of scope:** a more intelligent AI, robot hardware, a new simulator, and production-level security. Terraform (code that makes cloud computers) is an optional extra, only if time permits.

## 2. What we deliver

| No. | Deliverable (from the brief) | What it is, in plain words |
| --- | --- | --- |
| 1 | Docker deployment scripts and configuration files | Files that build and start the full system with one command |
| 2 | A sample simulation and AI, running locally and on the cloud | 2 virtual worlds, each with 2 robots and 2 different AI programs, on a laptop and on an AWS cloud computer. Plus tools for training and testing. |
| 3 | Documentation: how to add new simulations and AI | A step-by-step guide for the next team |
| 4 | Documentation: how to integrate physical robots | A step-by-step guide to connect a real robot. We have no robot hardware, so a "stand-in robot" program proves the connection. |

## 3. The parts of the system and their roles

Table 1 gives the role of each part. Figure 1 shows the parts as layers. Each layer uses the layer below it.

| Part | Role (what it does) | Everyday comparison | Software |
| --- | --- | --- | --- |
| Computer | Supplies the power to run everything | The building | Laptop (Windows + WSL2), AWS EC2 |
| Docker containers | Keep each program in a sealed box with all the tools it needs. The box runs the same on each computer. | Shipping containers | Docker, Docker Compose |
| Simulation | Makes a virtual world with physics, robots and sensors | A flight simulator | Gazebo Harmonic, TurtleBot3 models |
| ROS 2 messages | Carry data between the parts on named channels ("topics") | A postal service with named mailboxes | ROS 2 Jazzy |
| AI agents | Read sensor data and decide how each robot moves | The driver | Python programs |
| Stand-in robot | Acts like the driver software of a real robot | A crash-test dummy | Python program |
| Browser view | Shows live video of the world. You can turn and zoom the view. | A security-camera screen | noVNC, Gazebo window, rqt |
| Test tools | Put the robots back at the start, and record what each AI saw and did | A data snapshot of each run, ready to compare in pandas | Bash scripts, ROS 2 recording, CSV |
| GitHub | Keeps all files and their history. The team shares work there. | A shared folder with history | Git, GitHub |

*Table 1 — The parts and their roles*

```mermaid
flowchart TB
    subgraph L5["Layer 5 - View (show)"]
        direction LR
        V["Browser view: people watch live video and control the view"]
    end
    subgraph L4["Layer 4 - AI agents (decide)"]
        direction LR
        A1["AI agent 1"] ~~~ A2["AI agent 2"]
    end
    subgraph L3["Layer 3 - Messages (carry data)"]
        direction LR
        R["ROS 2 named channels: /robot1/scan, /robot1/cmd_vel, ..."]
    end
    subgraph L2["Layer 2 - Robots and world (act)"]
        direction LR
        S["Simulation: Robot 1, Robot 2"] ~~~ SI["Stand-in robot: Robot 3"] ~~~ RR["Real robot: future"]
    end
    subgraph L1["Layer 1 - Docker containers (package)"]
        direction LR
        K1["sim"] ~~~ K2["agent1, agent2"] ~~~ K3["stand_in_robot, agent3"]
    end
    subgraph L0["Layer 0 - Computer (power)"]
        direction LR
        C1["Laptop: Windows + Ubuntu in WSL2"] ~~~ C2["Cloud: AWS EC2, Ubuntu"]
    end
    L5 --- L4
    L4 --- L3
    L3 --- L2
    L2 --- L1
    L1 --- L0
    classDef future stroke-dasharray: 5 5,color:#666;
    class RR future;
```

*Figure 1 — The layers of the system*

## 4. How the parts work together

One command starts all the parts. Then a loop runs many times each second (Figure 2).

```mermaid
sequenceDiagram
    actor P as Person
    participant DC as Docker Compose
    participant SIM as Simulation (Robot 1)
    participant ROS as ROS 2 messages
    participant AG as AI agent 1
    participant BR as Browser view
    P->>DC: docker compose up
    DC->>SIM: Start the world and the robots
    DC->>AG: Start the AI agent
    loop Many times each second
        SIM->>ROS: Sensor data on /robot1/scan
        ROS->>AG: Sensor data
        AG->>ROS: Movement command on /robot1/cmd_vel
        ROS->>SIM: Robot 1 moves
    end
    SIM-->>BR: Live video of the world
    BR-->>P: The person watches in the browser
```

*Figure 2 — The sense, decide, move loop for Robot 1. Robot 2 and AI agent 2 use the same loop on /robot2 channels.*

The AI agent does not know if the robot is virtual or real. It only reads and sends messages on the agreed channels.

## 5. Where the system runs, and what it needs

The same files run on a laptop and on the cloud (Figure 3). GitHub supplies the files to each computer.

```mermaid
flowchart LR
    GH[("GitHub repository<br/>all project files")]
    subgraph LAP["Laptop (each member)"]
        W["Windows 10 or 11"] --> WSL["Ubuntu 24.04 in WSL2"] --> DD["Docker Desktop"]
        DD --> K1["Containers:<br/>sim, agent1, agent2<br/>(+ stand_in_robot, agent3)"]
    end
    subgraph CLD["Cloud (one shared computer)"]
        EC2["AWS EC2 computer<br/>Ubuntu 24.04"] --> DE["Docker Engine"]
        DE --> K2["Same containers:<br/>sim, agent1, agent2"]
    end
    GH -->|git clone| WSL
    GH -->|git clone| EC2
    K1 -->|"http://localhost:6080"| B1["Browser on the laptop"]
    K2 -->|"SSH tunnel, then<br/>http://localhost:6080"| B2["Browser on a<br/>team laptop"]
```

*Figure 3 — Where the system runs. The cloud view goes through an encrypted SSH tunnel; port 6080 stays closed to the internet. Plan B for the cloud: GitHub Codespaces (same containers).*

| Software or service (version) | Where it runs | Purpose | Cost |
| --- | --- | --- | --- |
| Windows + WSL2 (Ubuntu 24.04) | Laptop | Linux on Windows | Free |
| Docker Desktop / Docker Engine with Compose (Docker 24 or newer) | Laptop / cloud | Runs the containers | Free for personal and education use |
| ROS 2 (Jazzy) | Inside all containers | Message system | Free, open source |
| Gazebo (Harmonic) + TurtleBot3 models (Nav2 minimal simulation) | Inside the `sim` container | 3D world and virtual robots | Free, open source |
| noVNC (Ubuntu package) | Inside the `sim` container | Browser view | Free, open source |
| Python (3.12) | Inside the agent containers | AI agents, stand-in robot | Free |
| Git + GitHub | Laptop, cloud | Store and share files | Free |
| AWS EC2 (`m7i-flex.large`: 2 CPUs, 8 GB) | Cloud | Cloud computer | Free tier or credits; stop it after use |
| GitHub Codespaces, plan B (2-core) | Cloud | Backup cloud computer | 60 hours each month free |

**Disk space:** keep 15 GB free on each computer (the ROS 2 base image uses about 6.5 GB).

## 6. Simulation first: no robot hardware

We do not have a real robot. Thus we test with two kinds of robot that need no hardware (Figure 4):

- **Simulated robots** in the Gazebo world (Robot 1, Robot 2).
- **A stand-in robot** (Robot 3). It is a small program in its own container. It receives movement commands and sends sensor data, the same as the driver of a real robot.

```mermaid
flowchart LR
    AG["AI agent<br/>same program"] <-->|"commands out,<br/>sensor data in"| SW{"Robot name"}
    SW <--> SR["Simulated robot<br/>robot1, robot2"]
    SW <--> ST["Stand-in robot<br/>robot3"]
    SW <-.-> RR["Real robot<br/>future work"]
    classDef future stroke-dasharray: 5 5,color:#666;
    class RR future;
```

*Figure 4 — The same agent drives a simulated robot, the stand-in robot, or (later) a real robot.*

Guide 4 tells OneModel how to replace the stand-in robot with a real robot. The AI program does not change; the network setup changes, and Guide 4 explains it. If time permits, we also test the AI and the stand-in robot on two separate cloud computers.

## 7. How we keep the cost at zero

- **Software and robots:** all software is free or open source. We need no robot hardware.
- **AWS:** free tier (accounts made on or after 15 July 2025) or free credits, a "zero spend" budget alert, and **stop the computer after each session**.
- **Plan B:** GitHub Codespaces gives 60 hours each month free on a 2-core machine, with no payment card.

**Sources:** [AWS EC2 Free Tier](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-free-tier-usage.html) · [ROS 2 Jazzy discovery settings](https://docs.ros.org/en/jazzy/Tutorials/Advanced/Improved-Dynamic-Discovery.html) · [GitHub Codespaces billing](https://docs.github.com/en/billing/concepts/product-billing/github-codespaces) · [Nav2 multi-robot simulation (Jazzy)](https://docs.ros.org/en/jazzy/p/nav2_bringup/) · Lecturer brief (OneModel project scope).
