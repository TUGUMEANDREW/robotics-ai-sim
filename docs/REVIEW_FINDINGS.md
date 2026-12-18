# Review findings: gaps, redundancies, bugs and inefficiencies

**Date:** 11 Dec 2026 · **Language check and second review:** 15 Dec 2026 (section 8) · **Scope:** the full handoff package (brief, technical review, plan documents v2.0, starter code, setup kit, tests, group chat export) · **Method:** read all files, then build and run the starter code with no changes, then fix and run again.

> The text uses ASD-STE100 (Simplified Technical English) where possible.
> "Measured" means: measured on Andrew's laptop (16 CPU threads, 8 GB for Docker, no graphics card in Docker) on 11 Dec 2026.

## Contents

1. [Summary](#1-summary)
2. [Gaps against the brief and the project status](#2-gaps-against-the-brief-and-the-project-status)
3. [Bugs found when we ran the starter code](#3-bugs-found-when-we-ran-the-starter-code)
4. [Redundancies](#4-redundancies)
5. [Inefficiencies](#5-inefficiencies)
6. [The earlier technical review: second look](#6-the-earlier-technical-review-second-look)
7. [What is still open](#7-what-is-still-open)
8. [Second review and re-test of 15 Dec 2026](#8-second-review-and-re-test-of-15-dec-2026)

## 1. Summary

| Type | Found | Fixed | Documented, not fixed | Open (needs the group) |
| --- | --- | --- | --- | --- |
| Gaps | 11 | 5 | 2 | 4 |
| Bugs | 12 | 10 | 2 | 0 |
| Redundancies | 8 | 5 | 3 | 0 |
| Inefficiencies | 7 | 7 | 0 | 0 |

**The three most important results:**

1. **The starter code worked, but it had 12 bugs, and 8 of them show only when you run it.** The worst bug: after `docker compose restart sim`, the simulation did not start again, and the container still showed "Up" (bug B1).
2. **The two guides that the brief asks for (deliverables 3 and 4) did not exist.** We wrote them, and we tested the main procedures.
3. **The cloud run is done, but its evidence is not saved.** On 18 Dec 2026 the team lead ran the system on an AWS EC2 computer, and the 2 robots moved in the browser view. The evidence picture is not saved yet. (Status of 18 Dec 2026.)

## 2. Gaps against the brief and the project status

| ID | Gap | Source | Status | What we did / what to do |
| --- | --- | --- | --- | --- |
| G1 | The handoff said "nothing is known after 2 Dec". The group chat shows more: the deadline moved to 7 Dec; two members showed worlds `diff_drive` and `sandbox` in the browser on 5 Dec; an oral exam on the project comes next. | Chat export | Fixed | This review used the chat as the status. |
| G2 | The plan has 5 persons. The chat group has 6 members. Nobody wrote names next to the roles. | WORKPLAN §5, chat | Fixed (18 Dec) | The group has 5 members. Each member presents one of the 5 parts (explainer, section 15). |
| G3 | Deliverable 3 (guide: add simulations and AI) did not exist. | HANDOFF §9 | Fixed | `docs/ADD_SIMULATION_AND_AI.md` |
| G4 | Deliverable 4 (guide: physical robots) did not exist. | HANDOFF §9 | Fixed | `docs/PHYSICAL_ROBOT_INTEGRATION.md` |
| G5 | Deliverable 2 asks for a run "locally **and on the cloud**". The group did no cloud run. No cloud guide existed. | Brief, HANDOFF §8 | **Open** | `cloud/AWS_DEPLOY.md` and a Terraform file are ready. A member with an AWS account must do the run (about 1 hour). |
| G6 | "A handful of simulations": 2 worlds, and the two came from other projects. No example showed how to make a world. | Brief | Fixed | New world `arena` (our own files). Now 3 robot worlds + 1 view-test world. |
| G7 | Core task 3 (connect to real robots): proof on one computer only. No proof between two computers. | Technical review 2.1 | Open (stretch) | Procedure in Guide 4, section 5. Needs two Linux computers. |
| G8 | The project had no saved evidence (`docs/evidence/` was empty). No delivery checklist. | WORKPLAN F4 | Fixed | 7 screenshots, 1 path plot, 2 logs, 6 test recordings, `docs/DELIVERY_CHECKLIST.md` |
| G9 | Members asked why the robots "look like toys". The documents did not explain it. | Chat, 5 Dec | Documented | The `diff_drive` vehicles are simple example shapes. The `sandbox` robots are models of a real robot (TurtleBot3). The brief asks for a test area, not for realistic pictures. See the FAQ. |
| G10 | One member has a laptop with 4 GB of memory. The system needs about 8 GB. | Chat, 2 Dec | Open | That member uses GitHub Codespaces (cloud guide, part 7). Not tested. |
| G11 | The client did not answer the questions. The lecturer said that the exam will use "the project description and expected deliverables". | Chat, 11 Dec | Documented | We keep all work inside the brief. The checklist maps each line of the brief to evidence. |

## 3. Bugs found when we ran the starter code

| ID | Bug | How we found it | Effect | Fix | Status |
| --- | --- | --- | --- | --- | --- |
| B1 | After `docker compose restart sim`, the virtual screen did not start: an old lock file (`/tmp/.X1-lock`) stayed in the container. Gazebo stopped with an error. The container still showed "Up". | Restart during the tests | No simulation and no browser view, with no clear error. The plan gives this restart as a fallback. | `start_sim.sh` removes the old lock files first | Fixed, tested |
| B2 | The setting `SPAWN_DELAY` in `.env` had no effect. The compose file did not pass it to the container. | Read the compose file | The plan says "set `SPAWN_DELAY=20` if the robots are missing". It did nothing. | Compose passes `SPAWN_DELAY` | Fixed |
| B3 | A simulated robot continued to move after its agent stopped. Gazebo keeps the last command. | We stopped the agents, then read the position | A robot drives into a wall after `docker compose stop agent1`. Test runs are not clean. | New `run_agent()`: an agent sends a stop command before it ends | Fixed, tested (speed 0.3 → 0.0) |
| B4 | The Gazebo window was larger than the screen (1000×845 on a 1280×720 screen). Its top was not visible. A part of the screen was black. | Screenshot | Poor view in a demo | A window rule makes Gazebo fill the screen | Fixed, tested |
| B5 | The safety rule "stop if the laser data is older than 1 s" uses real time. The simulation runs slower than real time. On 2 CPUs, laser data arrives only 1 to 2 times each second. | Test with 2 CPUs | On the cloud, the robot stops and starts again and again | New setting `SCAN_TIMEOUT` (default 1.0; use 3.0 on a slow computer) | Fixed, tested |
| B6 | Port 6080 was open on all network interfaces of the computer (`6080:6080`). The project rule says: never open 6080 to all. | Read the compose file | On a shared network, other people can reach the view | Default is now `127.0.0.1:6080`. New setting `VIEW_BIND`. | Fixed |
| B7 | `http://localhost:6080` showed a list of files. The user had to add `/vnc.html` and click Connect. | Opened the address | Members lost time (FAQ 7 of the plan) | A start page opens the view at once and fits it to the window | Fixed |
| B8 | If `WORLD` had a wrong name, the container waited forever and showed "Up". | Read `start_sim.sh` | A wrong name looks like a slow start | The container now stops with an error message | Fixed |
| B9 | In world `diff_drive`, the blue vehicle sends its position 1 time each second; the green one about 50 times. | Test recording (17 and 832 positions) | The path of robot 1 looks rough in this world | It is in the Gazebo example file. We did not change it. | Documented |
| B10 | In world `sandbox`, a reset moves the robots, but their odometry does not go back to zero. | Compared odometry and world position | The positions of two runs do not start at the same value | Note in Guide 3. Use the world `arena` for clean runs (full reset). | Documented |
| B11 | The `sim` container wrote a Python cache folder (`sim/launch/__pycache__`, owner `root`) into the project folder. | The code check after a run | `python3 -m py_compile` stopped with "Permission denied"; the check script failed | The containers do not write cache files (`PYTHONDONTWRITEBYTECODE=1`). The check script writes its compiled files to a temporary folder. | Fixed, tested |
| B12 | `scripts/setup_robotics_stack.sh` used `command \| grep -q` in 5 places with the option `pipefail`. A new version of ShellCheck (0.12) gives a warning: the result can be wrong if `grep` stops before the first command ends. | `shellcheck -S warning` (version 0.12) | A check of the setup script can give a wrong result in rare cases | The 5 lines now give the text to `grep` directly (`<<<` or `< <(...)`) | Fixed; ShellCheck is clean. We did not run the full setup script again. |

## 4. Redundancies

| ID | Redundancy | Risk | What we did |
| --- | --- | --- | --- |
| R1 | `PROJECT_OVERVIEW.md` and `WORKPLAN.md` existed in 3 identical copies (plus one in the zip). | The copies become different | One copy, in `docs/` of the project |
| R2 | The setup scripts existed in 2 identical copies (setup kit, repository). | Same | The project folder `scripts/` is the source |
| R3 | The starter code existed as a zip and as an unzipped folder. | Same | The project folder replaces the two |
| R4 | Each agent had the same 12 lines to start and stop ROS 2. | You must make the same fix in each file | One shared function `run_agent()` |
| R5 | The logic tests were outside the repository, in compact code that is hard to read. | The client does not get the tests | We rewrote them with names and comments: `tests/offline/` (6 tests) |
| R6 | The robot start positions of `sandbox` are in 2 files (`sandbox.launch.py`, `reset_world.sh`). | One file changes, the other does not | Kept (simple). A comment in each file points to the other. |
| R7 | `CMD_TYPE` setting and automatic detection: all our worlds use `Twist` (measured). | An unused option | Kept as a safety option for other robots. Moved to "change only if there is a problem" in `.env.example`. |
| R8 | The agents use the full desktop image (6.35 GB), but need only a small part of it. | None on one computer: the two images share the same base, so there is no second download | Kept. On a computer that runs only an agent, a smaller base (`ros:jazzy-ros-base`) is possible later. |

## 5. Inefficiencies

| ID | Inefficiency | Measured | Fix | Result |
| --- | --- | --- | --- | --- |
| I1 | CPU drawing used all CPU threads. The threads competed with the physics. | `sandbox`: speed 0.31 of real time at 685% CPU | `LP_NUM_THREADS=1` in the `sim` image | 0.67 of real time at 443% CPU (about 2× faster) |
| I2 | The default screen (1600×900) was larger than necessary. | — | Default `SCREEN_SIZE=1280x720`; the browser scales it | Less drawing work |
| I3 | CSV export was a separate, manual step that listened to live data for 20 s. It did not use the recording. | — | `record_test.sh` now exports the recording itself: 3 CSV files, a path plot, a summary | One command |
| I4 | We made the evidence pictures by hand. | — | `scripts/screenshot.sh <name>` | One command |
| I5 | The camera started far from the robots. | — | `scripts/look_at.sh robot1` | One command |
| I6 | Five different check commands after each code change. | — | `scripts/check_all.sh` | One command |
| I7 | The agent waited 90 s for the robot, then used a default. On a slow computer, `sandbox` can need more time. | Start time 20 s (laptop) | Default wait is now 180 s | Fewer false starts |

## 6. The earlier technical review: second look

The group's rule is: accept valid feedback, reject invalid feedback, and say which and why. Our tests give new facts on two items that the group rejected on 2 Dec.

| Review item | Verdict on 2 Dec | New fact | Verdict now |
| --- | --- | --- | --- |
| 1.1.2 "The cloud computer (2 CPUs) is too weak for `sandbox`" | Rejected, "partly valid" | With 2 CPUs the laser worlds run, but slowly (laser data 1 to 2 times each second; measured 1.3 in `arena` and 2.1 in `sandbox`). The default safety time of 1 s then stops the robot. | **Partly accepted.** It works with `SCAN_TIMEOUT=3.0`. The lighter world `arena` is the default. Not "too weak", but not smooth. |
| 2.2 "Add a small custom world as a fallback" | Rejected: "it does not reduce the laser risk" | The laser risk did not occur (lasers work with CPU drawing). But a world of our own has a different value: it is the worked example for Guide 3, and a third simulation. | **Accepted, for a different reason.** World `arena`. |
| 1.1.2 "Remove the unused depth camera of the TurtleBot3" | Rejected | We did not measure the camera alone. `sandbox` runs at 0.5 to 0.7 of real time with it. | No change. Not proved in one or the other direction. |
| 1.5.4 "The stand-in robot needs a watchdog" | Accepted | The same problem existed for the **simulated** robots (bug B3). The review did not see it. | Extended: agents now stop their robot. |

## 7. What is still open

| No. | Item | Who | Effort | Priority |
| --- | --- | --- | --- | --- |
| 1 | Save the evidence of the AWS run of 18 Dec 2026: `docs/evidence/cloud_view.png` and 2 logs (`cloud/AWS_DEPLOY.md`) | Andrew | 30 minutes | **High** (deliverable 2) |
| 2 | Put this project folder in the group's GitHub repository | Andrew | Done 18 Dec 2026 | Done |
| 3 | Write the names of the 5 members next to the presentation parts | The group | Done 18 Dec 2026 | Done |
| 4 | Each member starts the system one time on their own laptop (or in Codespaces) | All | 30 minutes each | High (oral exam) |
| 5 | Record a demo video of 3 to 5 minutes | Two members | 30 minutes | Medium |
| 6 | Two-computer test of the stand-in robot | A member with AWS credits | About 1 hour | Low (stretch) |
| 7 | `terraform apply` with the Terraform file | A member with AWS credits | 1 hour | Low (stretch) |

## 8. Second review and re-test of 15 Dec 2026

On 15 Dec 2026 we read all the code and all the setup files again. We built the two images with no cache, and we ran the full system on the laptop. **31 of 31 checks passed** (record: [`retest_2026-12-15_log.txt`](evidence/retest_2026-12-15_log.txt); table: [DELIVERY_CHECKLIST.md](DELIVERY_CHECKLIST.md), section 7).

The second review found no new bug that changes how the system operates. It found 8 small items (S1 to S8). They are **not** in the count of 38 findings of 11 Dec (sections 1 to 5). We keep them in a different list, so that the two counts stay clear.

| ID | Type | Item | Effect | What we did | Status |
| --- | --- | --- | --- | --- | --- |
| S1 | Wrong comment | `sim/models/simple_robot/model.sdf`: the comment said "360 rays, 10 scans each second". The values are 180 rays and 5 scans each second. | A reader gets wrong numbers | Corrected the comment | Fixed |
| S2 | Default not the same | `docker/sim/start_sim.sh` had the default screen size 1600x900. `docker-compose.yml` and `.env.example` use 1280x720. | None with Docker Compose (it always sets the value). Larger screen only if a person starts the image by hand. | Default is now 1280x720 | Fixed; the image built and `arena` started |
| S3 | Check skipped | `scripts/check_all.sh` skipped ShellCheck if it was not installed. Guide 3 said that the script runs ShellCheck. | On a laptop with no ShellCheck, a script error can pass | The script now runs ShellCheck from its container | Fixed; `ALL CHECKS PASSED` |
| S4 | Document | The explainer called `arena` "the default". This is true only with the file `.env` (a copy of `.env.example`). With no `.env`, Docker Compose uses `diff_drive` and `circle_agent`. | A member with no `.env` sees a different world | Explainer section 10.2 now says "default in `.env.example`" | Fixed |
| S5 | Document | Guide 4, section 6: the commands used the container `agent1` to look for a real robot. `agent1` is on the internal Docker network and cannot see a different computer. A new `agent4` also needs a block in `docker-compose.robot-host.yml`. `scripts/record_test.sh` records only robot 1 and robot 2. | The procedure for a real robot had steps that cannot work | Corrected the 4 steps. They are still **not tested** (no real robot). | Fixed in the text |
| S6 | Document | Finding B10 said "Note in Guide 3", but Guide 3 had no such note. | The reader did not find the note | Added the note to Guide 3, section 5 | Fixed |
| S7 | Document | The explainer said that the full loop runs 10 times each second. The agent decides 10 times each second, but in `arena` a new laser scan arrives approximately 3 times each second. | A wrong answer in the oral exam | Explainer section 6 now gives the two rates | Fixed |
| S8 | Old notes | Some file headers still say "(owner: Person N)" from the first plan. | None | No change. The names of the owners are in the work plan. | Accepted as it is |

**A result that closes an open point of 11 Dec:** the file `docker-compose.robot-host.yml` had only a configuration check. On 15 Dec it started the stand-in robot and `agent3` on the host network of one computer, and the agent drove the robot (273 commands). The test with **two** computers is still open (section 7, item 6).

**No change to section 7:** the 7 open items are the same.
