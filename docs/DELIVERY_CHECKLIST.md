# Delivery checklist

**Date:** 11 Dec 2026 · **Language check and re-test:** 15 Dec 2026 · **Status update:** 18 Dec 2026 · **Step:** F4 of the [work plan](WORKPLAN.md) · **Where tested:** Andrew's laptop (Windows 11, WSL 2, Docker Desktop; 16 CPU threads, 8 GB for Docker, no graphics card in Docker)

> The text uses ASD-STE100 (Simplified Technical English) where possible.
> Each line of the lecturer brief has a status, the evidence, and a command to do the check again.
> **Status words:** ✅ Done = tested, with evidence. 🟡 In part = one part is tested, one part is open. ⬜ Open = not done.

## Contents

1. [Summary](#1-summary)
2. [Requirements of the brief](#2-requirements-of-the-brief)
3. [Steps of the work plan](#3-steps-of-the-work-plan)
4. [What is not done](#4-what-is-not-done)
5. [The evidence files](#5-the-evidence-files)
6. [Do the checks again](#6-do-the-checks-again)
7. [Re-test of 15 Dec 2026](#7-re-test-of-15-dec-2026)
8. [Ready for submission? (18 Dec 2026)](#8-ready-for-submission-18-dec-2026)

## 1. Summary

```mermaid
pie showData title Requirements of the brief (11 lines)
    "Done" : 8
    "In part" : 3
    "Open" : 0
```

| Question | Answer |
| --- | --- |
| Does the system do all five core tasks on a laptop? | Yes, with evidence for each task. |
| What is the largest open item? | The evidence of the cloud run (step E5). On 18 Dec 2026 the team lead ran the system on an AWS EC2 computer, and the 2 robots moved in the browser view. The evidence picture is not saved yet. |
| Did we use a real robot? | No. The brief permits simulation. A stand-in robot shows the real-robot path. |
| Did the project cost money? | No. |

## 2. Requirements of the brief

| No. | Requirement (lecturer brief) | Status | Evidence | Note |
| --- | --- | --- | --- | --- |
| 1 | Core task 1: Docker-based infrastructure for AI simulations | ✅ Done | `docker-compose.yml`, `docker/sim/Dockerfile`, `docker/agent/Dockerfile`; build and start passed | One command starts the system: `docker compose up -d --build` |
| 2 | Core task 2: multiple AI agents in a shared simulation | ✅ Done | [`rqt_graph_arena.png`](evidence/rqt_graph_arena.png), [`arena_two_agents.png`](evidence/arena_two_agents.png) | 2 different agents drive 2 robots in 1 world. Tested in 3 worlds. |
| 3 | Core task 3: connect simulations to real robots with ROS 2 | 🟡 In part | [`stand_in_robot_log.txt`](evidence/stand_in_robot_log.txt) | Tested: the same agent drives a stand-in robot on one computer; the watchdog stops the robot. **Not tested:** two computers (C7 ⭐) and real hardware. On 15 Dec, the host-network file `docker-compose.robot-host.yml` started correctly on one computer. |
| 4 | Core task 4: select and implement suitable simulations | ✅ Done | [`arena`](evidence/arena_two_agents.png), [`diff_drive`](evidence/diff_drive_two_agents.png), [`sandbox`](evidence/sandbox_two_agents.png), [`shapes`](evidence/shapes_view_test.png) | 4 worlds. `arena` is our own world and our own robot model. |
| 5 | Core task 5: interactive UI, video streamed from the cloud or locally | 🟡 In part | All screenshots are from the browser view | Tested locally (the brief says "regardless of streaming from cloud or locally"). Cloud: the team lead saw the view from the AWS computer on 18 Dec 2026. **Not saved:** a picture of the cloud view. |
| 6 | "A means of training and testing" an AI | ✅ Done | 6 test runs in `tests/run_*/`; [`path_plot_arena.png`](evidence/path_plot_arena.png) | Reset, record, export to CSV, path plot, summary table |
| 7 | Deliverable 1: Docker deployment scripts and configuration files | ✅ Done | This folder | All files are ready and tested. On GitHub (private repository) since 18 Dec 2026. |
| 8 | Deliverable 2: sample simulation and AI, locally and on the cloud | 🟡 In part | Local: all evidence. Cloud: [`cloud_rehearsal_2cpu_log.txt`](evidence/cloud_rehearsal_2cpu_log.txt) | Local: done. **Cloud:** run on AWS EC2 on 18 Dec 2026; the 2 robots moved. **The evidence is not saved yet.** |
| 9 | Deliverable 3: documentation, add new simulations and AI | ✅ Done | [ADD_SIMULATION_AND_AI.md](ADD_SIMULATION_AND_AI.md) | We tested the main procedures: we made world `arena` and agent `square_agent` with them. Its section 4 (add a third robot) is not tested. |
| 10 | Deliverable 4: documentation, integrate physical robots | ✅ Done | [PHYSICAL_ROBOT_INTEGRATION.md](PHYSICAL_ROBOT_INTEGRATION.md) | The guide says clearly which parts are tested and which are not. |
| 11 | Preferred skill: Terraform (optional) | ✅ Done as a file | [`cloud/terraform/main.tf`](../cloud/terraform/main.tf) | We wrote the file and checked its format. **We did not run `terraform apply`.** |

## 3. Steps of the work plan

The step IDs are the IDs of the [work plan](WORKPLAN.md), section 8.

| Part | Steps | Status | Note |
| --- | --- | --- | --- |
| A — GitHub repository | A1, A2, A3, A4, A5 | ✅ Done | The group did these steps (chat, 2 to 5 Dec). The push of all files was on 18 Dec 2026. |
| B — Simulation worlds | B1, B2, B3, B4 | ✅ Done | `diff_drive` and `sandbox` run. The reset script works in all worlds. |
| B — stretch | B5 ⭐ | ✅ Done | World `arena` and model `simple_robot` |
| C — Agents and stand-in robot | C1, C2, C3, C4, C5a, C5b, C6 | ✅ Done | We tested all these steps again on 11 Dec with the final code |
| C — stretch | C7 ⭐ | ⬜ Open | Needs two computers on one network |
| D — Browser view and test tools | D1, D2, D3, D4 | ✅ Done | View, monitoring windows, recording and export |
| E — Cloud | E1, E2, E3, E4, E5 | 🟡 In part | The team lead did the run on 18 Dec 2026. The evidence (E5 "done when": the screenshot) is not saved. |
| E — Cloud | E6 | 🟡 In part | We wrote the guide. Stop the computer after each session; delete it after the exam. |
| E — Cloud | E7 | 🟡 In part | The Codespaces file is ready. Not tested on GitHub. |
| E — stretch | E8 ⭐ | 🟡 In part | We wrote the Terraform file. We did not apply it. |
| F — Documents | F1, F2, F3, F4 | ✅ Done | README, Guide 3, Guide 4, this checklist |
| F — Documents | F5 | ⬜ Open | The demo video. The demo script is in the [explainer](PROJECT_EXPLAINER.md), section 11. |

## 4. What is not done

| Item | Why | What the group must do | Time |
| --- | --- | --- | --- |
| Evidence of the AWS run (E5) | The run of 18 Dec 2026 saved no picture | Start the cloud computer again. Follow [AWS_DEPLOY.md](../cloud/AWS_DEPLOY.md), part 4, step 4. Save `docs/evidence/cloud_view.png`. | About 30 minutes |
| Plan B on Codespaces (E7) | It needs the GitHub repository | Open the repository in Codespaces. Follow AWS_DEPLOY.md, part 7. | About 30 minutes |
| Two-computer test (C7 ⭐) | It needs two computers on one network | Follow Guide 4, part 5 | About 1 hour |
| Real robot hardware | Out of scope: the brief permits simulation only | No action | — |
| `terraform apply` (E8 ⭐) | It makes a cloud computer | Optional. Follow AWS_DEPLOY.md, part 8. | 20 minutes |
| Demo video (F5) | It needs the voices of the group | Follow the 10-minute demo script | 30 minutes |

## 5. The evidence files

All files are in `docs/evidence/`.

| File | What it shows |
| --- | --- |
| `arena_two_agents.png` | World `arena` in the browser view: 2 robots, 2 agents |
| `arena_close_view.png` | Our robot model and its laser, near view |
| `rqt_graph_arena.png` | The graph of nodes and topics: 2 agents ↔ bridge |
| `diff_drive_two_agents.png` | World `diff_drive` with 2 vehicles |
| `sandbox_two_agents.png` | World `sandbox` with 2 TurtleBot3 robots |
| `sandbox_turtlebot3_close.png` | A TurtleBot3 robot, near view |
| `shapes_view_test.png` | World `shapes`: the view test with no robots |
| `path_plot_arena.png` | The paths of the two robots in one test run |
| `stand_in_robot_log.txt` | `agent3` drives the stand-in robot; the watchdog stops it |
| `cloud_rehearsal_2cpu_log.txt` | The system with the `sim` container limited to 2 CPUs |
| `retest_2026-12-15_log.txt` | The re-test of 15 Dec 2026: 31 checks, all passed (see section 7) |

The test runs are in `tests/run_<date>_<time>/`. Each run has `odom.csv`, `cmd_vel.csv`, `scan.csv`, `path.png` and `summary.txt`.

| Run | World | Condition |
| --- | --- | --- |
| `run_20261211_231851` | `arena` | Default |
| `run_20261211_232422` | `diff_drive` | Default |
| `run_20261211_232805` | `sandbox` | Default |
| `run_20261211_232950` | `arena` | No window (`HEADLESS=1`) |
| `run_20261211_233714` | `arena` | `sim` limited to 2 CPUs |
| `run_20261211_234050` | `sandbox` | `sim` limited to 2 CPUs |

## 6. Do the checks again

Run these commands in the project folder, in the WSL terminal.

| Check | Command | Good result |
| --- | --- | --- |
| Code checks (no Docker necessary for the logic tests) | `scripts/check_all.sh` | `ALL CHECKS PASSED` |
| Start the system | `docker compose up -d --build` | 3 containers have the status "Up" |
| Open the view | Browser: `http://localhost:6080` | The Gazebo window with 2 robots |
| Read an agent log | `docker compose logs --tail 5 agent1` | The count of scans increases |
| Record a test run | `scripts/reset_world.sh && scripts/record_test.sh 30` | A new folder in `tests/` with a table of results |
| Real-robot path | `docker compose --profile robot up -d` then `docker compose logs --tail 5 stand_in_robot` | The position changes and stays in the room |
| Stop the system | `docker compose --profile robot down` | No containers |

## 7. Re-test of 15 Dec 2026

We built the two images again with no cache. Then we ran the full system again on the laptop. **Result: 31 of 31 checks passed.** The full record is [`retest_2026-12-15_log.txt`](evidence/retest_2026-12-15_log.txt).

| Area | Checks | Result | Measured |
| --- | --- | --- | --- |
| Build | The 2 images, with no cache | ✅ Pass | 103 s |
| World `arena` | Start, browser view, reset, 2 agents drive 2 robots, laser data, export | ✅ Pass | Robot 1: 2.95 m and robot 2: 5.04 m in 30 s; 84 scans each |
| Safety | An agent stops, then its robot stops | ✅ Pass | Speed 0.30 m/s → 0.0 m/s |
| Agent change | `AGENT2=square_agent`, with no image build | ✅ Pass | Log line `Square agent ready` |
| Tools | `monitor.sh` (rqt_graph in the view), `look_at.sh robot1` | ✅ Pass | `scripts/screenshot.sh` was not in the re-test |
| Stand-in robot | `agent3` drives `robot3`; the watchdog holds the robot | ✅ Pass | 255 commands received |
| Host-network file | `docker-compose.robot-host.yml` starts on **one** computer | ✅ Pass | 273 commands received |
| Restart | `docker compose restart sim`: the world and the view come back | ✅ Pass | HTTP 200 |
| Wrong setting | A wrong `WORLD` name: the container stops with a clear message | ✅ Pass | Exit code 1 |
| `HEADLESS=1` | No view; the recording works | ✅ Pass | Robot 1: 2.50 m in 20 s |
| World `diff_drive` | Start, view, reset, drive, export | ✅ Pass | 6.56 m and 6.89 m in 30 s |
| World `sandbox` | Start, view, reset, drive, laser data, export | ✅ Pass | 4.38 m and 7.24 m in 30 s; 121 scans each |
| World `shapes` | The world and the view | ✅ Pass | HTTP 200 |
| 2-CPU rehearsal | `arena` and `sandbox` with the `sim` container limited to 2 CPUs | ✅ Pass | `arena`: 3.86 m and 6.33 m in 60 s; `sandbox`: 3.02 m and 5.05 m |

**After the re-test** we made 3 small corrections to the code (see [REVIEW_FINDINGS.md](REVIEW_FINDINGS.md), section 8). Then `scripts/check_all.sh` passed, the `sim` image built, and world `arena` started correctly.

**Not in the re-test:** the run on AWS, a real robot, two computers, Codespaces, `terraform apply`, and the full setup script. The status of the brief (8 done, 3 in part) did not change.

**The test runs:** the re-test recorded 6 new runs. We did not add them to `tests/`. Thus the project still has the 6 saved runs of 11 Dec 2026. The tables of the new runs are in the record file.

## 8. Ready for submission? (18 Dec 2026)

The brief has 4 deliverables. The table says if each one is ready to hand in.

| Deliverable of the brief | Ready? | Where | What is open |
| --- | --- | --- | --- |
| 1. Docker deployment scripts and configuration files | ✅ Yes | GitHub repository: `docker-compose.yml`, `docker/`, `scripts/`, `.env.example`, `cloud/terraform/` | Nothing |
| 2. A sample simulation and AI, locally and on the cloud | 🟡 Local: yes. Cloud: run done, evidence open | Local: `docs/evidence/`, `tests/`. Cloud: run of 18 Dec 2026 | Save `docs/evidence/cloud_view.png` and the 2 cloud logs, then push them |
| 3. Documentation: add new simulations and AI | ✅ Yes | [ADD_SIMULATION_AND_AI.md](ADD_SIMULATION_AND_AI.md) | Its section 4 (a third robot) is not tested. The guide says so. |
| 4. Documentation: integrate physical robots | ✅ Yes | [PHYSICAL_ROBOT_INTEGRATION.md](PHYSICAL_ROBOT_INTEGRATION.md) | Hardware and two computers are not tested. The guide says so. |

**The count did not change:** 11 lines of the brief, 8 done, 3 in part. Line 5 and line 8 stay "in part" until the picture of the cloud view is saved. Line 3 stays "in part" because no hardware and no second computer was tested.

**The presentation:** the lecturer wants real output and code, not slides. The group has 5 members. The plan has 5 parts and takes about 25 minutes ([explainer](PROJECT_EXPLAINER.md), section 15).
