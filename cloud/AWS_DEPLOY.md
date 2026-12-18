# Cloud guide: run the system on an AWS computer

A Google Cloud option is in `GCP_DEPLOY.md`.

> The text uses ASD-STE100 (Simplified Technical English) where possible.
>
> **Status (18 Dec 2026):** the team lead ran the system on an AWS EC2 computer (AWS Free plan), and the 2 robots moved in the browser view. **The evidence is not saved yet:** do part 4, step 4 at the next run. The run found 2 facts that this guide did not have: (1) an account on the new AWS Free plan can have a fixed Region (for Uganda: Europe (Stockholm), `eu-north-1`); use the Region that the console shows. (2) On EC2 the user `ubuntu` has no password; `scripts/setup_robotics_stack.sh` now tries `sudo` with no password first.

## Contents

1. [How it works](#1-how-it-works)
2. [Make the cloud computer (one time)](#2-make-the-cloud-computer-one-time)
3. [Install Docker and get the project (one time)](#3-install-docker-and-get-the-project-one-time)
4. [Start the system and open the browser view](#4-start-the-system-and-open-the-browser-view)
5. [Stop the computer after each session](#5-stop-the-computer-after-each-session)
6. [What to expect: speed on 2 CPUs](#6-what-to-expect-speed-on-2-cpus)
7. [Plan B: GitHub Codespaces](#7-plan-b-github-codespaces)
8. [Optional: Terraform](#8-optional-terraform)
9. [Problems and fixes](#9-problems-and-fixes)

## 1. How it works

The cloud computer runs the same containers as the laptop. The browser view stays private on the cloud computer. An **SSH tunnel** (an encrypted connection) brings it to your laptop.

```mermaid
flowchart LR
    subgraph LAP["Your laptop"]
        B["Web browser<br/>http://localhost:6080"]
        T["Terminal:<br/>ssh -L 6080:localhost:6080"]
    end
    subgraph AWS["AWS cloud computer (EC2, Ubuntu 24.04)"]
        S["sim container<br/>Gazebo + browser view<br/>port 6080, private"]
        A["agent1, agent2<br/>containers"]
    end
    B --> T
    T ==>|"SSH tunnel (encrypted)<br/>only port 22 is open"| S
    A <-->|"ROS 2 messages"| S
```

*Figure 1 — The video of the simulation goes through the SSH tunnel to your browser.*

**Comparison from the data world:** the SSH tunnel is like a VPN connection to a private database. The database port is not open to the internet, but your laptop can use it.

## 2. Make the cloud computer (one time)

| Step | Where | What to do | Value |
| --- | --- | --- | --- |
| 1 | AWS console → Billing → Credits | Record the amount of free credit. Select one region and always use it. | Example: `eu-west-1` |
| 2 | Billing → Budgets → Create budget | Use the template **Zero spend budget**. Add 2 email addresses. | You get an email if a cost starts |
| 3 | EC2 → Launch instances | Name | `robotics-sim` |
| 4 | | Image (AMI) | Ubuntu Server 24.04 LTS, 64-bit (x86) |
| 5 | | Instance type | `m7i-flex.large` (2 CPUs, 8 GB) |
| 6 | | Key pair | Create `robotics-key` (RSA, `.pem`). **Never put it in GitHub.** |
| 7 | | Network | Create a security group. Allow **SSH from "My IP" only**. Do **not** open port 6080. |
| 8 | | Storage | 30 GiB, gp3 |
| 9 | | Click **Launch instance** | Copy the **Public IPv4 address** |

**Cost rule:** `m7i-flex.large` is in the free tier for AWS accounts made on or after 15 Jul 2025. Older accounts use credits. If the console does not show "Free tier eligible", record the price for each hour before you continue.

## 3. Install Docker and get the project (one time)

On your laptop (Ubuntu / WSL2 terminal):

```bash
mkdir -p ~/.ssh && cp /mnt/c/Users/<you>/Downloads/robotics-key.pem ~/.ssh/ && chmod 400 ~/.ssh/robotics-key.pem
ssh -i ~/.ssh/robotics-key.pem ubuntu@<PUBLIC-IP>
```

On the cloud computer:

```bash
git clone https://github.com/<owner>/robotics-ai-sim.git && cd robotics-ai-sim
bash scripts/setup_robotics_stack.sh --skip-terraform
exit
```

The script installs Docker and downloads the ROS 2 image (about 2 GB). The command `exit` closes the connection. The `docker` group starts to work after you connect again.

Connect again, then do two checks. `docker run --rm hello-world` must show "Hello from Docker!". `df -h /` must show 15 GB or more of free space.

## 4. Start the system and open the browser view

1. Connect **with the tunnel**:
   ```bash
   ssh -i ~/.ssh/robotics-key.pem -L 6080:localhost:6080 ubuntu@<PUBLIC-IP>
   ```
2. On the cloud computer:
   ```bash
   cd ~/robotics-ai-sim && git pull
   cp .env.example .env
   nano .env        # set VNC_PASSWORD (your own), and SCAN_TIMEOUT=3.0
   docker compose up -d --build
   docker compose ps
   ```
3. On your laptop, open `http://localhost:6080` in a web browser. Type the password.
4. Save the evidence: type `scripts/screenshot.sh cloud_view`. Copy `docs/evidence/cloud_view.png` to your laptop with `scp`. Then put the file in GitHub.

**To show the view on a second device** (for example the lecturer's laptop): the person uses the same SSH tunnel. If that is not possible, do these steps for the demo only. Set `VIEW_BIND=0.0.0.0` in `.env`. Add a security-group rule for port 6080. Set the source of the rule to **that device's public IP address only** (`x.x.x.x/32`). **Never use Anywhere (`0.0.0.0/0`).** Delete the rule after the demo.

## 5. Stop the computer after each session

```bash
docker compose down
```

Then, in the AWS console: **Instance state → Stop instance**. A stopped computer does not use compute hours. The public IP address changes after each stop and start.

## 6. What to expect: speed on 2 CPUs

The cloud computer has no graphics card. The CPU draws the 3D picture and the laser data. We measured the speed on a laptop. We set a limit of 2 CPUs on the `sim` container (`docker update --cpus 2`).

| World | Laser data rate on 2 CPUs | What you see | Setting to use |
| --- | --- | --- | --- |
| `diff_drive` | No laser | Smooth | Defaults |
| `arena` | 1.3 scans each second (78 scans in 60 s) | The robots move slowly but correctly: 3.1 m and 4.7 m in 60 s | `SCAN_TIMEOUT=3.0` |
| `sandbox` | 2.1 scans each second (124 scans in 60 s) | The robots move correctly: 4.4 m and 7.5 m in 60 s. The start takes about 2 minutes. | `SCAN_TIMEOUT=3.0` |

**Why `SCAN_TIMEOUT=3.0`:** `simple_agent` stops the robot if the newest laser data is older than `SCAN_TIMEOUT` seconds. On 2 CPUs, laser data arrives 1 to 2 times each second, and not at a constant rate. With the default (1.0 s) the robot stops and starts again and again.

For long training runs, set `HEADLESS=1`. Then there is no Gazebo window, and the simulation uses less CPU.

## 7. Plan B: GitHub Codespaces

Use this plan if AWS is not available. It is free for 60 hours each month on a 2-core machine, with no payment card.

1. On GitHub: **Code → Codespaces → Create codespace on main** (2-core machine).
2. In the codespace terminal, type `df -h /`. At least 15 GB must be free.
3. Type `cp .env.example .env && docker compose up -d --build`.
4. **PORTS** tab → port **6080** → **Open in Browser**.
5. After use, go to https://github.com/codespaces → **…** → **Stop codespace**.

## 8. Optional: Terraform

`cloud/terraform/main.tf` makes the computer of part 2 with one command. The brief lists Terraform with a question mark, so this file is an extra.

```bash
cd cloud/terraform
terraform init
terraform apply -var "my_ip=<your public IP>" -var "key_name=robotics-key"
terraform destroy      # after the demo
```

**Status:** we checked the file syntax (`terraform fmt`). We did not run `terraform apply`.

## 9. Problems and fixes

| Problem | Cause | Fix |
| --- | --- | --- |
| The browser shows "connection refused" | The SSH tunnel is not open | Connect with `-L 6080:localhost:6080` (part 4, step 1) |
| The robot with `simple_agent` stops and starts | Laser data arrives too slowly | Set `SCAN_TIMEOUT=3.0` in `.env`. Then type `docker compose up -d`. |
| The view is very slow | The CPU draws the picture | In `.env`, set `SCREEN_SIZE=1024x576` or `WORLD=diff_drive` |
| `no space left on device` | The disk is full | Type `docker system prune`. Then check `df -h /`. |
| `Permission denied (publickey)` | Wrong key file or wrong user | Use `ubuntu@...`. Do `chmod 400` on the `.pem` file. |
