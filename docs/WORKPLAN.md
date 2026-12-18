# Robotics AI Simulation Project — 2-Day Work Plan

**Client:** OneModel · **Team:** Person 1 to Person 5 · **Version:** 2.0, 2 Dec 2026 (after technical review)
**Day 1 = Wednesday 2 Dec 2026 · Day 2 = Thursday 3 Dec 2026**

> Written in ASD-STE100 (Simplified Technical English) where possible. Read the [Project Overview](PROJECT_OVERVIEW.md) first. The diagrams show on GitHub. In VS Code, install the extension "Markdown Preview Mermaid Support".
>
> **Status on 11 Dec 2026:** this plan is the plan of 2 Dec and is not changed. For the status of each step and of each requirement, read the [delivery checklist](DELIVERY_CHECKLIST.md). For the findings of the review, read [REVIEW_FINDINGS.md](REVIEW_FINDINGS.md). The group now has 6 members; the plan has 5 roles (see the checklist, section 4).
>
> **One source of truth:** this plan and the overview replace all earlier plans, including the Concept Guide (section 2.2). After step A3, edit the documents **only** in the repository folder `docs/`. The copies in the OneDrive folder are for reading only.

## Contents

1. [How to read this plan](#1-how-to-read-this-plan)
2. [Scope check: gaps, redundancies and changes](#2-scope-check-gaps-redundancies-and-changes)
3. [Lecturer requirements and where we meet them](#3-lecturer-requirements-and-where-we-meet-them)
4. [Fixed decisions and the interface contract](#4-fixed-decisions-and-the-interface-contract)
5. [Team roles and the substitute rule](#5-team-roles-and-the-substitute-rule)
6. [Flow view: the order of the steps](#6-flow-view-the-order-of-the-steps)
7. [Timeline view: who does what, and when](#7-timeline-view-who-does-what-and-when)
8. [Step cards (all parts)](#8-step-cards)
9. [Person view: my steps and my substitute steps](#9-person-view)
10. [Group meetings: what we do together](#10-group-meetings-what-we-do-together)
11. [If a step fails: decision points](#11-if-a-step-fails-decision-points)
12. [FAQ](#12-faq)
13. [Appendix A: the starter files](#appendix-a-the-starter-files)

---

## 1. How to read this plan

- The project has **6 parts (A to F)**. Each part has **steps** (for example, **B2**).
- Each step has one **owner**. Some hard steps have **two people** who work together ("pair").
- Each step has one **substitute**. The substitute does the step **only** if the substitute rule (section 5) applies.
- "**Needs**" = the steps that must be complete before this step can start. Steps with no shared "Needs" can run **at the same time** (in parallel).
- The **difficulty** colour shows length, effort, skill and technical knowledge together:

| Colour | Meaning | Time (approx.) | Skill and knowledge |
| --- | --- | --- | --- |
| 🟢 Green | Easy | Less than 1 hour | Follow the given commands. Little new knowledge. |
| 🟠 Orange | Medium | 1 to 3 hours | A new tool. Some reading and some fault-finding. |
| 🔴 Red | Hard | More than 3 hours, or high risk | Several parts together. Fault-finding across containers or computers. |

- ⭐ = stretch step. Do it only after meeting M3, and only if all other steps are complete.
- Commands in grey boxes run in the **Ubuntu (WSL2) terminal**, in the repository folder `~/robotics-ai-sim`, unless the step says something different.

## 2. Scope check: gaps, redundancies and changes

### 2.1 Gaps and redundancies that this plan fixes

| No. | What we found | Type | Fix in this plan |
| --- | --- | --- | --- |
| 1 | Core task 3 and deliverable 4 need a real robot. We have no robot hardware. | Gap | A **stand-in robot** program (robot3) acts like a real robot driver (C2, C6). An optional test proves the connection **between two computers** (C7 ⭐). Guide 4 explains real robots (F3). |
| 2 | "Cloud" had no provider, no cost limit and no stop rule. | Gap | **AWS EC2** with free tier or credits, a zero-spend budget alert and a stop rule. **Plan B:** GitHub Codespaces (E1–E7). |
| 3 | Several base images were named. | Redundancy | **All our images start FROM `osrf/ros:jazzy-desktop-full`** (already downloaded by the setup kit; about 6.5 GB on disk). |
| 4 | Several tools were named for the video view (web video, Foxglove, RViz). | Redundancy | **One tool:** a browser desktop (noVNC) that shows the live Gazebo window, on the laptop and on the cloud (D1, D2). |
| 5 | "A handful of simulations" was not defined. | Gap | **2 worlds are required** (`diff_drive`, `sandbox`); a 3rd is a stretch. One setting (`WORLD`) selects the world (B2, B3, B5). |
| 6 | "A means of training and testing" was not covered. | Gap | A **reset script** and a **recording script** that saves the laser data (agent input), the commands (agent output) and the positions (B4, D4). |
| 7 | The names and settings between the parts were not agreed. | Gap | **Interface contract** (section 4). |
| 8 | ROS 2 messages often do not pass between Docker containers (shared-memory problem). | Gap | `FASTDDS_BUILTIN_TRANSPORTS=UDPv4` and `ROS_DOMAIN_ID=30` in all containers. |
| 9 | The command message type (`Twist` or `TwistStamped`) can be different in each world. | Gap | The agents **find the type automatically** (`CMD_TYPE=auto`). No setting changes when you change the world. |
| 10 | Terraform is in the skills list, but the brief marks it with "?". | Scope | Stretch step only (E8 ⭐). |
| 11 | The setup scripts were not part of the deliverables. | Gap | They are in the repository (`scripts/`). They install Docker on the cloud computer (E4). |
| 12 | The starter files were copied by hand from this plan. | Redundancy | The starter files come in **`robotics-ai-sim-starter.zip`**. Step A3 unzips and pushes them (30 minutes). |
| 13 | The guides were left to the end. | Risk | The owners write the guides on Day 2, not at the final meeting (F2, F3). |

### 2.2 Changes from the Concept Guide (the Concept Guide is replaced)

| Concept Guide said | This plan says | Reason |
| --- | --- | --- |
| 3 days | **2 days** | The time that is left. |
| Browser view from a camera topic and a web bridge | **noVNC browser desktop** with the live Gazebo window | One tool for the laptop and the cloud. It is interactive (turn, zoom) and needs no camera on the robot. |
| A second laptop or a Raspberry Pi acts as the robot | A **stand-in robot container** (C2, C6). **Optional:** stand-in robot and agent on **two cloud computers** (C7 ⭐). | Docker Desktop on Windows puts containers behind an internal network (NAT). Two Windows laptops cannot reliably connect their containers. Two Linux cloud computers can. |
| 5 open questions for the client | One message with our assumptions (FAQ 11). The questions stay open until the client answers. | We cannot wait for the answers. |

## 3. Lecturer requirements and where we meet them

| Requirement (lecturer brief) | Our output | Steps | Evidence for the delivery checklist |
| --- | --- | --- | --- |
| Core task 1: Docker-based infrastructure for AI simulations | `docker-compose.yml`, 2 Dockerfiles, setup scripts | A3, C1, D1, D2, E4 | A member who did not write the code starts the system from a clean clone |
| Core task 2: multiple AI agents in a shared simulation | 2 robots in 1 world, 2 different agents (`simple_agent`, `circle_agent`) | B2, B3, C3, C4, C5a, C5b | Screen recording + `rqt_graph` picture |
| Core task 3: connect simulations to real robots with ROS 2 | Stand-in robot (robot3), optional two-computer test, Guide 4 | C2, C6, C7 ⭐, F3 | Logs of agent3 driving robot3 (same computer; two computers if C7 is done) |
| Core task 4: select and implement suitable simulations | Worlds `diff_drive` and `sandbox` (+ stretch world) | B2, B3, B5 | Both worlds in the browser view |
| Core task 5: visualise the running system through an interactive UI, streamed from the cloud | Browser view (noVNC) + monitoring windows | D1, D2, D3, E5 | Browser view of the cloud computer |
| "A means of training and testing" | Reset script, test recording (laser, commands, positions), CSV export | B4, D4 | A test recording folder and a CSV file |
| Deliverable 1: Docker deployment scripts and configuration files | Repository files | A3, C1, D1, E6 | GitHub repository |
| Deliverable 2: sample simulation and AI, locally and on the cloud | Local run and cloud run | C5a, C5b, E5 | Demo video |
| Deliverable 3: documentation, add new simulations and AI | `docs/ADD_SIMULATION_AND_AI.md` | F2 | A non-author follows the guide at M4 |
| Deliverable 4: documentation, integrate physical robots | `docs/PHYSICAL_ROBOT_INTEGRATION.md` | F3 | Guide + stand-in robot logs |
| Preferred skill: Terraform (optional) | `cloud/terraform/` | E8 ⭐ | Only if time permits |

## 4. Fixed decisions and the interface contract

Do not change these decisions without agreement at a group meeting.

| Topic | Decision |
| --- | --- |
| Robot software | ROS 2 **Jazzy** |
| Simulator | Gazebo **Harmonic** (comes with ROS 2 Jazzy) |
| Base Docker image | `osrf/ros:jazzy-desktop-full` (already on each laptop from the setup kit; about 6.5 GB on disk) |
| World 1 | `diff_drive` — Gazebo example world, 2 vehicles, **no laser**. Low risk. Use `circle_agent`. |
| World 2 | `sandbox` — TurtleBot3 sandbox world, 2 TurtleBot3 robots **with a laser** (Nav2 minimal TurtleBot3 simulation). Use `simple_agent`. |
| Browser view | noVNC desktop inside the `sim` container, port **6080**. Drawing with the CPU (no graphics card). |
| Cloud | AWS EC2 `m7i-flex.large` (2 CPUs, 8 GB), Ubuntu 24.04, 30 GB disk. Plan B: GitHub Codespaces. |
| Repository | GitHub, name `robotics-ai-sim`. On each laptop: in the WSL home folder `~/robotics-ai-sim` (not in OneDrive). |

**Interface contract** (all parts must use these names):

| Item | Value |
| --- | --- |
| `ROS_DOMAIN_ID` | `30` (all containers) |
| `FASTDDS_BUILTIN_TRANSPORTS` | `UDPv4` (all containers) |
| Robot names | `robot1`, `robot2` (simulation); `robot3` (stand-in robot) |
| Command topic (agent → robot) | `/<robot>/cmd_vel` — `geometry_msgs/msg/Twist` or `TwistStamped`. The agents find the type (`CMD_TYPE=auto`). |
| Laser topic (robot → agent) | `/<robot>/scan` — `sensor_msgs/msg/LaserScan` (not in world `diff_drive`) |
| Position topic (robot → agent, monitor) | `/<robot>/odom` — `nav_msgs/msg/Odometry` |
| Safety rules | An agent stops its robot if the laser data is older than 1 s. The stand-in robot stops if no command arrives for 0.5 s. |
| Settings in `.env` | `WORLD`, `AGENT1`, `AGENT2`, `CMD_TYPE`, `VNC_PASSWORD`, `SCREEN_SIZE`, `HEADLESS`, `ROS_STATIC_PEERS` (C7 only) |
| Compose services | `sim`, `agent1`, `agent2`, `stand_in_robot`, `agent3` |
| Browser view address | `http://localhost:6080/vnc.html` (cloud: through the SSH tunnel, step E5) |

```mermaid
flowchart LR
    subgraph NET["Docker network - ROS_DOMAIN_ID 30 - messages over UDP"]
        direction LR
        SIM["sim container<br/>Gazebo world + bridge<br/>+ browser view :6080"]
        A1["agent1 container<br/>ROBOT_NAME=robot1"]
        A2["agent2 container<br/>ROBOT_NAME=robot2"]
        SR["stand_in_robot container<br/>ROBOT_NAME=robot3"]
        A3["agent3 container<br/>ROBOT_NAME=robot3"]
    end
    A1 -->|/robot1/cmd_vel| SIM
    SIM -->|"/robot1/scan, /robot1/odom"| A1
    A2 -->|/robot2/cmd_vel| SIM
    SIM -->|"/robot2/scan, /robot2/odom"| A2
    A3 -->|/robot3/cmd_vel| SR
    SR -->|"/robot3/scan, /robot3/odom"| A3
```

*Figure 1 — The containers and the messages between them (interface contract)*

## 5. Team roles and the substitute rule

**At meeting M1, write a name next to each person.** Use the "best fit" column to choose.

| Person | Name | Main role | Owns | Best fit | Substitute for |
| --- | --- | --- | --- | --- | --- |
| Person 1 | _________ | Coordinator, GitHub, documents, test tools | Parts A, F; steps B4, D3, D4; pair on D1 | Organiser; likes data and Python | Person 4 (Part D) |
| Person 2 | _________ | Simulation worlds | Part B | Likes 3D and robots; can read Python | Person 3 (Part C) |
| Person 3 | _________ | AI agents and stand-in robot | Part C | Strongest in Python | Person 2 (Part B) |
| Person 4 | _________ | Simulation container and browser view | Steps D1, D2; pair on E5 | Comfortable with Linux and Docker | Person 5 (Part E) |
| Person 5 | _________ | Cloud (AWS) | Part E; step C7 | Has the AWS account with the most credits | Person 1 (Parts A, F) |

**The substitute rule.** The substitute starts a step **only** when one of these conditions is true:

1. The owner is absent from a group meeting and does not answer in the group chat within 30 minutes.
2. The owner reports no progress on a **critical-path step** (A3, D1, D2, C5a, B3, C5b, E5) for **1 hour**, or on any other step for **2 hours**.
3. The group decides at a meeting that the substitute takes the step.

A blocked owner writes "BLOCKED: <step> — <problem>" in the chat **at once**. When a substitute starts a step, the substitute writes "I take step X". Only one person works on a step at a time (except pair steps). For a **pair step**, if one person is absent, the other person continues and the substitute joins.

```mermaid
flowchart LR
    P1["Person 1<br/>Parts A, F + test tools"] -->|covers| P4["Person 4<br/>Part D"]
    P4 -->|covers| P5["Person 5<br/>Part E"]
    P5 -->|covers| P1
    P2["Person 2<br/>Part B"] -->|covers| P3["Person 3<br/>Part C"]
    P3 -->|covers| P2
```

*Figure 2 — Who covers whom*

## 6. Flow view: the order of the steps

Arrows show "must be complete before". Steps on different arrows can run at the same time. Hexagons are the group meetings. Dotted arrows are needed only in some cases.

```mermaid
flowchart TB
    M1{{"M1 Kickoff<br/>Day 1 09:00"}}

    subgraph PA["Part A - GitHub - P1"]
        A1["A1 Create repo<br/>P1"]:::g --> A2["A2 Invite members<br/>P1"]:::g
        A1 --> A3["A3 Unzip starter files, push<br/>P1"]:::g
        A2 --> A4["A4 P2-P5 clone<br/>P2-P5"]:::g
        A3 --> A4
        A4 --> A5["A5 Git routine<br/>P1"]:::g
    end

    subgraph PB["Part B - Worlds - P2"]
        B1["B1 Test Gazebo<br/>P2"]:::g --> B2["B2 World diff_drive<br/>P2"]:::o
        B2 --> B3["B3 World sandbox<br/>P2 + P3"]:::r
        B3 --> B5["B5 Third world<br/>P2 - stretch"]:::o
    end

    subgraph PC["Part C - Agents - P3"]
        C1["C1 Agent image<br/>P3"]:::g --> C2["C2 Stand-in robot<br/>P3"]:::o
        C2 --> C3["C3 simple_agent<br/>P3"]:::o
        C1 --> C4["C4 circle_agent<br/>P3"]:::g
        C4 --> C5a["C5a Agents in diff_drive<br/>P3 + P4"]:::o
        C3 --> C5b["C5b Agents in sandbox<br/>P3 + P2"]:::r
        C3 --> C6["C6 Real-robot path<br/>P3"]:::o
        C7["C7 Two-computer test<br/>P5 + P3 - stretch"]:::r
    end

    subgraph PD["Part D - View and test tools - P4, P1"]
        D1["D1 Browser desktop image<br/>+ laser check - P4 + P1"]:::r --> D2["D2 Worlds in the view<br/>P4"]:::o
        B4["B4 Reset script<br/>P1"]:::g
        D3["D3 Monitoring<br/>P1"]:::g
        D4["D4 Test recording + CSV<br/>P1"]:::o
    end

    subgraph PE["Part E - Cloud - P5"]
        E1["E1 AWS account check<br/>P5"]:::g --> E2["E2 Budget alert<br/>P5"]:::g
        E2 --> E3["E3 Launch EC2<br/>P5"]:::o
        E3 --> E4["E4 SSH + Docker on EC2<br/>P5"]:::o
        E4 --> E5["E5 Deploy on cloud<br/>P5 + P4"]:::r
        E5 --> E6["E6 Cloud guide + stop<br/>P5"]:::g
        E7["E7 Plan B Codespaces<br/>P4 - if needed"]:::o
        E8["E8 Terraform<br/>P5 - stretch"]:::r
    end

    subgraph PF["Part F - Documents - P1"]
        F1["F1 README<br/>P1"]:::g
        F2["F2 Guide 3: add sim and AI<br/>P2 + P3"]:::o
        F3["F3 Guide 4: real robots<br/>P3 + P5"]:::o
        F4["F4 Delivery checklist<br/>P1"]:::g
        F5["F5 Demo video + handover<br/>P1 + P4"]:::o
    end

    M2{{"M2 Integration 1<br/>Day 1 19:00"}}
    M3{{"M3 Check + freeze<br/>Day 2 12:30"}}
    M4{{"M4 Final test<br/>Day 2 18:00"}}

    M1 --> A1 & B1 & E1
    A4 --> B2 & C1 & D1 & E4
    A3 --> F1
    D1 --> D2
    B2 --> D2
    D1 -.->|"to see the robots"| B3
    D2 --> C5a
    B2 --> C5a
    C5a --> M2
    C3 --> M2
    M2 --> E5
    M2 --> B4 & D3 & D4
    B3 --> C5b
    C5b --> M3
    E5 --> M3
    M3 -.->|"only if AWS is blocked"| E7
    M3 -.-> B5 & C7 & E8
    E5 --> C7
    C6 --> C7
    B2 --> F2
    C4 --> F2
    C6 --> F3
    E5 --> F3
    F2 --> M4
    F3 --> M4
    E6 --> M4
    F1 --> F4
    M4 --> F4 & F5

    classDef g fill:#d8f0d8,stroke:#2e7d32,color:#000;
    classDef o fill:#ffe3c2,stroke:#e65100,color:#000;
    classDef r fill:#ffd0d0,stroke:#c62828,color:#000;
    classDef m fill:#e8e8e8,stroke:#555,color:#000;
    class M1,M2,M3,M4 m;
```

*Figure 3 — Flow view. Green = easy, orange = medium, red = hard.*

**The critical path** (a delay here delays the end): **A1 → A3 → A4 → D1 → D2 → C5a → M2 → E5 → M3 → M4 → F5**. Help on these steps first. **C5b** (sandbox) runs in parallel with E5 on Day 2 morning.

**Steps that start at once on Day 1 morning:** A1–A3 (P1), B1 (P2), E1–E3 (P5). These do not need the repository. P2, P3 and P4 clone (A4) when P1 posts "A3 done" (about 09:45–10:15).

## 7. Timeline view: who does what, and when

Change the clock times at M1 if necessary. Keep the order.

| Time | Person 1 | Person 2 | Person 3 | Person 4 | Person 5 |
| --- | --- | --- | --- | --- | --- |
| **Day 1, 09:00–09:45** | **M1 Kickoff (all)** | | | | |
| **Day 1, Block 1** 09:45–13:00 | A1 → A2 → A3 (post "A3 done") → A5 → F1 | B1, then A4, B2 | A4 (after "A3 done"), C1, C2 | A4 (after "A3 done"), D1 | E1, E2, E3, then A4 |
| **Day 1, Block 2** 14:00–18:00 | Pair with P4 on D1 (laser check), then D2 help | B3 (study; test when D1 works) | C3, C4, then C5a with P4 | D1 (finish), D2, C5a with P3 | E4 |
| **Day 1, 19:00–20:00** | **M2 Integration 1 (all) — show C5a** | | | | |
| **Day 2, Block 3** 08:30–12:30 | B4, D3, D4 | B3 (finish), C5b with P3 | C5b with P2 | E5 with P5 | E5 with P4 |
| **Day 2, 12:30–13:00** | **M3 Check and feature freeze (all)** | | | | |
| **Day 2, Block 4** 13:30–17:30 | F4, F1 (update), plan F5 | F2 (simulation section). B5 ⭐ | C6, F2 (AI section), F3 (robot section) | E7 only if decided at M3; else help C7 | E6, F3 (network section). C7 ⭐ with P3, E8 ⭐ |
| **Day 2, 18:00–19:30** | **M4 Final test, demo video, handover (all)** | | | | |

## 8. Step cards

Each card gives: **who**, **needs**, **difficulty**, **what to do**, and **done when** (the check that shows the step is complete).

### Part A — GitHub repository (owner: Person 1, substitute: Person 5)

| ID | Step | Owner | Pair | Substitute | Needs | Diff. | When |
| --- | --- | --- | --- | --- | --- | --- | --- |
| A1 | Create the GitHub repository | P1 | — | P5 | M1 | 🟢 | Day 1, Block 1 |
| A2 | Invite the members | P1 | — | P5 | A1 | 🟢 | Day 1, Block 1 |
| A3 | Unzip the starter files into the repository and push | P1 | — | P5 | A1 | 🟢 | Day 1, Block 1 |
| A4 | Clone the repository into WSL (P2–P5) | P2–P5 | — | P1 helps | A2, A3 | 🟢 | Day 1, Block 1 |
| A5 | Agree on the Git routine | P1 | — | P5 | A4 | 🟢 | Day 1, Block 1 |

**Is a GitHub repository necessary? Yes.** Deliverable 1 is a set of scripts and configuration files. The repository is how we deliver them, how 5 people share work, and how the cloud computer gets the files (`git clone`).

**A1 — Create the GitHub repository** 🟢 · P1 (substitute P5)
1. Go to https://github.com/new and sign in.
2. Repository name: `robotics-ai-sim`. Description: `OneModel Robotics AI Simulation and Infrastructure Setup`.
3. Select **Public**. (A public repository is easy to clone on the cloud computer. If the lecturer or the client wants it private, select Private and read FAQ 8.)
4. Do **not** add a README, a `.gitignore` or a licence. (The starter files have them. The client decides the licence later.)
5. Click **Create repository**. Put the address in the group chat.
- **Done when:** all members can open the repository address.

**A2 — Invite the members** 🟢 · P1 (substitute P5)
1. Collect the GitHub user name of each member at M1.
2. In the repository: **Settings → Collaborators → Add people**. Add each member.
3. Each member opens the invitation email and clicks **Accept invitation**.
- **Done when:** 4 invitations show "accepted".

**A3 — Unzip the starter files into the repository and push** 🟢 · P1 (substitute P5)
1. In the Ubuntu terminal, set Git once (same as A4 step 1), then:
   ```bash
   cd ~
   unzip "/mnt/c/Users/<you>/OneDrive/Documents/ALL DOCUMENTS/CODE_PROJECTS/ROBOTICS_PROJECT/robotics-ai-sim-starter.zip"
   cd robotics-ai-sim
   git init -b main
   git remote add origin https://github.com/<owner>/robotics-ai-sim.git
   ```
2. Check the files and the compose file:
   ```bash
   cp .env.example .env
   docker compose config --services
   ```
   The last command must show `sim`, `agent1`, `agent2`.
3. Push:
   ```bash
   git add . && git commit -m "A3: add starter files" && git push -u origin main
   ```
4. Post "A3 done" in the group chat.
- **Done when:** GitHub shows the folders `docker/`, `sim/`, `agents/`, `stand_in_robot/`, `scripts/`, `docs/`.

**A4 — Clone the repository into WSL** 🟢 · P2, P3, P4, P5 (P1 helps) · start after "A3 done"
1. Open the **Ubuntu 24.04** terminal. Set your Git name and email (one time only):
   ```bash
   git config --global user.name "Your Name"
   git config --global user.email "you@example.com"
   git config --global core.autocrlf input
   git config --global credential.helper "/mnt/c/Program\ Files/Git/mingw64/bin/git-credential-manager.exe"
   ```
   The last line lets Windows remember your GitHub sign-in.
2. Clone and make your own branch:
   ```bash
   cd ~ && git clone https://github.com/<owner>/robotics-ai-sim.git && cd robotics-ai-sim
   git switch -c <your-branch>
   cp .env.example .env
   ```
   Branch names: `p1-docs`, `p2-worlds`, `p3-agents`, `p4-view`, `p5-cloud`.
3. Open the folder in VS Code: `code .` (accept the "WSL" extension).
- **Done when:** `git status` shows your branch name, and `ls` shows the repository files.

**A5 — Agree on the Git routine** 🟢 · P1 (substitute P5)
Explain this routine at M2. It is also in `README.md`.

```mermaid
flowchart LR
    S["Start of work:<br/>git switch my-branch<br/>git pull origin main"] --> W["Work on<br/>my own files only"]
    W --> C["Save:<br/>git add file<br/>git commit -m 'B2: text'"]
    C --> P["Share:<br/>git push -u origin my-branch"]
    P --> R["On GitHub:<br/>open a Pull Request<br/>into main"]
    R --> M["P1 merges<br/>at M2, M3, M4<br/>or on request"]
    M --> S
```

*Figure 4 — The Git routine*

Rules: (1) Edit only the files that you own. (2) In `docker-compose.yml`, edit only your own service block. (3) Start each commit message with the step ID, for example `C3: tune safe distance`. (4) Never commit `.env` or a `.pem` key file.
- **Done when:** each member has pushed one commit to their branch.

### Part B — Simulation worlds (owner: Person 2, substitute: Person 3)

| ID | Step | Owner | Pair | Substitute | Needs | Diff. | When |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B1 | Test Gazebo and ROS 2 in the base image | P2 | — | P3 | M1 | 🟢 | Day 1, Block 1 |
| B2 | World 1 `diff_drive` with robot1 and robot2 | P2 | — | P3 | B1, A4 | 🟠 | Day 1, Block 1 |
| B3 | World 2 `sandbox` with two TurtleBot3 robots | P2 | P3 | P1 joins | B2 (D1 to see it) | 🔴 | Day 1, Block 2 → Day 2, Block 3 |
| B4 | Reset script for training and test runs | P1 | — | P2 | M2 (D2 running) | 🟢 | Day 2, Block 3 |
| B5 ⭐ | A third world | P2 | — | P3 | B3, M3 | 🟠 | Day 2, Block 4 |

**B1 — Test Gazebo and ROS 2 in the base image** 🟢 · P2 (substitute P3)
1. Start a temporary container: `docker run --rm -it osrf/ros:jazzy-desktop-full bash`
2. In the container:
   ```bash
   timeout 20 gz sim -s -r diff_drive.sdf; echo "exit code: $?"
   ros2 pkg list | grep ros_gz
   ```
   Exit code 124 is correct (`timeout` stopped Gazebo). The second command must show `ros_gz_bridge` and `ros_gz_sim`.
3. Type `exit`.
- **Done when:** Gazebo ran for 20 s with no `[Err]` lines, and the `ros_gz` packages show.

**B2 — World 1 `diff_drive`** 🟠 · P2 (substitute P3)
`sim/launch/diff_drive.launch.py` starts the Gazebo example world with 2 vehicles. A **bridge** changes the Gazebo names to the contract names (`/robot1/...`, `/robot2/...`).
1. Test without a window (you do not need D1 for this test):
   ```bash
   docker run --rm -it -e HEADLESS=1 -e FASTDDS_BUILTIN_TRANSPORTS=UDPv4 \
     -v ~/robotics-ai-sim/sim:/sim osrf/ros:jazzy-desktop-full bash
   ```
2. In the container:
   ```bash
   ros2 launch /sim/launch/diff_drive.launch.py > /tmp/sim.log 2>&1 &
   sleep 15
   ros2 topic list | grep robot
   ros2 topic echo --once /robot1/odom | grep -A3 position
   ros2 topic pub -r 10 -t 30 /robot1/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.5}}"
   ros2 topic echo --once /robot1/odom | grep -A3 position
   ros2 topic echo --once /robot2/odom | grep -A3 position
   ```
3. Compare the two `robot1` positions. `x` must be larger after the `pub` command. `robot2` must not move.
- **Done when:** the 4 topics `/robot1/cmd_vel`, `/robot1/odom`, `/robot2/cmd_vel`, `/robot2/odom` exist, and a command moves only robot1. Tell P3 and P4 in the chat.

**B3 — World 2 `sandbox`** 🔴 · P2 with P3 (P3 joins after C4; P1 joins if one is absent)
`sim/launch/sandbox.launch.py` copies the method of the Nav2 TurtleBot3 launch files: it makes the world file, starts the Gazebo server and window, waits `SPAWN_DELAY` seconds (default 10), then adds each robot with a **namespace** (`robot1`, `robot2`).

```mermaid
flowchart TB
    L["sandbox.launch.py"] --> X["1. xacro: make the world file<br/>tb3_sandbox.sdf.xacro to /tmp/sandbox_xxx.sdf"]
    X -->|"when the file exists"| S["2. gz sim -s: Gazebo server<br/>physics and laser sensors"]
    X -->|"when the file exists, not HEADLESS"| G["3. gz sim -g: Gazebo window<br/>shows in the browser view"]
    X -->|"when the file exists"| T["4. Wait SPAWN_DELAY seconds<br/>the server loads the world"]
    T --> R1["5. spawn_tb3.launch.py<br/>namespace robot1, position -2.0, -0.5"]
    T --> R2["6. spawn_tb3.launch.py<br/>namespace robot2, position -2.0, 0.5"]
    R1 --> T1["/robot1/scan, /robot1/cmd_vel, /robot1/odom"]
    R2 --> T2["/robot2/scan, /robot2/cmd_vel, /robot2/odom"]
```

*Figure 5 — What `sandbox.launch.py` does*

1. **Before D1 is ready (study):** check the file names and arguments that the launch file uses:
   ```bash
   docker run --rm -it osrf/ros:jazzy-desktop-full bash -c \
     "apt-get update -qq && apt-get install -y -qq ros-jazzy-nav2-minimal-tb3-sim >/dev/null && \
      ls /opt/ros/jazzy/share/nav2_minimal_tb3_sim/{launch,worlds,urdf} && \
      ros2 launch nav2_minimal_tb3_sim spawn_tb3.launch.py --show-args"
   ```
   If a file name or an argument name is different, change `sandbox.launch.py`.
2. **When D1 passed its laser check and D2 works:** set `WORLD=sandbox` in `.env`, then:
   ```bash
   docker compose up -d --build sim
   docker compose logs -f sim        # wait until the robots are added; Ctrl+C stops the log
   ```
   Open `http://localhost:6080/vnc.html`. Wait up to 2 minutes (the CPU draws the 3D picture). You must see 2 robots. If the robots are missing, set `SPAWN_DELAY=20` in `.env` and start again.
3. Check the topics and the message type:
   ```bash
   scripts/ros.sh sim ros2 topic list | grep robot
   scripts/ros.sh sim ros2 topic info /robot1/cmd_vel
   scripts/ros.sh sim ros2 topic hz /robot1/scan      # Ctrl+C after 5 s
   ```
   Write the type of `/robot1/cmd_vel` in the chat. The agents find it automatically; the type is only needed for manual commands.
4. Move robot1 only (use the line that matches the type):
   ```bash
   scripts/ros.sh sim ros2 topic pub -r 10 -t 30 /robot1/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.2}}"
   scripts/ros.sh sim ros2 topic pub -r 10 -t 30 /robot1/cmd_vel geometry_msgs/msg/TwistStamped "{twist: {linear: {x: 0.2}}}"
   ```
- **Done when:** both robots show in the browser view; `/robot1/scan` and `/robot2/scan` publish data; a command moves only robot1.
- **If blocked for 1 hour:** go to section 11, decision point 1.

**B4 — Reset script** 🟢 · P1 (substitute P2) · Day 2, Block 3
`scripts/reset_world.sh` puts the robots back at the start. In `sandbox` it moves each robot with Gazebo's `set_pose` service (the simulation clock continues). In other worlds it resets the full world.
1. Start a world. Let the agents move the robots for 30 s.
2. Run `scripts/reset_world.sh`.
- **Done when:** in both worlds, the robots go back to the start position and the agents continue. If a robot does not move back, write this in Guide 3.

**B5 ⭐ — A third world** 🟠 · P2 (substitute P3) · only after M3
1. Find the Gazebo example worlds: `docker compose exec sim bash -c 'ls $(dirname $(find / -name diff_drive.sdf 2>/dev/null | head -n1))'`.
2. Select a world with a moving vehicle. Copy `diff_drive.launch.py` to `<new_world>.launch.py`. Change the world file name and the bridge topic names.
- **Done when:** `WORLD=<new_world>` shows the world, and `/robot1/cmd_vel` moves a vehicle.

### Part C — AI agents and the stand-in robot (owner: Person 3, substitute: Person 2)

| ID | Step | Owner | Pair | Substitute | Needs | Diff. | When |
| --- | --- | --- | --- | --- | --- | --- | --- |
| C1 | Build the agent image | P3 | — | P2 | A4 | 🟢 | Day 1, Block 1 |
| C2 | Stand-in robot (robot3) | P3 | — | P2 | C1 | 🟠 | Day 1, Block 1 |
| C3 | AI agent 1: `simple_agent` | P3 | — | P2 | C2 | 🟠 | Day 1, Block 2 |
| C4 | AI agent 2: `circle_agent` | P3 | — | P2 | C1 | 🟢 | Day 1, Block 2 |
| C5a | Agents drive the robots in `diff_drive` | P3 | P4 | P2 | C4, D2, B2 | 🟠 | Day 1, Block 2 (before M2) |
| C5b | Agents drive the robots in `sandbox` | P3 | P2 | P1 joins | C3, B3, C5a | 🔴 | Day 2, Block 3 |
| C6 | Real-robot path with the stand-in robot (same computer) | P3 | — | P2 | C3 | 🟠 | Day 2, Block 4 |
| C7 ⭐ | Real-robot path between two computers | P5 | P3 | P4 | C6, E5, M3 | 🔴 | Day 2, Block 4 |

All agents use `agents/robot_interface.py`. It finds the message type of `/<robot>/cmd_vel` (`Twist` or `TwistStamped`) and sends commands in that type. The `agents/` and `stand_in_robot/` folders are mounted into the containers, so a changed or new agent file works without a rebuild (`docker compose up -d` is enough).

**C1 — Build the agent image** 🟢 · P3 (substitute P2)
```bash
docker compose build agent1
docker compose run --rm --no-deps agent1 python3 -c "import rclpy; print('rclpy OK')"
```
- **Done when:** the last command shows `rclpy OK`.

**C2 — Stand-in robot** 🟠 · P3 (substitute P2)
`stand_in_robot/fake_robot.py` acts like the driver of a real robot in a 4 m × 4 m room. It receives `/robot3/cmd_vel` and sends `/robot3/odom` and `/robot3/scan`. Like a real driver, it stops if no command arrives for 0.5 s.
```bash
docker compose --profile robot up -d stand_in_robot
scripts/ros.sh stand_in_robot ros2 topic list
scripts/ros.sh stand_in_robot ros2 topic pub -r 10 -t 20 /robot3/cmd_vel geometry_msgs/msg/Twist "{linear: {x: 0.3}}"
docker compose logs --tail 3 stand_in_robot
```
- **Done when:** the topic list shows the 3 `/robot3/...` topics; the log shows `commands received: 20` and a position `x` near 0.6 (2 s × 0.3 m/s); after the commands stop, `x` does not change.

**C3 — AI agent 1: `simple_agent`** 🟠 · P3 (substitute P2)
The agent goes forward. If the laser sees an object nearer than 0.6 m ahead, it turns. If no laser data arrives, it stops. Test it with the stand-in robot (no simulation needed):
```bash
docker compose --profile robot up -d stand_in_robot agent3
docker compose logs -f agent3 stand_in_robot     # Ctrl+C stops the log
```
- **Done when:** the agent log shows `Sending Twist messages on /robot3/cmd_vel` and `scans received` increasing; the robot position changes and stays between -1.8 and 1.8.

**C4 — AI agent 2: `circle_agent`** 🟢 · P3 (substitute P2)
Stop agent3 first, so that only one agent drives robot3:
```bash
docker compose stop agent3
docker compose --profile robot run --rm -e ROBOT_NAME=robot3 agent3 python3 /agents/circle_agent.py
```
In a second terminal: `docker compose logs --tail 3 stand_in_robot`. Stop with Ctrl+C.
- **Done when:** the stand-in robot position changes in a circle (x and y go up and down).

**C5a — Agents drive the robots in `diff_drive`** 🟠 · P3 with P4 (substitute P2) · before M2

```mermaid
flowchart LR
    ENV[".env file<br/>WORLD, AGENT1, AGENT2"] --> DC["docker compose up -d --build"]
    DC --> SIM["sim<br/>world + robot1 + robot2"]
    DC --> AG1["agent1<br/>ROBOT_NAME=robot1"]
    DC --> AG2["agent2<br/>ROBOT_NAME=robot2"]
    AG1 <-->|"/robot1/..."| SIM
    AG2 <-->|"/robot2/..."| SIM
    SIM --> VIEW["Browser view<br/>localhost:6080"]
```

*Figure 6 — Full local run*

```bash
WORLD=diff_drive AGENT1=circle_agent AGENT2=circle_agent docker compose up -d --build
docker compose logs --tail 5 agent1 agent2
```
- **Done when:** in the browser view, both vehicles drive in circles; each agent log shows `Sending Twist messages`. Save a screenshot as `docs/evidence/two_agents_diff_drive.png`.

**C5b — Agents drive the robots in `sandbox`** 🔴 · P3 with P2 (P1 joins if one is absent)
```bash
docker compose down
WORLD=sandbox AGENT1=simple_agent AGENT2=circle_agent docker compose up -d
docker compose logs -f agent1        # Ctrl+C stops the log
```
- robot1 must turn away from the walls. robot2 must drive in a circle.
- If a robot does not move: (a) `docker compose logs agent1` — which message type did the agent find? (b) If the log shows "not found after 90 s", the world started slowly: `docker compose restart agent1 agent2`. (c) Read FAQ 5 and FAQ 6.
- **Done when:** 2 different agents drive 2 robots at the same time in `sandbox`. Save a screenshot as `docs/evidence/two_agents_sandbox.png`.

**C6 — Real-robot path with the stand-in robot** 🟠 · P3 (substitute P2)
```bash
docker compose --profile robot up -d
docker compose logs --tail 5 agent3 stand_in_robot > docs/evidence/stand_in_robot_log.txt
```
Explain in Guide 4 (F3): agent3 is the **same program** as agent1. Only `ROBOT_NAME` changes. A real robot driver that uses the same topic names replaces the `stand_in_robot` container. This test is on **one computer**; C7 tests two computers.
- **Done when:** the log file shows agent3 commands and the stand-in robot moving.

**C7 ⭐ — Real-robot path between two computers** 🔴 · P5 with P3 (substitute P4) · only after M3

```mermaid
flowchart LR
    subgraph VPC["AWS - same subnet - security group allows UDP inside the group"]
        A["Computer A: EC2 robotics-sim<br/>stand_in_robot container<br/>host network<br/>ROS_STATIC_PEERS = B private IP"]
        B["Computer B: EC2 robotics-robot-test<br/>agent3 container<br/>host network<br/>ROS_STATIC_PEERS = A private IP"]
    end
    B -->|"/robot3/cmd_vel"| A
    A -->|"/robot3/scan, /robot3/odom"| B
```

*Figure 7 — Two-computer test. Computer A acts as the robot.*

1. Launch a second EC2 computer like E3, with these changes: name `robotics-robot-test`, type **t3.micro** (free tier), storage **20 GiB**, and the **same security group** as computer A. (The extra 20 GiB costs a few US cents from the credits. Terminate it after the test.)
2. In the security group, add an inbound rule: type **All UDP**, source = **the security group itself** (select its `sg-...` ID).
3. On computer B: clone the repository and run `bash scripts/setup_robotics_stack.sh --skip-terraform` (like E4).
4. Find the **private** IP address of each computer (EC2 console, "Private IPv4 address").
5. On computer A (stop the full system first: `docker compose down`):
   ```bash
   echo "ROS_STATIC_PEERS=<private IP of B>" >> .env
   docker compose -f docker-compose.yml -f docker-compose.robot-host.yml --profile robot up -d --no-deps stand_in_robot
   ```
6. On computer B:
   ```bash
   cp .env.example .env && echo "ROS_STATIC_PEERS=<private IP of A>" >> .env
   docker compose -f docker-compose.yml -f docker-compose.robot-host.yml --profile robot up -d --no-deps agent3
   docker compose logs --tail 5 agent3
   ```
7. On computer A: `docker compose logs --tail 5 stand_in_robot > docs/evidence/two_computer_robot_log.txt`
8. Terminate computer B (**Instance state → Terminate**).
- **Done when:** the stand-in robot log on computer A shows commands from agent3 on computer B, and the position changes.

### Part D — Browser view and test tools (owners: Person 4 and Person 1, substitute: Person 1 / Person 4)

| ID | Step | Owner | Pair | Substitute | Needs | Diff. | When |
| --- | --- | --- | --- | --- | --- | --- | --- |
| D1 | Build the `sim` image with a browser desktop; laser check | P4 | P1 (Block 2) | P5 joins | A4 | 🔴 | Day 1, Blocks 1–2 |
| D2 | Show the worlds in the browser view | P4 | — | P1 | D1, B2 | 🟠 | Day 1, Block 2 |
| D3 | Monitoring windows | P1 | — | P4 | M2 | 🟢 | Day 2, Block 3 |
| D4 | Test recording and CSV export | P1 | — | P4 | M2 | 🟠 | Day 2, Block 3 |

**D1 — Build the `sim` image with a browser desktop; laser check** 🔴 · P4, with P1 in Block 2 (P5 joins if one is absent)

```mermaid
flowchart LR
    GZ["Gazebo window<br/>and laser sensors"] --> XV["Xvfb<br/>virtual screen :1<br/>CPU drawing (llvmpipe)"]
    XV --> VNC["x11vnc<br/>VNC server, port 5900<br/>password"]
    VNC --> WS["websockify + noVNC<br/>web page, port 6080"]
    WS --> BR["Web browser<br/>localhost:6080/vnc.html"]
```

*Figure 8 — How the browser view works inside the `sim` container*

1. Build the image (5–15 minutes the first time): `docker compose build sim`
2. Start the test world: `WORLD=shapes docker compose up sim`
3. Open `http://localhost:6080/vnc.html`, click **Connect**, type the `VNC_PASSWORD` from `.env`. Within 1 minute you must see Gazebo with simple shapes. Turn the view with the mouse. Stop with Ctrl+C.
4. **Laser check** (this finds the main risk of B3 early). Laser sensors in Gazebo need the same CPU drawing:
   ```bash
   docker compose run --rm sim bash -c '
     Xvfb :1 -screen 0 1280x720x24 & sleep 3; export DISPLAY=:1
     F=$(find / -name "gpu_lidar_sensor.sdf" -path "*worlds*" 2>/dev/null | head -n1); echo "World: $F"
     timeout 60 gz sim -r -s "$F" > /tmp/gz.log 2>&1 &
     sleep 30
     T=$(gz topic -l | grep -i lidar | grep -v points | head -n1); echo "Topic: $T"
     timeout 10 gz topic -e -t "$T" -n 1 | grep -m 3 ranges'
   ```
   If `World:` is empty, list the example worlds (B5 step 1) and use a world name with `lidar` in it.
- **Done when:** the Gazebo window shows in the browser, the mouse turns the view, **and** the laser check shows `ranges:` values. Tell P2 at once. If the laser check fails, go to section 11, decision point 2.

**D2 — Show the worlds in the browser view** 🟠 · P4 (substitute P1)
1. In `.env`, set `WORLD=diff_drive` and a new `VNC_PASSWORD` (the start log warns if it is still `change-me`).
2. `docker compose up -d sim`. Open the browser view. You must see 2 vehicles.
3. If the laptop is slow, set `SCREEN_SIZE=1280x720`.
- **Done when:** a change of `WORLD` only changes the world in the browser view. Tell P2 and P3.

**D3 — Monitoring windows** 🟢 · P1 (substitute P4)
1. With the full system running, run `scripts/monitor.sh`.
2. In the browser view, `rqt_graph` shows each agent and its robot topics; a second window shows the message rate of `/robot1/odom`.
- **Done when:** a screenshot `docs/evidence/rqt_graph.png` shows `agent1` → `/robot1/cmd_vel` and `agent2` → `/robot2/cmd_vel`.

**D4 — Test recording and CSV export** 🟠 · P1 (substitute P4)
1. With the full system running, run `scripts/record_test.sh 60`. It records the laser data (agent input), the commands (agent output) and the positions for 60 s in `tests/run_<date>_<time>/`, and shows a summary. It stops with an error if the recording fails.
2. Export the robot1 positions as CSV, then plot the path in Python (pandas + matplotlib):
   ```bash
   scripts/ros.sh sim bash -c "timeout 20 ros2 topic echo --csv /robot1/odom > /tests/robot1_odom.csv"
   ```
3. Write the test-run steps in Guide 3 (F2): reset (B4) → record (D4) → export → compare.
- **Done when:** `tests/run_.../` has a recording with messages on the topics of the current world, and a plot of the robot path exists in `docs/evidence/`.

### Part E — Cloud (owner: Person 5, substitute: Person 4)

| ID | Step | Owner | Pair | Substitute | Needs | Diff. | When |
| --- | --- | --- | --- | --- | --- | --- | --- |
| E1 | Select the AWS account; check the free tier | P5 | — | P4 | M1 | 🟢 | Day 1, Block 1 |
| E2 | Set a zero-spend budget alert | P5 | — | P4 | E1 | 🟢 | Day 1, Block 1 |
| E3 | Launch the EC2 computer | P5 | — | P4 | E2 | 🟠 | Day 1, Block 1 |
| E4 | Connect with SSH; install Docker | P5 | — | P4 | E3, A4 | 🟠 | Day 1, Block 2 |
| E5 | Deploy the full system on the cloud | P5 | P4 | P1 joins | E4, M2 passed | 🔴 | Day 2, Block 3 |
| E6 | Cloud guide; stop the computer | P5 | — | P4 | E5 | 🟢 | Day 2, Block 4 |
| E7 | Plan B: GitHub Codespaces | P4 | — | P5 | M3 decision | 🟠 | Only if AWS is blocked |
| E8 ⭐ | Terraform file for the EC2 computer | P5 | — | P4 | E3, M3 | 🔴 | Day 2, Block 4 |

**E1 — Select the AWS account; check the free tier** 🟢 · P5 (substitute P4)
1. At M1, select the account that has the most free credits.
2. Sign in to the AWS console. Open **Billing and Cost Management → Credits**. Write down the remaining credit.
3. Select one region and use it always, for example **Europe (Ireland) eu-west-1**.
- **Done when:** the group knows the account, the region and the credit amount.

**E2 — Set a zero-spend budget alert** 🟢 · P5 (substitute P4)
**Billing and Cost Management → Budgets → Create budget → Use a template (simplified) → Zero spend budget.** Email recipients: Person 5 and Person 1. Click **Create budget**.
- **Done when:** the budget shows in the list.

**E3 — Launch the EC2 computer** 🟠 · P5 (substitute P4)
1. **EC2 → Instances → Launch instances**. Name: `robotics-sim`. AMI: **Ubuntu Server 24.04 LTS, 64-bit (x86)**.
2. Instance type: **`m7i-flex.large`** (2 CPUs, 8 GB). Look for the label "Free tier eligible". If there is no label, the computer uses the credits; write down the price for each hour.
3. Key pair: **Create new key pair** → `robotics-key` → RSA → `.pem` → download. **Never put it in GitHub.**
4. Network settings → **Create security group** → allow SSH from **My IP** only. Do **not** open port 6080. (The browser view goes through an SSH tunnel, step E5.)
5. Storage: **30 GiB, gp3**. Click **Launch instance**. Copy the **Public IPv4 address**.
- **Done when:** the instance state is "Running".

**E4 — Connect with SSH; install Docker** 🟠 · P5 (substitute P4)

```mermaid
flowchart LR
    L["Laptop<br/>Ubuntu WSL2 terminal"] -->|"ssh -i robotics-key.pem<br/>-L 6080:localhost:6080"| E["EC2 computer<br/>Ubuntu 24.04"]
    E -->|git clone| G[("GitHub repository")]
    E --> S["scripts/setup_robotics_stack.sh<br/>installs Docker, downloads the ROS 2 image"]
    S --> D["docker compose up -d --build"]
    D --> T["Port 6080 stays private<br/>on the EC2 computer"]
    T -->|"through the SSH tunnel"| B["Laptop browser:<br/>http://localhost:6080/vnc.html"]
```

*Figure 9 — From the laptop to the cloud browser view (steps E4 and E5)*

1. In the Ubuntu terminal on the laptop:
   ```bash
   mkdir -p ~/.ssh && cp /mnt/c/Users/<you>/Downloads/robotics-key.pem ~/.ssh/ && chmod 400 ~/.ssh/robotics-key.pem
   ssh -i ~/.ssh/robotics-key.pem ubuntu@<PUBLIC-IP>
   ```
2. On the cloud computer:
   ```bash
   git clone https://github.com/<owner>/robotics-ai-sim.git && cd robotics-ai-sim
   bash scripts/setup_robotics_stack.sh --skip-terraform
   exit
   ```
   The script installs Docker and downloads the ROS 2 image. `exit` logs you out, so that the `docker` group starts to work.
3. Connect again and test: `ssh -i ~/.ssh/robotics-key.pem ubuntu@<PUBLIC-IP>`, then `docker run --rm hello-world` and `df -h /` (at least 15 GB must be free).
- **Done when:** `hello-world` shows "Hello from Docker!". Stop the instance until E5.

**E5 — Deploy the full system on the cloud** 🔴 · P5 with P4 (P1 joins if one is absent) · after M2
1. Start the instance. Connect **with the tunnel** (the browser view is then at `localhost:6080` on the laptop):
   ```bash
   ssh -i ~/.ssh/robotics-key.pem -L 6080:localhost:6080 ubuntu@<PUBLIC-IP>
   ```
2. On the cloud computer:
   ```bash
   cd ~/robotics-ai-sim && git pull
   cp .env.example .env && nano .env      # set VNC_PASSWORD; SCREEN_SIZE=1280x720; WORLD=diff_drive
   docker compose up -d --build
   docker compose ps
   ```
3. On the laptop browser: `http://localhost:6080/vnc.html`. Type the password.
4. When `diff_drive` works, change `.env` to `WORLD=sandbox`, `AGENT1=simple_agent`, then `docker compose up -d`.
5. **To show the view on a second device** (phone or the lecturer's laptop): either the person uses the same SSH tunnel, or, for the demo only, add a security-group rule for port 6080 with the source **set to that device's public IP address only** (`x.x.x.x/32`; the device can find it at a "what is my IP" web page). **Never use Anywhere (0.0.0.0/0).** Delete the rule after the demo.
- **Done when:** 2 robots move in the cloud browser view; screenshot `docs/evidence/cloud_view.png`.

**E6 — Cloud guide; stop the computer** 🟢 · P5 (substitute P4)
1. Write `cloud/AWS_DEPLOY.md` with the steps of E3, E4 and E5 (with what you changed).
2. After each session: `docker compose down`, then **Instance state → Stop instance**. The public IP address changes after each stop and start.
- **Done when:** the guide is in GitHub, and the instance is "Stopped" at the end of each day.

**E7 — Plan B: GitHub Codespaces** 🟠 · P4 (substitute P5) · only if E5 is blocked at M3
1. On GitHub: **Code → Codespaces → Create codespace on main** (2-core machine).
2. In the codespace terminal, check the free disk first: `df -h /`. At least 15 GB must be free (the base image needs about 6.5 GB, plus space to build). If less, use the 4-core machine (it uses the free hours twice as fast).
3. `cp .env.example .env && docker compose up -d --build` (set `SCREEN_SIZE=1280x720`).
4. **PORTS** tab → port **6080** → **Open in Browser** → add `/vnc.html` to the address.
5. After use: https://github.com/codespaces → **…** → **Stop codespace**.
- **Done when:** the codespace browser view shows the moving robots.

**E8 ⭐ — Terraform file for the EC2 computer** 🔴 · P5 (substitute P4) · only after M3
Write `cloud/terraform/main.tf` that makes the same computer and security group as E3. Do not put AWS access keys in any file. Do not commit `.tfstate` files.
- **Done when:** `terraform plan` shows the computer, and the group agrees to keep the file.

### Part F — Documents and delivery (owner: Person 1)

| ID | Step | Owner | Pair | Substitute | Needs | Diff. | When |
| --- | --- | --- | --- | --- | --- | --- | --- |
| F1 | README with quick start | P1 | — | P5 | A3 | 🟢 | Day 1, Block 1; update after M3 |
| F2 | Guide 3: add new simulations and AI | P2 | P3 | P1 | B2, C4 | 🟠 | Day 2, Block 4 |
| F3 | Guide 4: integrate physical robots | P3 | P5 | P1 | C6, E5 | 🟠 | Day 2, Block 4 |
| F4 | Delivery checklist with evidence | P1 | — | P5 | F1, M4 | 🟢 | Day 2, Block 4 and M4 |
| F5 | Demo video and handover | P1 | P4 | P5 | M4 | 🟠 | Day 2, M4 |

**F1 — README** 🟢 · P1 (substitute P5). Complete the starter `README.md`: (1) what the project is; (2) what you need (setup kit); (3) quick start; (4) how to change the world and the agents (`.env`); (5) cloud: link to `cloud/AWS_DEPLOY.md`; (6) the Git routine (A5); (7) links to the guides. **Done when:** a member who did not write it starts the system with the README only (M4).

**F2 — Guide 3: `docs/ADD_SIMULATION_AND_AI.md`** 🟠 · P2 writes "Add a simulation", P3 writes "Add an AI agent" (substitute P1):
- *Add a simulation:* copy a launch file to `sim/launch/<name>.launch.py`; use the contract topic names; start with `WORLD=<name>`; check with `scripts/ros.sh sim ros2 topic list`.
- *Add an AI agent:* copy `agents/circle_agent.py` to `agents/<name>.py`; keep `CommandSender` from `robot_interface.py`; read `/<robot>/scan`, send with `self.sender.send(speed, turn)`; start with `AGENT1=<name> docker compose up -d` (no rebuild).
- *Add a robot:* add a line in `ROBOTS` in `sandbox.launch.py` (and in `scripts/reset_world.sh`), and a new agent service in `docker-compose.yml`.
- *Training and testing:* reset (`scripts/reset_world.sh`), record (`scripts/record_test.sh`), export (D4), and `HEADLESS=1` for long runs without the browser view.
**Done when:** at M4, a non-author adds a new agent with the guide only.

**F3 — Guide 4: `docs/PHYSICAL_ROBOT_INTEGRATION.md`** 🟠 · P3 writes "Robot interface", P5 writes "Network" (substitute P1):
- *What the real robot must supply:* ROS 2 Jazzy drivers that receive `/<robot>/cmd_vel` and send `/<robot>/scan` and `/<robot>/odom` (or a remap to these names); a watchdog that stops the robot without commands (like the stand-in robot).
- *Proof without hardware:* the stand-in robot test (C6) and, if done, the two-computer test (C7), with their logs.
- *Network:* the robot and the computer that runs the agent must find each other. Same `ROS_DOMAIN_ID` (30). On Linux: host networking (`docker-compose.robot-host.yml`), and `ROS_STATIC_PEERS` if multicast does not pass (for example on AWS). **Windows + Docker Desktop:** the containers are behind an internal network (WSL2 NAT), so a robot on the Wi-Fi cannot find them; run the agent on a Linux computer, or use a discovery server or a bridge such as Zenoh (future work). The firewall must allow the ROS 2 (DDS) UDP traffic.
- *Safety for the first real test:* low speed limits, the wheels off the floor first, a person at the emergency stop.
**Done when:** the guide is in GitHub and P1 has read it.

**F4 — Delivery checklist: `docs/DELIVERY_CHECKLIST.md`** 🟢 · P1 (substitute P5). Copy the table of section 3. Add a link to the evidence for each line (screenshots, logs, CSV, video). Mark clearly what is **not** done (for example C7 or E8). **Done when:** each line has evidence or a clear note.

**F5 — Demo video and handover** 🟠 · P1 with P4 (substitute P5). Record 3–5 minutes (Windows key + Alt + R, or OBS Studio):
1. The repository and README (30 s).
2. Local run, world `diff_drive` in the browser (45 s).
3. World `sandbox`: 2 different agents, `rqt_graph` (60 s).
4. Stand-in robot: agent3 drives robot3 (and the two-computer log, if C7 is done) (30 s).
5. Cloud: the same system in the browser from the AWS computer (45 s).
6. The guides and a test recording (30 s).
Then send the repository link, the video link and the checklist to the lecturer. **Done when:** the lecturer has the message.

## 9. Person view

Each person has two lists. **List 1: my steps** (do these). **List 2: my substitute steps** (do these only when the substitute rule in section 5 applies).

### Person 1 — Coordinator, GitHub, documents, test tools

**List 1: my steps (in order)**

| Order | When | Part | Step | Diff. | With |
| --- | --- | --- | --- | --- | --- |
| 1 | Day 1, 09:00 | — | Lead meeting M1 | — | All |
| 2 | Day 1, Block 1 | A | A1 Create the repository | 🟢 | — |
| 3 | Day 1, Block 1 | A | A2 Invite the members | 🟢 | — |
| 4 | Day 1, Block 1 | A | A3 Unzip the starter files, push, post "A3 done" | 🟢 | — |
| 5 | Day 1, Block 1 | A | Help P2–P5 with A4; A5 Git routine | 🟢 | All |
| 6 | Day 1, Block 1 | F | F1 README (first version) | 🟢 | — |
| 7 | Day 1, Block 2 | D | D1 Pair on the browser image and the laser check; help D2 | 🔴 | P4 |
| 8 | Day 1, 19:00 | — | Lead meeting M2; merge the branches | — | All |
| 9 | Day 2, Block 3 | B | B4 Reset script | 🟢 | — |
| 10 | Day 2, Block 3 | D | D3 Monitoring windows | 🟢 | — |
| 11 | Day 2, Block 3 | D | D4 Test recording and CSV export | 🟠 | — |
| 12 | Day 2, 12:30 | — | Lead meeting M3; merge; feature freeze | — | All |
| 13 | Day 2, Block 4 | F | F4 Delivery checklist; F1 update; plan F5 | 🟢 | — |
| 14 | Day 2, 18:00 | F | Lead meeting M4; F5 demo video and handover | 🟠 | P4 |

**List 2: my substitute steps (only if necessary)**

| For | Steps |
| --- | --- |
| Person 4 | D1 🔴 (lead), D2 🟠 |
| Any pair | Join B3, C5b or E5 if one person of the pair is absent |
| Persons 2, 3, 5 | Write F2 or F3 if the authors are absent |

### Person 2 — Simulation worlds

**List 1: my steps (in order)**

| Order | When | Part | Step | Diff. | With |
| --- | --- | --- | --- | --- | --- |
| 1 | Day 1, Block 1 | B | B1 Test Gazebo (no repository needed) | 🟢 | — |
| 2 | Day 1, Block 1 | A | A4 Clone the repository (after "A3 done") | 🟢 | — |
| 3 | Day 1, Block 1 | B | B2 World `diff_drive` | 🟠 | — |
| 4 | Day 1, Block 2 | B | B3 World `sandbox` (study; test when the D1 laser check passes) | 🔴 | P3 |
| 5 | Day 1, 19:00 | — | M2: show B2; report B3 | — | All |
| 6 | Day 2, Block 3 | B | B3 (finish) | 🔴 | P3 |
| 7 | Day 2, Block 3 | C | C5b Agents in `sandbox` | 🔴 | P3 |
| 8 | Day 2, Block 4 | F | F2 Guide 3, section "Add a simulation" | 🟠 | P3 |
| 9 | Day 2, Block 4 | B | B5 ⭐ Third world (only if time permits) | 🟠 | — |

**List 2: my substitute steps (only if necessary)**

| For | Steps |
| --- | --- |
| Person 3 | C1 🟢, C2 🟠, C3 🟠, C4 🟢, C5a 🟠, C6 🟠; lead C5b 🔴; F2 AI section; F3 robot section |
| Person 1 | B4 🟢 |

### Person 3 — AI agents and the stand-in robot

**List 1: my steps (in order)**

| Order | When | Part | Step | Diff. | With |
| --- | --- | --- | --- | --- | --- |
| 1 | Day 1, Block 1 | A | A4 Clone the repository (after "A3 done") | 🟢 | — |
| 2 | Day 1, Block 1 | C | C1 Agent image | 🟢 | — |
| 3 | Day 1, Block 1 | C | C2 Stand-in robot | 🟠 | — |
| 4 | Day 1, Block 2 | C | C3 `simple_agent` | 🟠 | — |
| 5 | Day 1, Block 2 | C | C4 `circle_agent` | 🟢 | — |
| 6 | Day 1, Block 2 | C | C5a Agents in `diff_drive` | 🟠 | P4 |
| 7 | Day 1, Block 2 | B | Join B3 (if time permits) | 🔴 | P2 |
| 8 | Day 1, 19:00 | — | M2: show C5a and C3 | — | All |
| 9 | Day 2, Block 3 | C | C5b Agents in `sandbox` | 🔴 | P2 |
| 10 | Day 2, Block 4 | C | C6 Real-robot path (same computer) | 🟠 | — |
| 11 | Day 2, Block 4 | F | F2 Guide 3, section "Add an AI agent" | 🟠 | P2 |
| 12 | Day 2, Block 4 | F | F3 Guide 4, section "Robot interface" | 🟠 | P5 |
| 13 | Day 2, Block 4 | C | C7 ⭐ Two-computer test (help P5) | 🔴 | P5 |

**List 2: my substitute steps (only if necessary)**

| For | Steps |
| --- | --- |
| Person 2 | B1 🟢, B2 🟠, B5 ⭐; lead B3 🔴; F2 simulation section |

### Person 4 — Simulation container and browser view

**List 1: my steps (in order)**

| Order | When | Part | Step | Diff. | With |
| --- | --- | --- | --- | --- | --- |
| 1 | Day 1, Block 1 | A | A4 Clone the repository (after "A3 done") | 🟢 | — |
| 2 | Day 1, Blocks 1–2 | D | D1 Browser desktop image and laser check | 🔴 | P1 (Block 2) |
| 3 | Day 1, Block 2 | D | D2 Worlds in the browser view | 🟠 | — |
| 4 | Day 1, Block 2 | C | C5a Agents in `diff_drive` | 🟠 | P3 |
| 5 | Day 1, 19:00 | — | M2: run the full system on my laptop | — | All |
| 6 | Day 2, Block 3 | E | E5 Deploy on the cloud | 🔴 | P5 |
| 7 | Day 2, Block 4 | E | E7 Codespaces (only if decided at M3); else help C7 | 🟠 | — |
| 8 | Day 2, 18:00 | F | F5 Record the demo video | 🟠 | P1 |

**List 2: my substitute steps (only if necessary)**

| For | Steps |
| --- | --- |
| Person 5 | E1 🟢, E2 🟢, E3 🟠, E4 🟠, E6 🟢, E8 ⭐; lead E5 🔴; C7 ⭐; F3 network section |
| Person 1 | D3 🟢, D4 🟠 |

### Person 5 — Cloud

**List 1: my steps (in order)**

| Order | When | Part | Step | Diff. | With |
| --- | --- | --- | --- | --- | --- |
| 1 | Day 1, Block 1 | E | E1 AWS account and free tier (no repository needed) | 🟢 | — |
| 2 | Day 1, Block 1 | E | E2 Budget alert | 🟢 | — |
| 3 | Day 1, Block 1 | E | E3 Launch the EC2 computer | 🟠 | — |
| 4 | Day 1, Block 1 | A | A4 Clone the repository (after "A3 done") | 🟢 | — |
| 5 | Day 1, Block 2 | E | E4 SSH and Docker on EC2; then stop the instance | 🟠 | — |
| 6 | Day 1, 19:00 | — | M2: show the cloud computer is ready | — | All |
| 7 | Day 2, Block 3 | E | E5 Deploy on the cloud | 🔴 | P4 |
| 8 | Day 2, Block 4 | E | E6 Cloud guide; stop rule | 🟢 | — |
| 9 | Day 2, Block 4 | F | F3 Guide 4, section "Network" | 🟠 | P3 |
| 10 | Day 2, Block 4 | C | C7 ⭐ Two-computer test | 🔴 | P3 |
| 11 | Day 2, Block 4 | E | E8 ⭐ Terraform (only if time permits) | 🔴 | — |
| 12 | Day 2, 18:00 | — | M4: do the clean-clone test with the README only | — | All |

**List 2: my substitute steps (only if necessary)**

| For | Steps |
| --- | --- |
| Person 1 | A1 🟢, A2 🟢, A3 🟢, A5 🟢; F1 🟢; F4 🟢; F5 🟠; lead meetings M2–M4 |
| Person 4 | E7 🟠; join D1 🔴 if P4 or P1 is absent |

## 10. Group meetings: what we do together

The group meets 4 times. Person 1 leads and shares the screen. Each meeting ends with an updated status table in the group chat:

```text
STATUS <time>   Step | Owner | Done / In progress / Blocked | Note
```

**Between meetings:** each person posts a one-line status at 11:00, 15:00 and 16:30. A blocked person writes "BLOCKED: <step> — <problem>" at once (section 5).

### M1 — Kickoff (Day 1, 09:00–09:45)

1. Write a name next to Person 1 to Person 5 (section 5). (5 min)
2. Each person shows the setup-kit report with "ALL ITEMS READY". If a laptop is not ready, one member helps after the meeting. (10 min)
3. Read section 4 together. Agree on the decisions and the interface contract. (10 min)
4. Each person reads their person view (section 9), List 1 and List 2, and says "agreed". (10 min)
5. Collect the GitHub user names (A2). Agree on the chat group. Person 5 says which AWS account to use (E1). (5 min)
6. After the meeting: Person 1 sends the assumptions message to the lecturer (FAQ 11).

### M2 — Integration 1 (Day 1, 19:00–20:00)

1. Each person pushes their branch. Person 1 merges all branches into `main`. (15 min)
2. Person 4 shows **C5a** from `main` on their laptop: `git pull`, then `WORLD=diff_drive AGENT1=circle_agent AGENT2=circle_agent docker compose up -d --build`. (15 min)
3. Check together: the browser view opens; both vehicles drive in circles; `scripts/ros.sh sim ros2 node list` shows both agents. (10 min)
4. Person 3 shows C3 (agent3 with the stand-in robot). Person 5 shows the cloud computer is ready (E4). (10 min)
5. Person 4 reports the D1 laser check. Person 2 reports B3. **Decision points 1 and 2** (section 11). (5 min)
6. Update the status table. **M2 passed** = C5a works from `main`. Then E5 can start on Day 2 morning. (5 min)

### M3 — Check and feature freeze (Day 2, 12:30–13:00)

1. Merge all branches into `main`. (10 min)
2. Show C5b in the `sandbox` world (or report decision point 1). (5 min)
3. Report E5. **Decision point 3** (section 11): AWS or Codespaces. (5 min)
4. Check the draft guides F2 and F3: are the headings and the first steps there? (5 min)
5. **Feature freeze:** after M3, only fixes, guides and stretch steps (B5, C7, E8). No new features in the main system. (5 min)

### M4 — Final test, demo video and handover (Day 2, 18:00–19:30)

1. **Clean-clone test** (20 min): Person 5 (did not write the simulation code) deletes the local clone, clones `main` again, and starts the system with the README only. All others note each unclear README line. Person 1 fixes the README.
2. **Cloud test** (10 min): open the cloud browser view through the SSH tunnel.
3. **Stand-in robot test** (5 min): `docker compose --profile robot up -d`; show the agent3 log (and the C7 log, if done).
4. **Guide test** (15 min): Person 4 follows Guide 3 and adds a copy of `circle_agent` with a different speed, then starts it with `AGENT2=<new name> docker compose up -d` (no rebuild).
5. **Demo video** (15 min): record F5.
6. **Delivery checklist** (10 min): fill in the last evidence links (F4).
7. **Handover** (5 min): Person 1 sends the message to the lecturer.
8. **Stop the cloud** (2 min): Person 5 stops the EC2 computer (and checks that computer B of C7 is terminated) and shows "Stopped" on the screen.

## 11. If a step fails: decision points

| No. | When | Problem | Decision |
| --- | --- | --- | --- |
| 1 | M2, then M3 | B3 (`sandbox` world) does not work. | P2 and P3 continue B3 until M3. If it still fails at M3: `diff_drive` is the main world (open-loop `circle_agent` only), and the **sensor-driven agent is shown with the stand-in robot** (C3, C6). Write "laser agent in Gazebo" as **not done** in the checklist and in Guide 3 (future work). **Option to try first:** the ready-made Nav2 multi-robot launch: `ros2 launch nav2_bringup cloned_multi_tb3_simulation_launch.py robots:="robot1={x: -2.0, y: -0.5, yaw: 0.0}; robot2={x: -2.0, y: 0.5, yaw: 0.0}" use_rviz:=False` (needs `ros-jazzy-nav2-bringup`; it also starts Nav2, so it is heavier). |
| 2 | Day 1, Block 2 | D1: no picture after 1 hour, **or the laser check fails**. | (a) `docker compose exec sim cat /tmp/xvfb.log /tmp/x11vnc.log /tmp/novnc.log`. (b) Make sure the address ends with `/vnc.html`. (c) Try the laser check on the EC2 computer (a different CPU and Linux without WSL2). (d) Last fallback: change the first line of `docker/sim/Dockerfile` to `FROM tiryoh/ros2-desktop-vnc:jazzy` (a ready-made ROS 2 browser desktop; about 1–2 GB more download) and follow its README. Do **not** remove `osrf/ros:jazzy-desktop-full`: the agent image uses it. Check `df -h /` first (15 GB free). |
| 3 | M3 | E5 (AWS) does not work, or the account is blocked. | Person 4 does E7 (Codespaces) in Block 4. The cloud demo uses Codespaces. |
| 4 | Any time | A laptop is too slow for Gazebo. | `WORLD=diff_drive`, `SCREEN_SIZE=1280x720`. More memory for WSL (FAQ 4). Or use the cloud computer for that person's tests. |
| 5 | Any time | A person is absent. | Apply the substitute rule (section 5). |

## 12. FAQ

**1. Do we need a GitHub repository?**
Yes. Deliverable 1 is scripts and configuration files. The repository delivers them, lets 5 people share work, and lets the cloud computer get the same files with one command.

**2. Do we need a real robot?**
No. The brief asks for a connection to real robots through ROS 2. We show it with the stand-in robot (robot3): first on one computer (C6), and optionally between two computers (C7). Guide 4 tells OneModel how to connect a real robot later.

**3. Will this cost money?**
It must not. All software is free. On AWS, accounts made on or after 15 July 2025 can use `m7i-flex.large` on the free tier; older accounts use credits. The zero-spend budget alert (E2) sends an email if a cost starts. Stop the EC2 computer after each session. The optional second computer in C7 costs a few US cents of credits for its disk; terminate it after the test. Plan B (Codespaces) is free for 60 hours each month on a 2-core machine, with no payment card.

**4. Gazebo is very slow, or my laptop stops.**
The CPU draws the 3D picture (there is no graphics card in the container), so it is slow. (a) Close other programs. (b) Use `WORLD=diff_drive` and `SCREEN_SIZE=1280x720`. (c) Give WSL more memory: make the file `C:\Users\<you>\.wslconfig` with the two lines `[wsl2]` and `memory=6GB`, then run `wsl --shutdown` in PowerShell and start Docker Desktop again. (d) For long training runs, use `HEADLESS=1`.

**5. The containers do not see each other's messages.**
All containers must have `ROS_DOMAIN_ID=30` and `FASTDDS_BUILTIN_TRANSPORTS=UDPv4` (they come from `docker-compose.yml`). Test: `scripts/ros.sh agent1 ros2 topic list` must show the `/robot1/...` topics of the `sim` container. If not: `docker compose down`, then `docker compose up -d`.

**6. A robot does not move, but the agent runs.**
Read the agent log: `docker compose logs agent1`. It shows which message type it uses ("Sending Twist" or "Sending TwistStamped"). If it shows "not found after 90 s", the world started after the agent: `docker compose restart agent1 agent2`. The `simple_agent` also stops on purpose if no laser data arrives ("No fresh laser data"): in world `diff_drive` there is no laser, so use `circle_agent`.

**7. The browser view does not open.**
(a) `docker compose ps` — `sim` must be "running". (b) Use the full address `http://localhost:6080/vnc.html`. (c) Type the `VNC_PASSWORD` from `.env` (only the first 8 characters count). (d) On the cloud, connect with the SSH tunnel (`ssh -L 6080:localhost:6080 ...`, step E5).

**8. Our repository is private. How does the cloud computer clone it?**
Make a GitHub personal access token: **GitHub → Settings → Developer settings → Personal access tokens → Fine-grained tokens**, with read access to the repository. Use it as the password when `git clone` asks. Do not save it in any file.

**9. I see "bad interpreter" or `$'\r': command not found`.**
The file has Windows line endings. Run `sed -i 's/\r$//' <file>`. The `.gitattributes` file prevents this for new files. Edit the files in VS Code connected to WSL.

**10. Why do we keep the repository in WSL and not in the OneDrive folder?**
Docker is much faster with files in WSL, and Linux line endings stay correct. The OneDrive folder keeps only the delivered copies of the documents and the zip.

**11. What do we tell the lecturer about our assumptions?**
Send a short message at M1: "We have no robot hardware, so we prove the robot connection with a stand-in robot program (and, if time permits, between two cloud computers) and a guide. We use AWS free tier/credits for the cloud, with GitHub Codespaces as a backup. We use ROS 2 Jazzy and Gazebo Harmonic. We have 2 days. Please tell us if you or the client want something different."

**12. How do we show "multiple AI agents"?**
Two different programs (`simple_agent`, `circle_agent`) drive two robots in one world at the same time. The `rqt_graph` picture (D3) shows the two agents and their own topics.

**13. Is the browser view "video streamed from the cloud"?**
Yes. noVNC sends a live picture of the simulation screen from the cloud computer to the web browser. You can also turn and zoom the 3D view, so the interface is interactive.

**14. Can a team member's laptop act as the robot over Wi-Fi?**
Not reliably. Docker Desktop on Windows puts the containers behind an internal network (WSL2 NAT), so ROS 2 on another laptop cannot find them. Use C7 (two Linux cloud computers) for the proof, and Guide 4 for real robots.

**15. How much disk space do we need?**
The base image is about 2 GB to download and about 6.5 GB on disk. Keep at least 15 GB free on the laptop, on the EC2 computer and in a codespace.

**16. The diagrams in this file do not show.**
GitHub shows them. In VS Code, install the extension "Markdown Preview Mermaid Support", then open the preview (Ctrl+Shift+V).

**17. Who decides if we change the plan?**
The group, at a meeting. Person 1 writes the change in `docs/WORKPLAN.md` and tells the group.

---

## Appendix A: the starter files

All starter files are in **`robotics-ai-sim-starter.zip`** (step A3). This plan does not repeat the code. After A3, the repository is the only place to change the files.

**What was tested before delivery:** the compose files pass `docker compose config`; the shell scripts pass ShellCheck; the agents, the shared command helper and the stand-in robot were tested together with a model of ROS 2 (automatic `Twist` / `TwistStamped` detection, the stop rules, and the room walls). An independent review also ran `diff_drive.launch.py`, the reset of `diff_drive`, the agent with the stand-in robot, the test recording and the compose file on a real ROS 2 Jazzy image. **Not run before delivery:** the `sim` image build with the browser view, and the `sandbox` world. Steps D1 and B3 test them.

```text
robotics-ai-sim/
├── README.md                       F1 (first version included)
├── .gitignore  .gitattributes      line endings and files that never go into Git
├── .env.example                    copy to .env (never commit .env)
├── docker-compose.yml              all services (each owner edits only their block)
├── docker-compose.robot-host.yml   C7: host network for the two-computer test (Linux only)
├── .devcontainer/devcontainer.json E7: plan B cloud (Codespaces)
├── docker/
│   ├── sim/Dockerfile              D1
│   ├── sim/start_sim.sh            D1: virtual screen, browser view, world
│   └── agent/Dockerfile            C1
├── sim/launch/
│   ├── shapes.launch.py            D1 test world
│   ├── diff_drive.launch.py        B2 (world 1)
│   └── sandbox.launch.py           B3 (world 2)
├── agents/
│   ├── robot_interface.py          shared: finds the command type, sends commands
│   ├── simple_agent.py             C3 (AI agent 1, uses the laser)
│   └── circle_agent.py             C4 (AI agent 2, no sensors)
├── stand_in_robot/
│   └── fake_robot.py               C2
├── scripts/
│   ├── ros.sh                      run a ROS 2 command in a container
│   ├── reset_world.sh              B4
│   ├── monitor.sh                  D3
│   ├── record_test.sh              D4
│   ├── setup_robotics_stack.sh     setup kit for Ubuntu/WSL2 (E4)
│   ├── setup_robotics_stack.ps1    setup kit for Windows
│   └── run_windows_setup.bat       starts the Windows setup
├── cloud/                          E6: AWS_DEPLOY.md (E8: terraform/)
├── tests/                          D4 recordings (not in Git)
└── docs/
    ├── PROJECT_OVERVIEW.md  WORKPLAN.md
    ├── ADD_SIMULATION_AND_AI.md            F2
    ├── PHYSICAL_ROBOT_INTEGRATION.md       F3
    ├── DELIVERY_CHECKLIST.md               F4
    └── evidence/                           screenshots, logs, plots
```

---

**Sources:** [AWS EC2 Free Tier (instance types by account date)](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-free-tier-usage.html) · [AWS M7i-flex (40% baseline, full CPU 95% of the time)](https://aws.amazon.com/blogs/aws/new-seventh-generation-general-purpose-amazon-ec2-instances-m7i-flex-and-m7i) · [GitHub Codespaces billing and free quota](https://docs.github.com/en/billing/concepts/product-billing/github-codespaces) · [ROS 2 Jazzy: ROS_STATIC_PEERS and discovery range](https://docs.ros.org/en/jazzy/Tutorials/Advanced/Improved-Dynamic-Discovery.html) · [Nav2 bringup for Jazzy (multi-robot launch)](https://docs.ros.org/en/jazzy/p/nav2_bringup/) · [Nav2 Jazzy TurtleBot3 simulation launch source](https://api.nav2.org/nav2-jazzy/html/tb3__simulation__launch_8py_source.html) · [Gazebo reset simulation service](https://gazebosim.org/api/sim/8/reset_simulation.html) · [Gazebo UserCommands set_pose service](https://gazebosim.org/api/sim/9/classgz_1_1sim_1_1systems_1_1UserCommands.html) · [Tiryoh docker-ros2-desktop-vnc (fallback)](https://github.com/Tiryoh/docker-ros2-desktop-vnc) · Lecturer brief (OneModel project scope).
