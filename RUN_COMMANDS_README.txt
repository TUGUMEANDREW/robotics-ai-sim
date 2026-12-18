ROBOTICS AI SIMULATION - MAIN COMMANDS (RUN README)
OneModel project, AI & Robotics Group 4
=====================================================================
This file gives the main commands to get the robots moving, and to
close at the end. Use it AFTER the setup is done.
For the setup (one time), read SETUP_README.txt first.
Language: Simplified Technical English (ASD-STE100) where possible.
Date: 18 Dec 2026.

  Part A   Run on your PC                        (each group member)
  Part B   Run on the cloud, Amazon EC2          (the team lead)
  Part C   See the cloud run from your PC        (a group mate)
  Part D   Checks
  Part E   Common problems
  Part F   What you must never share

Words in <...> are values that you replace. Do not type the < and >.


A. RUN ON YOUR PC
---------------------------------------------------------------------
  Before, one time: do SETUP_README.txt, sections 2 and 3.
  (Section 3 makes the file .env and builds the two images.)

  START
    1. Windows:  open the Start menu, type "Docker Desktop", press Enter.
                 Wait until the window shows "Engine running".
    2. Windows:  open the Start menu, type "Ubuntu", press Enter.
    3. Ubuntu terminal, type these 2 commands:

         cd <the project folder>
         docker compose up -d

       Example of the project folder:
         /mnt/c/Users/<your Windows user name>/Projects/robotics-ai-sim

    4. Check:

         docker compose ps

       Correct result: 3 rows (sim, agent1, agent2). Each shows "Up".

    5. Web browser:  http://localhost:6080      (http, not https)
       Password: the value of VNC_PASSWORD in the file .env.
       To see it, type:  grep VNC_PASSWORD .env

       Correct result: a room with 2 orange robots that move.

  CLOSE
    6. Ubuntu terminal:

         docker compose down

    7. Optional: right-click the Docker icon near the clock,
       then click "Quit Docker Desktop".


B. RUN ON THE CLOUD, AMAZON EC2 (THE TEAM LEAD)
---------------------------------------------------------------------
  Before, one time: the cloud setup (guide cloud/AWS_DEPLOY.md).
  The cloud computer has the name robotics-sim.
  You need the key file ~/.ssh/robotics-key.pem on your PC.
  The system must not run on your PC at the same time (port 6080).

  START
    1. Web browser:  https://settings.aws.com   and sign in.
       Choose the project RoboticsSim, then
       "Create and manage cloud infrastructure".
    2. AWS console:  EC2 > Instances > select robotics-sim >
                     Instance state > Start instance.
       Wait 1 to 2 minutes until "Instance state" shows "Running".
    3. AWS console:  copy the "Public IPv4 address" of robotics-sim.
       This address is NEW after each start.
    4. Ubuntu terminal on your PC (one line). Keep this window open:

         ssh -i ~/.ssh/robotics-key.pem -L 6080:localhost:6080 ubuntu@<PUBLIC_IP>

       If it asks "Are you sure you want to continue connecting",
       type yes and press Enter.
       Correct result: a prompt that starts with  ubuntu@ip-
       You are now on the cloud computer.
    5. On the cloud computer:

         cd ~/robotics-ai-sim && docker compose up -d
         docker compose ps

       Correct result: 3 rows (sim, agent1, agent2). Each shows "Up".
    6. Web browser on your PC:  http://localhost:6080
       Password: the value of VNC_PASSWORD in .env on the cloud computer.

       Correct result: a room with 2 orange robots that move.
       The world can take up to 2 minutes to show.

  CLOSE (do this after EACH session; a running computer uses credit)
    7. On the cloud computer:

         cd ~/robotics-ai-sim && docker compose down
         sudo shutdown -h now

       The second command stops the cloud computer.
       The connection closes.
    8. AWS console:  EC2 > Instances. Click the refresh button.
       "Instance state" of robotics-sim must show "Stopped".
       If it shows "Running" after 2 minutes:
         Instance state > Stop instance > Stop.
       Do NOT choose "Terminate". That deletes the computer.

  Cost: about USD 0.10 for each hour that the computer runs,
  from the AWS Free plan credit. The disk uses about USD 2.40
  each month, also when the computer is stopped.


