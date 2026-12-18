# Cloud guide: run the system on a Google Cloud computer

> The text uses ASD-STE100 (Simplified Technical English).
>
> **Status (16 Dec 2026): not run by the group.** The commands come from the Google Cloud documents of 10 to 16 Dec 2026. We checked the command options against the gcloud CLI version 570.0.0. We did not use a Google Cloud account. A test with 2 CPUs on the laptop passed on 11 Dec 2026 (`docs/evidence/cloud_rehearsal_2cpu_log.txt`).
>
> **Steps for the account owner only** have the label **Only the account owner**. Other members do not do these steps.

## Contents

1. [How it works](#1-how-it-works)
2. [Which Google offer fits, and why](#2-which-google-offer-fits-and-why)
3. [Region, zone, names and values](#3-region-zone-names-and-values)
4. [Part 1: account, Free Trial, project and budget alert](#part-1-account-free-trial-project-and-budget-alert)
5. [Part 2: make the cloud computer and the firewall rule](#part-2-make-the-cloud-computer-and-the-firewall-rule)
6. [Part 3: connect, get the project and install Docker](#part-3-connect-get-the-project-and-install-docker)
7. [Part 4: start the system and open the browser view](#part-4-start-the-system-and-open-the-browser-view)
8. [Part 5: save the evidence](#part-5-save-the-evidence)
9. [Part 6: stop after each session, and start again on a later day](#part-6-stop-after-each-session-and-start-again-on-a-later-day)
10. [Part 7: delete everything after the demo](#part-7-delete-everything-after-the-demo)
11. [Cost](#cost)
12. [Problems and fixes](#problems-and-fixes)
13. [AWS, Google Cloud or Codespaces](#aws-google-cloud-or-codespaces)

## 1. How it works

The cloud computer runs the same containers as the laptop. The browser view stays private on the cloud computer: port 6080 is closed to the internet. An **SSH tunnel** (an encrypted connection through port 22) brings the view to the web browser on your laptop.

```mermaid
flowchart LR
    subgraph LAP["Your laptop (Windows + Ubuntu terminal)"]
        B["Web browser<br/>http://localhost:6080"]
        T["Ubuntu terminal:<br/>gcloud compute ssh ... -L 6080:localhost:6080"]
    end
    subgraph GCP["Google Cloud computer robotics-sim<br/>(e2-standard-2, Ubuntu 24.04, africa-south1-a)"]
        S["sim container<br/>Gazebo + browser view<br/>port 6080, private"]
        A["agent1, agent2<br/>containers"]
    end
    CS["Cloud Shell<br/>(in the browser)<br/>setup commands only"]
    B --> T
    T ==>|"SSH tunnel (encrypted)<br/>only port 22 is open,<br/>only for your IP address"| S
    A <-->|"ROS 2 messages"| S
    CS -.->|"makes the computer<br/>and the firewall rule"| GCP
```

*Figure 1: you type the setup commands in Cloud Shell. Then the laptop connects through the SSH tunnel, and the video of the simulation goes through the tunnel to your browser.*

**Comparison from the data world:** the SSH tunnel is like a VPN connection to a private database. The database port is not open to the internet, but your laptop can use it.

| Window | What you type there |
| --- | --- |
| **Google Cloud console** (https://console.cloud.google.com in a web browser) | Account, Free Trial, project, budget, the check of the credit |
| **Cloud Shell** (a terminal in the console, `gcloud` is installed) | Parts 1 and 2: the project settings, the computer, the firewall rule |
| **Ubuntu terminal (WSL)** on the laptop | Parts 3 to 7: install `gcloud` one time, then the SSH tunnel and the file copies |
| **Cloud computer (SSH)** | The commands after you connect: install, start, stop the containers |

## 2. Which Google offer fits, and why

The system needs about 2 CPUs, 8 GB memory and 30 GB disk. The base image `osrf/ros:jazzy-desktop-full` uses about 6.5 GB of disk.

We read the two Google pages again on 16 Dec 2026:
[Free cloud features and trial offer](https://docs.cloud.google.com/free/docs/free-cloud-features) (last updated 15 Dec 2026) and
[Cloud Shell limitations](https://docs.cloud.google.com/shell/docs/limitations) (last updated 10 Dec 2026).

| Google offer | Limit (16 Dec 2026) | Fits the system? |
| --- | --- | --- |
| Always Free, Compute Engine | 1 `e2-micro` computer each month (2 shared CPUs, 1 GB memory), only in `us-west1`, `us-central1` or `us-east1`; 30 GB-months of standard disk; 1 GB of outbound data from North America each month | **No.** 1 GB memory is too small. The `sim` container used 774 MB to 868 MB alone in the 2-CPU test. |
| Cloud Shell | Free; 5 GB home disk; 50 hours each week; ends after 40 minutes with no activity; 12 hours maximum for one session; the home disk is deleted after 120 days with no use | **No** as the host: the base image is about 6.5 GB. **Yes** as the place to type the setup commands: `gcloud` is installed there. |
| Free Trial | USD 300 credit, valid 90 days. Only for a person who never paid for Google Cloud, Google Maps Platform or Firebase, and had no trial before. A payment card is necessary to prove identity. Google can put a temporary hold of USD 0 to USD 1 on the card; this is not a charge. No charge during the trial. No automatic change to a paid account. No GPU, no quota increase, no Windows Server. At the end, the resources stop; they are deleted 30 days later if there is no upgrade. | **Yes**, with a Compute Engine computer `e2-standard-2` (2 CPUs, 8 GB memory). |

**Our choice:** Compute Engine `e2-standard-2`, paid from the Free Trial credit. It has the same size as the AWS plan (`m7i-flex.large`) and as the 2-CPU test on the laptop.

**If the account had a Free Trial before**, this option is not free. Then use Plan B: GitHub Codespaces ([AWS_DEPLOY.md, part 7](AWS_DEPLOY.md#7-plan-b-github-codespaces)).

## 3. Region, zone, names and values

| Item | Value | Reason |
| --- | --- | --- |
| Region | `africa-south1` (Johannesburg) | It is the Google region nearest to Kampala. The other regions are in Europe and the Middle East. |
| Zone | `africa-south1-a` | The Google zone list shows the E2 machine series in this zone (read on 16 Dec 2026). Second choice: `africa-south1-b`. Third choice: `europe-west1-b` (Belgium). |
| Machine type | `e2-standard-2` | 2 CPUs, 8 GB memory |
| Image | Ubuntu 24.04 LTS, x86/64: image family `ubuntu-2404-lts-amd64`, image project `ubuntu-os-cloud` | Same system as the laptop (Ubuntu 24.04) |
| Disk | 30 GB, balanced persistent disk (`pd-balanced`) | The image, the 2 project images and the free space that `setup_robotics_stack.sh` needs |
| Computer name | `robotics-sim` | |
| Network tag | `robotics-sim` | The firewall rule applies only to computers with this tag |
| Firewall rule | `robotics-ssh-my-ip`: TCP port 22, from your public IP address only (`<MY_IP>/32`) | **Never open port 6080.** |

**How to measure the delay to a region (optional):** on the laptop, open https://gcping.com in a web browser. Wait 30 seconds. The page shows the delay (in ms) from your computer to each Google region. If `europe-west1` shows a much lower number than `africa-south1`, use zone `europe-west1-b`. We did not measure the delay from Kampala.

**Your values.** Write these values down. The commands use them. In the Cloud tab of the presentation pack, type them in "Your values" and the page puts them into the commands.

| Name in this guide | Example | Where you get it |
| --- | --- | --- |
| `<GCP_PROJECT>` | `robotics-sim-483920` | Part 1, step 6 |
| `<GCP_ZONE>` | `africa-south1-a` | Section 3 |
| `<VM_NAME>` | `robotics-sim` | Section 3 |
| `<MY_IP>` | `102.85.10.20` (an example only) | Part 2, step 1 |
| `<PROJECT_DIR>` | `/mnt/c/Users/<your Windows user name>/Projects/robotics-ai-sim` | The project folder in the Ubuntu terminal |
| `<REPO_URL>` | `https://github.com/<owner>/robotics-ai-sim.git` | Only if the project is on GitHub |

---

## Part 1: account, Free Trial, project and budget alert

Time: about 20 minutes. Do this part one time.

| Step | Where | What to do | You see |
| --- | --- | --- | --- |
| 1 | Web browser | **Only the account owner.** Open https://console.cloud.google.com. Sign in with the Google account that the group uses. | The Google Cloud console opens. |
| 2 | Google Cloud console | **Only the account owner.** Click the Free Trial button at the top of the console (today it shows **Start free** or **Activate**; the name can change). Select your country. Accept the terms. Type the payment card details. Click the button at the end of the form. | The text "Free Trial" and the credit (USD 300) show at the top of the console. A "Welcome" page can show. |
| 3 | Google Cloud console | **Only the account owner.** Open the navigation menu (three lines, top left) > **Billing** > **Overview**. | The page shows the Free Trial credit that remains and the days that remain. Write down the date of the end. |
| 4 | Google Cloud console | At the top, click the project selector (the name of the current project, next to "Google Cloud"). Click **New project**. | The page "New Project" opens. |
| 5 | Google Cloud console | In **Project name**, type `robotics-sim`. In **Billing account**, select the Free Trial billing account (normally "My Billing Account"). In **Location**, keep "No organization". | Under the name, the page shows the **Project ID**, for example `robotics-sim-483920`. |
| 6 | Google Cloud console | Write down the **Project ID**. This is `<GCP_PROJECT>`. Click **Create**. Wait about 30 seconds. | A notice "Create Project: robotics-sim" shows a green tick. |
| 7 | Google Cloud console | Navigation menu > **Billing** > **Budgets & alerts** > **Create budget**. | The page "Create budget" opens at the part **Define**. |
| 8 | Google Cloud console | **Define:** select **Alerts only**. Name: `robotics-alert`. Click **Next**. | The part **Scope** opens. |
| 9 | Google Cloud console | **Scope:** time range **Monthly**. In **Projects**, select `robotics-sim`. In **Savings**, clear all the check boxes. Click **Next**. | The cost that the page shows does not include the credit. |
| 10 | Google Cloud console | **Amount:** select **Specified amount**. Type `10`. Click **Next**. | The part **Actions** opens. |
| 11 | Google Cloud console | **Actions:** change the threshold rules to `10` % (USD 1), `50` % and `100` %, all **Actual**. Keep **Email alerts to billing admins and users** on. Click **Finish**. | The list of budgets shows `robotics-alert`, USD 10. |

**Why clear the Savings check boxes:** the Free Trial credit is a saving. If the budget includes it, the cost after the credit is always USD 0, and the alert never comes. With no savings, the first email comes when the computer used USD 1 of the credit.

**A budget does not stop the computer.** It only sends an email. You must stop the computer after each session (part 6).

## Part 2: make the cloud computer and the firewall rule

Time: about 10 minutes. Do this part one time.

1. **Ubuntu terminal (WSL), on the laptop.** Find the public IP address of the laptop:

   ```bash
   curl -4 -s https://ifconfig.me ; echo
   ```

   You see 4 numbers with dots, for example `102.85.10.20`. This is `<MY_IP>`. Do not use Cloud Shell for this step: Cloud Shell shows the address of a Google computer.

2. **Google Cloud console.** Click the Cloud Shell icon (`>_`, **Activate Cloud Shell**) at the top right. Wait about 30 seconds. A terminal opens at the bottom of the page.

3. **Cloud Shell.** Select the project. If a window "Authorize Cloud Shell" opens, click **Authorize**.

   ```bash
   gcloud config set project <GCP_PROJECT>
   ```

   You see `Updated property [core/project].`

4. **Cloud Shell.** Turn on the Compute Engine service. Wait 1 to 2 minutes.

   ```bash
   gcloud services enable compute.googleapis.com
   ```

   You see `Operation "operations/..." finished successfully.`

5. **Cloud Shell.** Make the firewall rule for port 22, only from your IP address:

   ```bash
   gcloud compute firewall-rules create robotics-ssh-my-ip --network=default --direction=INGRESS --allow=tcp:22 --source-ranges=<MY_IP>/32 --target-tags=robotics-sim
   ```

   You see a table with `robotics-ssh-my-ip  default  INGRESS  1000  tcp:22`.

6. **Cloud Shell.** The default network has two rules that open port 22 (SSH) and port 3389 (RDP) to all addresses (`0.0.0.0/0`). Turn them off:

   ```bash
   gcloud compute firewall-rules update default-allow-ssh --disabled && gcloud compute firewall-rules update default-allow-rdp --disabled
   ```

   You see `Updated [...default-allow-ssh].` and `Updated [...default-allow-rdp].`

7. **Cloud Shell.** Check the rules:

   ```bash
   gcloud compute firewall-rules list --format="table(name,disabled,sourceRanges.list(),allowed[].map().firewall_rule().list())"
   ```

   You see `robotics-ssh-my-ip  False  <MY_IP>/32  tcp:22`, and `True` in the column `DISABLED` for `default-allow-ssh` and `default-allow-rdp`. No row has port 6080.

8. **Cloud Shell.** Make the computer. Wait 1 to 2 minutes.

   ```bash
   gcloud compute instances create <VM_NAME> --zone=<GCP_ZONE> --machine-type=e2-standard-2 --image-family=ubuntu-2404-lts-amd64 --image-project=ubuntu-os-cloud --boot-disk-size=30GB --boot-disk-type=pd-balanced --tags=robotics-sim
   ```

   You see a table with `robotics-sim  africa-south1-a  e2-standard-2  ...  RUNNING`. The column `EXTERNAL_IP` shows the address of the computer. A warning about the disk size can show; it is normal.

**The computer uses the credit from now on.** If you stop work here, do part 6, "Stop".

## Part 3: connect, get the project and install Docker

Time: about 40 minutes the first time. Do this part one time.

### 3.1 Install the gcloud CLI in the Ubuntu terminal (one time)

The SSH tunnel starts on the laptop, so the laptop needs the `gcloud` program. Type these commands in the **Ubuntu terminal (WSL)**. The commands come from the Google page [Install the gcloud CLI](https://docs.cloud.google.com/sdk/docs/install) (read on 16 Dec 2026).

1. Install the packages that the next step needs. Type your Ubuntu password if the terminal asks for it.

   ```bash
   sudo apt-get update && sudo apt-get install -y ca-certificates gnupg curl
   ```

2. Add the Google package key and the package source:

   ```bash
   curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo gpg --dearmor --yes -o /usr/share/keyrings/cloud.google.gpg && echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | sudo tee /etc/apt/sources.list.d/google-cloud-sdk.list
   ```

   You see the `deb ...` line again. Do not do this step two times with `tee -a`: a second line in the file stops `apt-get update`.

3. Install the gcloud CLI. Wait 1 to 3 minutes.

   ```bash
   sudo apt-get update && sudo apt-get install -y google-cloud-cli
   ```

4. Check: type `gcloud --version`. You see `Google Cloud SDK` and a version number.

5. Sign in. The command shows a long address that starts with `https://accounts.google.com/`.

   ```bash
   gcloud auth login --no-launch-browser
   ```

   Copy the address into the web browser on Windows. Sign in with the Google account of the project. Click **Allow**. Copy the code that the page shows. Paste it into the Ubuntu terminal. Press Enter. You see `You are now logged in as [...]`.

6. Select the project:

   ```bash
   gcloud config set project <GCP_PROJECT>
   ```

   You see `Updated property [core/project].`

**Members who are not the account owner:** the account owner must first add you to the project. Google Cloud console > navigation menu > **IAM & Admin** > **IAM** > **Grant access**. Type your Google email. Roles: **Compute Admin** and **Service Account User**. Then do steps 1 to 6 with your own Google account. (Not tested.)

### 3.2 Connect to the cloud computer (first time)

7. **Ubuntu terminal (WSL).** Connect:

   ```bash
   gcloud compute ssh <VM_NAME> --zone=<GCP_ZONE>
   ```

   The first time, `gcloud` makes an SSH key. It asks for a passphrase: press Enter two times (no passphrase). It then sends the key to the project. Wait 30 to 60 seconds. You see a prompt like `yourname@robotics-sim:~$`. You are now **on the cloud computer**.

### 3.3 Get the project onto the cloud computer

Use **way A** when the GitHub repository has the project. Use **way B** when it does not. On 16 Dec 2026 the repository is empty, so way B is the way today.

**Way A: with GitHub.** On the cloud computer:

```bash
git clone <REPO_URL> ~/robotics-ai-sim && cd ~/robotics-ai-sim && ls
```

You see `docker-compose.yml`, `agents`, `scripts` and the other project files. If the repository is private, `git clone` asks for a user name and a token. If you do not have a token, use way B.

**Way B: with no GitHub.** Type `exit` to go back to the laptop. Then, in the **Ubuntu terminal (WSL)** on the laptop:

8. Pack the project folder in one file. The command leaves out the secret file `.env`, the old test runs and the folders that the cloud does not need.

   ```bash
   tar -C <PROJECT_DIR> -czf ~/robotics-ai-sim.tgz --exclude=./.env --exclude='./tests/run_*' --exclude=./tools/docbuild/node_modules --exclude=./handoffs --exclude=./deliverables --exclude=./presentation .
   ```

9. Check that `.env` is not in the file:

   ```bash
   tar -tzf ~/robotics-ai-sim.tgz | grep -E '(^|/)\.env$' || echo "OK: no .env in the file"
   ```

   You see `OK: no .env in the file`.

10. Copy the file to the cloud computer. Wait 1 to 5 minutes.

    ```bash
    gcloud compute scp ~/robotics-ai-sim.tgz <VM_NAME>:~/ --zone=<GCP_ZONE>
    ```

    You see `robotics-ai-sim.tgz  100%`.

11. Connect again (step 7). Then, **on the cloud computer**, unpack the file:

    ```bash
    mkdir -p ~/robotics-ai-sim && tar -xzf ~/robotics-ai-sim.tgz -C ~/robotics-ai-sim && cd ~/robotics-ai-sim && ls
    ```

    You see `docker-compose.yml`, `agents`, `scripts` and the other project files.

### 3.4 Install Docker on the cloud computer

12. **Cloud computer (SSH).** Run the setup script of the project. Wait 10 to 30 minutes.

    ```bash
    cd ~/robotics-ai-sim && bash scripts/setup_robotics_stack.sh --skip-terraform
    ```

    **What the script does** (we read the script; we did not run it on Google Cloud):

    | Order | Item | What happens on the cloud computer |
    | --- | --- | --- |
    | 1 | Checks | Ubuntu 24.04, CPU type, `sudo`, free disk (25 GB or more is recommended), memory (8 GB or more), internet access |
    | 2 | Base tools, Git, Python 3 | Installs the missing items with `apt-get` |
    | 3 | Docker Engine and Docker Compose | Adds the Docker package source, installs Docker, starts the Docker service, and adds your user to the group `docker` |
    | 4 | ROS 2 image | Downloads `osrf/ros:jazzy-desktop-full` (about 6.5 GB on disk) |
    | 5 | Smoke tests | Runs `hello-world` and starts ROS 2 in the image |
    | 6 | Report | Writes `scripts/setup_report_*.txt` |

    At the end you see `RESULT   : ALL ITEMS READY`. The terminal can also show `free disk ... 25 GB is recommended`: a 30 GB disk has about 28 GB free, so this warning is normal. `--skip-terraform` leaves out Terraform, because this guide does not use it.

13. Type `exit`. Then connect again (step 7). The group `docker` starts to work only after a new connection.

14. **Cloud computer (SSH).** Check Docker and the disk:

    ```bash
    docker run --rm hello-world && df -h /
    ```

    You see `Hello from Docker!`. In the `df` line, the column `Avail` shows 15G or more.

## Part 4: start the system and open the browser view

Time: about 20 minutes the first time (the image build), 3 to 5 minutes later.

1. **Ubuntu terminal (WSL), on the laptop.** If the system also runs on the laptop, stop it first: port 6080 on the laptop must be free.

   ```bash
   cd <PROJECT_DIR> && docker compose down
   ```

   If Docker Desktop is closed, you can skip this step.

2. **Ubuntu terminal (WSL).** Connect **with the tunnel**. This is the main command of this guide:

   ```bash
   gcloud compute ssh <VM_NAME> --zone=<GCP_ZONE> -- -L 6080:localhost:6080
   ```

   You see the prompt of the cloud computer. Keep this terminal open: when it closes, the tunnel closes.

3. **Cloud computer (SSH), first time only.** Make the settings file and set the slow-computer value:

   ```bash
   cd ~/robotics-ai-sim && cp .env.example .env && sed -i 's/^SCAN_TIMEOUT=.*/SCAN_TIMEOUT=3.0/' .env && grep -E '^(SCAN_TIMEOUT|VIEW_BIND)=' .env
   ```

   You see `SCAN_TIMEOUT=3.0` and `VIEW_BIND=127.0.0.1`. Do not change `VIEW_BIND`.

4. **Cloud computer (SSH), first time only.** Set your own password for the browser view:

   ```bash
   nano .env
   ```

   Find the line `VNC_PASSWORD=change-me`. Replace `change-me` with your own password (VNC uses the first 8 characters). Press Ctrl+O, then Enter to save. Press Ctrl+X to close.

5. **Cloud computer (SSH).** Build and start the system. The first build takes about 10 to 15 minutes (an estimate; not measured on Google Cloud).

   ```bash
   cd ~/robotics-ai-sim && docker compose up -d --build
   ```

   At the end you see `Container robotics-ai-sim-sim-1  Started` and the same line for `agent1` and `agent2`.

6. **Cloud computer (SSH).** Check the containers:

   ```bash
   docker compose ps
   ```

   You see 3 rows (`sim`, `agent1`, `agent2`). Each row shows `Up`.

7. **Web browser, on the laptop.** Open `http://localhost:6080`. Click `vnc.html` if the page shows a file list. Click **Connect**. Type the password of step 4.

   You see the Gazebo window with the arena and 2 robots that move. The world can take up to 2 minutes to show.

8. **Cloud computer (SSH).** Check that the agent gets laser data:

   ```bash
   docker compose logs --tail 5 agent1
   ```

   You see lines like `scans received: 357, nearest object ahead: 2.25 m`. The number of scans increases.

**On 2 CPUs the robots move slowly but correctly.** In the 2-CPU test on the laptop, the arena gave 1.3 laser scans each second. The robots drove 3.1 m and 4.7 m in 60 s. See [AWS_DEPLOY.md, part 6](AWS_DEPLOY.md#6-what-to-expect-speed-on-2-cpus).

**Second way to connect (plain `ssh`, not the main way).** Use it only if `gcloud` does not work on the laptop. It has more steps: you make a key, you add the key in the console, and you type the new IP address after each start.

| Step | Where | What to do |
| --- | --- | --- |
| 1 | Ubuntu terminal (WSL) | `ssh-keygen -t ed25519 -f ~/.ssh/robotics-gcp -C robotics` (press Enter two times) |
| 2 | Ubuntu terminal (WSL) | `cat ~/.ssh/robotics-gcp.pub` and copy the one line that it shows |
| 3 | Google Cloud console | Navigation menu > **Compute Engine** > **VM instances** > `robotics-sim` > **Edit** > **SSH Keys** > **Add item**. Paste the line. Click **Save**. |
| 4 | Google Cloud console | On the page **VM instances**, copy the **External IP** of `robotics-sim` |
| 5 | Ubuntu terminal (WSL) | `ssh -i ~/.ssh/robotics-gcp -L 6080:localhost:6080 robotics@<VM_IP>` |

The user name is `robotics` (the last word of the key line). This user has a different home folder from the `gcloud` user. Use one way only.

## Part 5: save the evidence

1. **Cloud computer (SSH).** While the browser view shows the robots, save a picture:

   ```bash
   cd ~/robotics-ai-sim && bash scripts/screenshot.sh cloud_view
   ```

   You see `Saved docs/evidence/cloud_view.png`.

2. **Cloud computer (SSH).** Save the container list and the agent log as text:

   ```bash
   docker compose ps > docs/evidence/cloud_ps.txt && docker compose logs --tail 20 agent1 > docs/evidence/cloud_agent1_log.txt && ls -l docs/evidence/cloud_*
   ```

   You see 3 files: `cloud_agent1_log.txt`, `cloud_ps.txt`, `cloud_view.png`.

3. **Ubuntu terminal (WSL), a second terminal on the laptop.** Copy the 3 files to the laptop:

   ```bash
   gcloud compute scp '<VM_NAME>:~/robotics-ai-sim/docs/evidence/cloud_*' <PROJECT_DIR>/docs/evidence/ --zone=<GCP_ZONE>
   ```

   You see 3 lines with `100%`. The files are now in the folder `docs\evidence\` of the project folder on Windows.

4. **Web browser.** Open `docs\evidence\cloud_view.png` and check that it shows the robots. Then tell the team that the cloud run is done, with the date.

## Part 6: stop after each session, and start again on a later day

### Stop (after each session)

1. **Cloud computer (SSH).** Stop the containers:

   ```bash
   cd ~/robotics-ai-sim && docker compose down
   ```

2. Type `exit`. The tunnel closes. The browser view stops.

3. **Ubuntu terminal (WSL)** (or Cloud Shell). Stop the computer. Wait about 1 minute.

   ```bash
   gcloud compute instances stop <VM_NAME> --zone=<GCP_ZONE>
   ```

4. Check:

   ```bash
   gcloud compute instances list
   ```

   The column `STATUS` shows `TERMINATED`. This word means "stopped". The computer does not use CPU credit now. The disk still uses a small amount (see [Cost](#cost)). The external IP address is released.

### Start again on a later day

1. **Ubuntu terminal (WSL).** Find the public IP address of the laptop again:

   ```bash
   curl -4 -s https://ifconfig.me ; echo
   ```

   If the address is different from `<MY_IP>`, update the firewall rule with the new address:

   ```bash
   gcloud compute firewall-rules update robotics-ssh-my-ip --source-ranges=<MY_IP>/32
   ```

2. **Ubuntu terminal (WSL).** Start the computer. Wait about 1 minute.

   ```bash
   gcloud compute instances start <VM_NAME> --zone=<GCP_ZONE>
   ```

   The computer gets a new external IP address. `gcloud compute ssh` finds the new address itself, so you do not type it.

3. Do part 4, steps 1, 2, 5, 6 and 7. The image build is now fast (the images are on the disk).

## Part 7: delete everything after the demo

Do this part after the exam. A deleted computer cannot come back.

1. Do part 5 first, if the evidence is not on the laptop.

2. **Ubuntu terminal (WSL)** (or Cloud Shell). Delete the computer and its disk:

   ```bash
   gcloud compute instances delete <VM_NAME> --zone=<GCP_ZONE> --delete-disks=all --quiet
   ```

3. Delete the firewall rule:

   ```bash
   gcloud compute firewall-rules delete robotics-ssh-my-ip --quiet
   ```

4. Check that nothing remains:

   ```bash
   gcloud compute instances list && gcloud compute disks list && gcloud compute addresses list
   ```

   You see `Listed 0 items.` three times.

5. **Google Cloud console.** Navigation menu > **Billing** > **Overview**. Check the credit that remains. In the next 2 days, the cost must not increase.

6. **Optional, only the account owner.** Shut down the whole project: Google Cloud console > navigation menu > **IAM & Admin** > **Settings** > **Shut down**. Type the project ID. Google deletes the project after 30 days.

---

## Cost

All costs come from the Free Trial credit (USD 300). Prices in USD for `africa-south1`, read on 16 Dec 2026.

| Item | Price | Source |
| --- | --- | --- |
| `e2-standard-2`, while it runs | USD 0.0737 each hour | gcloud-compute.com (a third-party page that copies the Google price list; data of 13 Dec 2026). In `us-central1` Google shows USD 0.0670. |
| External IP address, while the computer runs | USD 0.005 each hour | Google page "Virtual Private Cloud pricing" |
| Disk, 30 GB balanced | USD 0.1098 for each GB each month = about USD 3.29 each month, **also when the computer is stopped** | gcloud-compute.com, data of 13 Dec 2026 |
| Data to the internet (the browser view), to Africa | First 1 GB each month free, then USD 0.15 for each GB | Google page "Network pricing" |
| Data into the computer (downloads) | Free | Google page "Network pricing" |

| Use | Computer + IP | Disk | Data (estimate: 0.5 GB for each hour of view; not measured) | Total from the credit |
| --- | --- | --- | --- | --- |
| 10 hours in 1 week | USD 0.79 | USD 0.77 | USD 0.60 | **about USD 2.20** |
| 30 hours in 30 days | USD 2.36 | USD 3.29 | USD 2.10 | **about USD 7.80** |
| A computer that runs 24 hours each day for 30 days (forgotten) | USD 56.70 | USD 3.29 | depends on use | **about USD 60** |

The last row shows why you stop the computer after each session. For the official price, use the [Google Cloud pricing calculator](https://cloud.google.com/products/calculator).

## Problems and fixes

| Problem | Cause | Fix |
| --- | --- | --- |
| `ZONE_RESOURCE_POOL_EXHAUSTED` when you make the computer | Google has no free `e2-standard-2` in this zone now | Use zone `africa-south1-b`, then `europe-west1-b`. Change `<GCP_ZONE>` in all commands. |
| `Quota 'CPUS' exceeded` or a quota error | A Free Trial account cannot get a quota increase | Delete other computers in the project (`gcloud compute instances list`). Or use a different region. |
| `Compute Engine API has not been used in project` | Part 2, step 4 is not done | Type `gcloud services enable compute.googleapis.com`. Wait 2 minutes. |
| `Billing account for project ... is not found` or `is disabled` | The project has no billing account, or the Free Trial ended | Console > **Billing** > **Account management** (the name can change): link the Free Trial billing account to the project. If the trial ended, use Plan B (Codespaces). |
| `ssh: connect to host ... port 22: Connection timed out` | Your public IP address changed (often on a mobile network), so the firewall rule blocks you | Part 6, "Start again", step 1: update the firewall rule. |
| The IP address of the laptop changes each hour | The internet provider changes it | Use the Google IAP tunnel (not tested): in Cloud Shell type `gcloud services enable iap.googleapis.com && gcloud compute firewall-rules create robotics-ssh-iap --network=default --allow=tcp:22 --source-ranges=35.235.240.0/20 --target-tags=robotics-sim`. Then add `--tunnel-through-iap` to each `gcloud compute ssh` and `gcloud compute scp` command. |
| `Permission denied (publickey)` | The key is not on the computer yet, or a different Google account is signed in | Wait 60 seconds and connect again. Check `gcloud auth list`: the account with `*` must be the project account. |
| `bind [127.0.0.1]:6080: Address already in use` | The system also runs on the laptop | On the laptop: `cd <PROJECT_DIR> && docker compose down`. Or use `-L 6081:localhost:6080` and open `http://localhost:6081`. |
| The browser shows "This site can't be reached" at `localhost:6080` | The tunnel is closed, or the `sim` container does not run | Connect with part 4, step 2. On the cloud computer, check `docker compose ps`. |
| `permission denied while trying to connect to the Docker daemon socket` | The new group `docker` is not active yet | Type `exit`, then connect again (part 3, step 13). |
| The robot with `simple_agent` stops and starts | Laser data arrives too slowly on 2 CPUs | Check `grep SCAN_TIMEOUT .env` shows `3.0`. Then type `docker compose up -d`. |
| The view is very slow | The CPU draws the picture (no graphics card) | In `.env`, set `SCREEN_SIZE=1024x576` or `WORLD=diff_drive`. Then type `docker compose up -d`. |
| `no space left on device` | The disk is full | Type `docker system prune`. Then check `df -h /`. |
| The **SSH** button in the console does not connect | The firewall rule allows only your laptop address, not the Google browser terminal | This is correct. Use `gcloud compute ssh` from the Ubuntu terminal. |
| Cloud Shell closes | No activity for 40 minutes | Click **Reconnect**. The cloud computer is not affected. |

## AWS, Google Cloud or Codespaces

| Item | AWS ([AWS_DEPLOY.md](AWS_DEPLOY.md)) | Google Cloud (this guide) | GitHub Codespaces (Plan B) |
| --- | --- | --- | --- |
| Computer | `m7i-flex.large` (2 CPUs, 8 GB) | `e2-standard-2` (2 CPUs, 8 GB) | 2-core machine |
| Free by | Free tier (accounts from 15 Jul 2025) or credits | Free Trial credit USD 300, 90 days | 60 free hours each month |
| Payment card | Yes | Yes (identity only, no charge in the trial) | No |
| Region | One region, chosen in the console (not compared in this guide) | `africa-south1` (Johannesburg), the nearest Google region to Kampala | Chosen by GitHub |
| Browser view | SSH tunnel with a `.pem` key | SSH tunnel with `gcloud compute ssh` (no key file to keep) | Port 6080 in the **PORTS** tab |
| Get the project | `git clone` | `git clone` or `tar` + `gcloud compute scp` | Needs the project on GitHub |
| Status (16 Dec 2026) | Not run by the group | Not run by the group | Not run by the group |

**Our proposal:** use Google Cloud if the account owner can start a new Free Trial. Use Codespaces if no payment card is available, after the push to GitHub.
