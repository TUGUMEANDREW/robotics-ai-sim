ROBOTICS AI SIMULATION - SETUP README
OneModel project, AI & Robotics Group 4
=====================================================================
This file tells you how to install the tools and start the project.
Language: Simplified Technical English (ASD-STE100) where possible.


1. WHAT YOU NEED
---------------------------------------------------------------------
  Computer     Windows 10 or 11 (64-bit), or Ubuntu 24.04
  Memory       8 GB or more (16 GB is better)
  Free disk    15 GB or more (the ROS 2 image uses about 6.5 GB)
  Internet     About 3 GB of data for the first setup
  Rights       An account with administrator rights

  You do NOT install ROS 2 or Gazebo on the laptop.
  They are inside one Docker image. Thus all members use the same versions.


2. INSTALL THE TOOLS (ONE TIME)
---------------------------------------------------------------------
  Windows:
    1. Open the folder "scripts".
    2. Double-click run_windows_setup.bat.
    3. Read the REPORT at the end. Do the actions that it shows
       (usually: restart Windows, open Ubuntu one time, start Docker Desktop).
    4. Do step 2 again until the RESULT line shows "ALL ITEMS READY".
    5. In Docker Desktop: Settings > Resources > WSL integration >
       turn on "Ubuntu-24.04" > Apply & restart.

  Ubuntu 24.04 (also the cloud computer):
    1. Open a terminal in the project folder.
    2. Type:  bash scripts/setup_robotics_stack.sh
    3. Do step 2 again until the RESULT line shows "ALL ITEMS READY".

  What the setup installs:
    Git, Python 3, WSL2 + Ubuntu 24.04 (Windows only), Docker,
    and the image osrf/ros:jazzy-desktop-full (ROS 2 Jazzy + Gazebo Harmonic).


3. START THE PROJECT
---------------------------------------------------------------------
  Use the Ubuntu (WSL2) terminal. Docker Desktop must show "Engine running".

    cd <the project folder>
    cp .env.example .env
    docker compose up -d --build

  The first build takes 5 to 15 minutes. Later starts take about 1 minute.

  Open this address in a web browser:   http://localhost:6080
  Password:  the value of VNC_PASSWORD in the file .env  (default: change-me)

  Correct result: you see a room with two orange robots.
  One robot goes forward and turns away from walls (simple_agent).
  The other robot drives in a circle (circle_agent).


4. STOP THE PROJECT
---------------------------------------------------------------------
    docker compose down


5. CHANGE THE WORLD OR THE AI AGENTS
---------------------------------------------------------------------
  Open the file .env in a text editor. Change these lines:

    WORLD=arena          arena | diff_drive | sandbox | shapes
    AGENT1=simple_agent  simple_agent | circle_agent | square_agent
    AGENT2=circle_agent

  Then type:  docker compose up -d

  Note: the world diff_drive has no laser. Use circle_agent or square_agent there.


6. CHECK THAT EVERYTHING IS CORRECT
---------------------------------------------------------------------
    docker compose ps                       3 services must show "Up"
    docker compose logs --tail 5 agent1     must show "scans received: ..."
    scripts/check_all.sh                    last line: ALL CHECKS PASSED


7. COMMON PROBLEMS
---------------------------------------------------------------------
  Problem:  "Cannot connect to the Docker daemon"
  Fix:      Start Docker Desktop. Wait for "Engine running".

  Problem:  The browser shows nothing at localhost:6080
  Fix:      Type "docker compose ps". The service "sim" must show "Up".
            Wait 1 minute after the start. Use http, not https.

  Problem:  "bad interpreter" or "$'\r': command not found"
  Fix:      The file has Windows line endings. Type:
            sed -i 's/\r$//' scripts/*.sh docker/sim/start_sim.sh

  Problem:  "permission denied" when you start a script
  Fix:      Type:  chmod +x scripts/*.sh

  Problem:  The robot with simple_agent stops and starts again and again
  Fix:      The computer is slow. In .env, set SCAN_TIMEOUT=3.0
            Then type:  docker compose up -d

  Problem:  The laptop is very slow
  Fix:      In .env, set WORLD=diff_drive or HEADLESS=1.
            Give WSL more memory: make the file C:\Users\<you>\.wslconfig
            with the two lines  [wsl2]  and  memory=6GB
            Then type "wsl --shutdown" in PowerShell. Start Docker Desktop again.

  Problem:  A robot does not move
  Fix:      Type "docker compose logs agent1". Read the last lines.
            Then type "docker compose restart agent1 agent2".


8. WHERE TO READ MORE
---------------------------------------------------------------------
  README.md                            short overview and daily commands
  docs/PROJECT_EXPLAINER.md            the full project, with diagrams
  docs/ADD_SIMULATION_AND_AI.md        add a world or an AI agent
  docs/PHYSICAL_ROBOT_INTEGRATION.md   connect a real robot
  cloud/AWS_DEPLOY.md                  run on the cloud
  requirements.txt                     tools and versions