C. SEE THE CLOUD RUN FROM YOUR PC (A GROUP MATE)
---------------------------------------------------------------------
  You do not need your own cloud computer or an AWS account.
  You connect to the cloud computer of the team lead with your OWN key.
  Status: these steps are not tested.

  ONE TIME
    1. Ubuntu terminal on your PC (one line):

         mkdir -p ~/.ssh && ssh-keygen -t ed25519 -f ~/.ssh/robotics-mate -N ""

    2. Show your public key and your public IP address:

         cat ~/.ssh/robotics-mate.pub
         curl -s https://checkip.amazonaws.com

    3. Send the 2 results to the team lead:
         - the line that starts with  ssh-ed25519
         - the IP address (4 numbers with dots)
       NEVER send the file ~/.ssh/robotics-mate (no ".pub" at the end).
       That file is your private key.
    4. The team lead adds your key and your IP address
       (the pack, tab "Run", procedure "Share the setup").

  EACH SESSION
    5. Get from the team lead, in a private message:
         - the public IP address of the day
         - the password of the browser view
    6. Ubuntu terminal on your PC (one line). Keep this window open:

         ssh -i ~/.ssh/robotics-mate -L 6080:localhost:6080 ubuntu@<PUBLIC_IP>

    7. Web browser on your PC:  http://localhost:6080
       Correct result: the same room and robots that the team lead sees.
    8. To close: type  exit  in the terminal.
       Do NOT type "docker compose down" or "sudo shutdown".
       Only the team lead starts and stops the system.

  If your network changes (other Wi-Fi, mobile data), your IP address
  changes. Do step 2 again and send the new address to the team lead.


D. CHECKS
---------------------------------------------------------------------
  Type these commands in the project folder (PC or cloud computer).

    docker compose ps                      3 rows must show "Up"
    docker compose logs --tail 5 agent1    must show "scans received: ..."
    grep SCAN_TIMEOUT .env                 cloud computer: must show 3.0


E. COMMON PROBLEMS
---------------------------------------------------------------------
  Problem:  "Cannot connect to the Docker daemon"  (PC)
  Fix:      Start Docker Desktop. Wait for "Engine running".

  Problem:  The browser shows nothing at localhost:6080
  Fix:      PC: type "docker compose ps". The row "sim" must show "Up".
            Cloud: the tunnel is closed. Do the ssh command again.
            Use http, not https. Wait up to 2 minutes after the start.

  Problem:  "ssh: connect to host ... port 22: Connection timed out"
  Fix:      1. The cloud computer is stopped: the team lead starts it
               and gives the new public IP address.
            2. Your IP address changed: tell the team lead the new one
               (Part C, step 2). The team lead changes the SSH rule.

  Problem:  "Permission denied (publickey)"
  Fix:      Use the user name ubuntu and the correct key file after -i.
            A group mate: the team lead did not add your key yet.

  Problem:  "WARNING: UNPROTECTED PRIVATE KEY FILE!"
  Fix:      The key file is in a Windows folder. Copy it to ~/.ssh
            in Ubuntu, then type:  chmod 400 ~/.ssh/<the key file>

  Problem:  "bind [127.0.0.1]:6080: Address already in use"
  Fix:      The system also runs on your PC. On your PC, type
            "docker compose down" in the project folder.
            Then do the ssh command again.

  Problem:  The robot with simple_agent stops and starts again and again
  Fix:      The computer is slow. In .env, set SCAN_TIMEOUT=3.0
            Then type:  docker compose up -d

  More problems and fixes: SETUP_README.txt, section 7.


F. WHAT YOU MUST NEVER SHARE
---------------------------------------------------------------------
  Do not put these items in GitHub, in a chat group, in an email
  or in the report:

    robotics-key.pem          the key of the team lead for the cloud
    ~/.ssh/robotics-mate      your private key (the .pub file is OK)
    .env                      it holds the password of the browser view
    The AWS sign-in           email, password and sign-in codes

  The firewall of the cloud computer opens port 22 only for the IP
  addresses that the team lead adds. Port 6080 is never open to the
  internet. The view goes through the ssh connection (the tunnel).


WHERE TO READ MORE
---------------------------------------------------------------------
  SETUP_README.txt                     install the tools, first start
  README.md                            short overview and daily commands
  docs/PROJECT_EXPLAINER.md            the full project, with diagrams
  The study pack, tabs "Run" and "Cloud"   each step, result and fix
