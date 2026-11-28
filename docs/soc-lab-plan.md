# SOC lab plan: BrightPath Tutoring

**Status:** Plan. Nothing is built yet.
**Lab owner:** Sabina (presents the SOC slide).
**Written for:** someone who has never used a SIEM, pfSense, or a virtual lab.

This file is the step-by-step guide for deliverables 3 and 4 (the SOC lab and the attack simulation log). It also explains how the lab results feed deliverables 5 and 6 (the incident response playbook and the final report).

---

## 1. What the lab has to prove

The presentation promised a mini SOC that a 13-person firm could actually run, tested with three safe incidents:

1. A brute-force login.
2. A phishing indicator.
3. The EICAR test file on an endpoint.

For each incident, the team records:

- the scenario and method
- the time it was executed
- whether it was detected (yes or no; a miss is a finding)
- the time detected and the alert name
- the time to contain and the time to recover
- a screenshot

**Evidence rule:** if there is no timestamp or screenshot, it did not happen.

The response always follows the same five steps, in this order: **Detect → Contain → Eradicate → Recover → Review.** The incident response policy and the playbook must use the same steps.

The lab is not a security product. It is the evidence that the “Detect” and “Respond” parts of the policy package can work at a firm with no security staff.

---

## 2. SOC basics in fifteen minutes

Read this section once before building anything.

### What a SOC does

A **Security Operations Center (SOC)** is the people and tools that watch an organization’s computers for signs of attack and respond when something looks wrong. Large companies have a room full of analysts. BrightPath has Kevin Osei, the one IT and systems administrator in the staff database. The capstone shows what a “SOC of one person, fifteen minutes a day” looks like.

A SOC does four things, over and over:

1. **Collect** logs from computers (logins, file changes, antivirus results).
2. **Detect** patterns in those logs that look like an attack.
3. **Alert** a person.
4. **Respond** using a written playbook.

### The tools in this lab

| Tool | What it is | Its job in the lab |
|------|------------|--------------------|
| VirtualBox | Runs “computers inside your computer” (virtual machines, or VMs) | Hosts every machine in the lab |
| pfSense | A free firewall and router | The lab’s internet gateway, DHCP server (hands out IP addresses), and DNS server |
| Wazuh | A free SIEM (Security Information and Event Management) | Collects logs, matches rules, raises alerts, shows a dashboard |
| Wazuh agent | A small program installed on each monitored machine | Sends that machine’s logs to Wazuh |
| Sysmon | A free Microsoft tool | Adds detailed Windows logs (for example, every DNS lookup) |
| Microsoft Defender | The antivirus built into Windows | Catches the EICAR test file |
| Hydra | A password-guessing tool | Performs the brute-force attack |
| EICAR test file | A harmless text string every antivirus treats as malware | Lets us test malware detection with no real malware |

### Words you will see

| Term | Meaning |
|------|---------|
| Log / event | One line a computer writes when something happens, such as “failed password for ebrooks from 10.0.10.45” |
| Rule | A pattern Wazuh looks for in logs. Each rule has an ID number (for example 5763) |
| Rule level | Severity from 0 to 15. In this lab, treat 10 or higher as “a person must look now” |
| Alert | An event that matched a rule at level 3 or above. Alerts show in the dashboard |
| True positive | An alert about something that really happened |
| False positive | An alert about something harmless |
| False negative (a miss) | An attack happened and no alert fired. In our log this is a finding, not a failure to hide |
| IOC (indicator of compromise) | A known-bad clue, such as a phishing domain name |
| MITRE ATT&CK | A public catalog of attacker techniques. Wazuh tags many alerts with a technique ID such as T1110 (brute force) |
| Time to detect | Alert time minus attack time |
| Contain | Stop the damage from spreading (lock the account, disconnect the machine) |
| Eradicate | Remove what the attacker left behind |
| Recover | Return to normal work |
| Snapshot | A saved copy of a VM at a moment in time. Restoring one is our “recover” button |

### How to read a Wazuh alert

Open an alert in the dashboard and look at these fields:

- `timestamp` is when Wazuh raised the alert. The dashboard shows it in your laptop’s time zone.
- `agent.name` is which machine the log came from.
- `rule.id`, `rule.level`, and `rule.description` say what matched and how serious it is.
- `data.srcip` and `data.dstuser` (on login alerts) say who attacked whom.
- `rule.mitre.id` gives the ATT&CK technique, if the rule has one.

### How a small business would run this for real

In the final report, describe this operating model:

- Kevin Osei (IT admin) opens the Wazuh dashboard for fifteen minutes every working morning and reviews every alert at level 10 or higher.
- Anything he cannot explain goes to Maria Alvarez (director) the same day, using the playbook.
- On Saturdays the on-shift staff from the database (front desk, Marcus Johnson, Grace Mensah) know who to call. Query Q7 in `docs/tutoring_lab_db.sql` produces that list.
- Email alerts and an outside managed security provider are recommendations for later, not part of the lab.

---

## 3. The lab at a glance

### Network

```
                Internet
                    |
          VirtualBox NAT (WAN)
                    |
          +-------------------+
          |  SMB-FW-01        |   pfSense: gateway, DHCP, DNS
          |  10.0.10.1        |
          +-------------------+
                    |
   Internal network "bp-lan"  10.0.10.0/24
     |               |                |                 |
SMB-SIEM-01     SMB-Server-01    SMB-Endpoint-01   SMB-Attacker-01
10.0.10.10      10.0.10.20       10.0.10.30        10.0.10.45
Wazuh           Ubuntu Server    Windows 11        Ubuntu + Hydra
     |
Host-only adapter (192.168.56.x)
     |
Your laptop's browser opens the Wazuh dashboard
```

Addresses `10.0.10.20` and `10.0.10.45`, and the host names `SMB-SIEM-01`, `SMB-Server-01`, and `SMB-Endpoint-01`, come from the presentation’s sample alert. The others are new.

pfSense does **not** see traffic between two machines on the same subnet. The attacker at `.45` talks straight to the server at `.20`, the way two devices on the same office Wi-Fi do. That is why containment in scenario 1 happens on the server and in VirtualBox, not in pfSense. A flat office network is itself a finding. The policy should recommend a separate guest Wi-Fi network.

### What each machine stands for in the BrightPath story

| VM | Role in the story | Link to the staff database |
|----|-------------------|----------------------------|
| SMB-FW-01 | The office router and firewall | None |
| SMB-SIEM-01 | Kevin’s monitoring server | it_system 6, “SIEM / Security Logging” |
| SMB-Server-01 | The Linux server that holds the Student Records Database | it_system 3, classified Restricted |
| SMB-Endpoint-01 | Priya Nair’s front-desk PC (asset `BP-DT-003`, Windows 11) | employee 1003 |
| SMB-Attacker-01 | An untrusted device that joined the office network | Not an employee |

Accounts on SMB-Server-01:

- `kosei`, Kevin Osei, the administrator.
- `ebrooks`, Ethan Brooks. HR has him **Suspended**, but his server account was never disabled. This is query Q5 in the database, and it is the target of the brute-force attack.
- `mjohnson`, Marcus Johnson, the active tutor with MFA off. This account is optional.

The presentation’s sample alert used the login `j.rivera`, who is not in the database. The team chose `ebrooks` instead, because it turns a database finding into a real attack. Update the slide when the real alert exists.

### Resources on this laptop

The lab laptop has 15.4 GB of RAM, a 10-core Intel i5-1245U, and a 256 GB SSD.

| VM | OS | CPUs | RAM | Disk (grows as used) |
|----|----|-----:|----:|----------------------|
| SMB-FW-01 | pfSense CE | 1 | 1 GB | 16 GB max, about 2 GB used |
| SMB-SIEM-01 | Wazuh OVA | 2–4 | 5 GB (4 GB minimum) | 50 GB max, about 10–15 GB used |
| SMB-Server-01 | Ubuntu Server 24.04 LTS | 1 | 1.5 GB | 20 GB max, about 5 GB used |
| SMB-Endpoint-01 | Windows 11 Enterprise (90-day evaluation) | 2 | 4 GB | 64 GB max, about 20–25 GB used |
| SMB-Attacker-01 | Linked clone of SMB-Server-01 | 1 | 1 GB | about 1–2 GB used |

Expect about 45–55 GB of real disk use, plus about 10 GB of installer files while you build.

Not every VM can run at the same time. Windows itself needs about 4 GB of RAM.

| Activity | VMs running | RAM used by VMs |
|----------|-------------|----------------:|
| Scenario 1, brute force | FW, SIEM, Server, Attacker | about 8.5 GB |
| Scenario 2, phishing | FW, SIEM, Endpoint, Attacker | about 11 GB |
| Scenario 3, EICAR | FW, SIEM, Endpoint | about 10 GB |

During scenarios 2 and 3, close the browser, Teams, and other heavy apps on the laptop. If it still freezes, lower Wazuh to 4 GB and Windows to 3 GB after Windows is installed.

---

## 4. Prepare the laptop (do this first)

### 4.1 Free disk space

Drive C: has only **13.5 GB free**. The lab needs about 60 GB.

1. **Delete the old Labtainer VM.** It is no longer needed. In VirtualBox, right-click `Labtainer_Custom` → **Remove** → **Delete all files**. Free space rises to about 54 GB.
2. **If the external USB drive is an SSD,** also put the lab on it. In VirtualBox, open **File → Preferences → General** and set **Default Machine Folder** to a folder on that drive before you create any VM. Save the installer ISOs there too. A USB flash stick is too slow for running VMs. Use a stick only to hold the ISOs.
3. **If you use only the internal drive,** delete each installer as soon as its VM is built, and keep at least 10 GB free for Windows itself.

### 4.2 Turn off the Windows hypervisor

This laptop runs Windows **Memory Integrity** (part of virtualization-based security). When it is on, VirtualBox runs on top of Microsoft’s hypervisor and every VM is much slower. You can see this as a **green turtle icon** in the VM window’s status bar. Wazuh and Windows 11 will be painfully slow that way.

1. Open **Windows Security → Device security → Core isolation details** and set **Memory integrity** to Off. Restart.
2. Open **Terminal (Admin)** and run:

   ```
   bcdedit /set hypervisorlaunchtype off
   ```

   Restart.
3. If the turtle is still there, open **Turn Windows features on or off**, clear **Virtual Machine Platform**, **Windows Hypervisor Platform**, and **Hyper-V** (if listed), and restart.
4. Open **Task Manager → Performance → CPU** and confirm it says **Virtualization: Enabled**. If it says Disabled, turn on Intel VT-x in the laptop’s BIOS or UEFI settings.

This lowers the laptop’s own protection, and WSL2 or Docker stop working until you turn it back. After the capstone, run `bcdedit /set hypervisorlaunchtype auto`, turn Memory integrity back on, and restart.

### 4.3 Downloads

Download each installer to the external drive if you have one.

| Item | Where | Notes |
|------|-------|-------|
| VirtualBox 7.2.16 | Already installed | Nothing to do |
| pfSense CE installer (AMD64 ISO) | [pfSense download](https://www.pfsense.org/download/) | Free, but Netgate asks you to make an account and “check out” at $0. The installer downloads pfSense from the internet during setup |
| Wazuh virtual machine (OVA) | [Wazuh OVA](https://documentation.wazuh.com/current/deployment-options/virtual-machine/virtual-machine.html) | A ready-made Wazuh server. Write down the version |
| Ubuntu Server 24.04 LTS | [Ubuntu Server](https://ubuntu.com/download/server) | Use 24.04, not a newer release. Wazuh’s SSH rules are well tested on it |
| Windows 11 Enterprise evaluation (ISO, English) | [Microsoft Evaluation Center](https://www.microsoft.com/en-us/evalcenter/evaluate-windows-11-enterprise) | Free for 90 days. Install it within 90 days of the presentation |

Sysmon and the EICAR string are downloaded later from inside the Windows VM. Nothing malicious ever touches the laptop itself.

### 4.4 Start a lab notebook

Open a text file (or the team chat) and record, as you go: every version number, every password you set, every MAC address, and every problem you hit and how you fixed it. Problems you solved make good material for the final report.

---

## 5. Build the lab

Build in this order. Each step depends on the one before it.

### Step 1. Create the host-only network (5 minutes)

1. In VirtualBox, open **File → Tools → Network Manager → Host-only Networks**.
2. If no network exists, click **Create**. The default `192.168.56.1/24` with the DHCP server enabled is fine.

The internal network `bp-lan` does not need to be created. VirtualBox creates it the first time a VM uses that name.

### Step 2. pfSense firewall, SMB-FW-01 (1–2 hours)

1. **New VM:** name `SMB-FW-01`, type **BSD**, version **FreeBSD (64-bit)**, 1 GB RAM, 1 CPU, 16 GB disk. Attach the pfSense ISO.
2. **Settings → Network:**
   - Adapter 1: **NAT**. This becomes the WAN, the link to the internet.
   - Adapter 2: **Internal Network**, name `bp-lan`. This becomes the LAN.
3. Start the VM and follow the installer. Assign **WAN = em0** and **LAN = em1**. Leave the WAN on DHCP. Choose to install pfSense CE.
4. When it finishes, remove the ISO (**Devices → Optical Drives**) and reboot.
5. At the pfSense console menu, choose **2) Set interface(s) IP address**, then **LAN**:
   - IPv4 address `10.0.10.1`, subnet bits `24`
   - No upstream gateway, no IPv6
   - Enable the DHCP server: start `10.0.10.100`, end `10.0.10.199`
6. **Check:** the console shows `LAN -> em1 -> v4: 10.0.10.1/24`.

The web settings page is opened later from the Windows VM, because it is the first lab machine with a browser.

### Step 3. Windows endpoint, SMB-Endpoint-01 (2–3 hours, mostly waiting)

1. **New VM:** name `SMB-Endpoint-01`, attach the Windows 11 ISO. VirtualBox detects Windows 11 and turns on EFI and TPM 2.0 for you.
2. On the unattended install page, set username `pnair`, a password, and host name `SMB-Endpoint-01`. Check **Install Guest Additions**.
3. Hardware: 4 GB RAM, 2 CPUs, 64 GB disk.
4. **Before the first boot:** Settings → Network → Adapter 1 → **Internal Network** `bp-lan`. pfSense must be running.
5. Start the VM and let Windows install.
6. In Windows, set the time zone to **(UTC-05:00) Eastern Time**.
7. Open PowerShell and run `ipconfig`. **Check:** an address between `10.0.10.100` and `10.0.10.199`, gateway `10.0.10.1`.
8. Open Edge and go to `https://10.0.10.1`. Accept the certificate warning. Sign in as `admin` / `pfsense`.
9. Complete the pfSense setup wizard:
   - Hostname `smb-fw-01`, domain `brightpath.lab`
   - Time zone `America/New_York`
   - **Change the admin password** and write it in the lab notebook
10. Take a VirtualBox snapshot of each VM named `installed`.

### Step 4. Fixed addresses through pfSense (30 minutes, repeated per VM)

Instead of configuring network settings inside each VM, let pfSense always hand each VM the same address based on its network card’s MAC address.

1. In VirtualBox, open **VM → Settings → Network → (the adapter on `bp-lan`) → Advanced → MAC Address**. It looks like `080027AB12CD`. Write it as `08:00:27:ab:12:cd`.
2. In pfSense, open **Services → DHCP Server → LAN → Static Mappings → Add**. Enter the MAC address, IP address, and host name.
3. Add one mapping per VM as you create it:

   | Host name | IP |
   |-----------|----|
   | SMB-SIEM-01 | 10.0.10.10 |
   | SMB-Server-01 | 10.0.10.20 |
   | SMB-Endpoint-01 | 10.0.10.30 |
   | SMB-Attacker-01 | 10.0.10.45 |

4. On Windows, run `ipconfig /release` and then `ipconfig /renew`. **Check:** `10.0.10.30`.

**Recommended, 10 minutes:** keep the lab away from your home network. In pfSense, open **Firewall → Rules → LAN** and add a **Block** rule above the default allow rules. Set source to **LAN net** and destination to `192.168.0.0/16`, then add a second rule for `172.16.0.0/12`. If your home Wi-Fi uses a `10.x` address, write that in the notebook and ask before blocking it. Do not block `10.0.10.0/24`.

### Step 5. Wazuh server, SMB-SIEM-01 (1–2 hours)

1. **File → Import Appliance**, choose the Wazuh `.ova`. Before importing, set RAM to 5120 MB and CPUs to 2–4.
2. **Settings → Display:** Graphics Controller **VMSVGA**. Wazuh’s documentation requires this for VirtualBox.
3. **Settings → Network:**
   - Adapter 1: **Internal Network** `bp-lan`. Agents send logs here.
   - Adapter 2: **Host-only Adapter**. Your laptop’s browser uses this.
4. Add the DHCP static mapping for Adapter 1’s MAC address to `10.0.10.10` (Step 4).
5. Start the VM and wait **5–10 minutes**. The Wazuh services are slow to start.
6. Sign in at the console as `wazuh-user` / `wazuh` and run `ip a`. **Check:** one address is `10.0.10.10` and one is `192.168.56.x`.
7. Run `sudo timedatectl set-timezone America/New_York`.
8. On your laptop, open `https://192.168.56.x` (the address you just saw). Accept the certificate warning. Sign in as `admin` / `admin`.
9. Change the default passwords. Follow **Securing your installation → Password management** in the Wazuh documentation. If you leave the defaults in place, write that down as a lab limitation for the report.
10. Snapshot: `installed`.

### Step 6. Ubuntu server, SMB-Server-01 (1–1.5 hours)

1. **New VM:** name `SMB-Server-01`, Ubuntu Server 24.04 ISO, **Skip unattended installation**, 1.5 GB RAM, 1 CPU, 20 GB disk.
2. Network Adapter 1: **Internal Network** `bp-lan`. Add the DHCP static mapping to `10.0.10.20`.
3. Install Ubuntu with these choices:
   - Server name `smb-server-01`
   - Your user: name Kevin Osei, username `kosei`
   - Check **Install OpenSSH server**
4. After reboot, sign in and run:

   ```
   sudo timedatectl set-timezone America/New_York
   sudo apt update && sudo apt -y upgrade
   ip a
   ```

   **Check:** the address is `10.0.10.20`.
5. Create the story accounts. The weak password is on purpose, because the attack needs something to find.

   ```
   sudo adduser ebrooks
   sudo adduser mjohnson
   ```

   Give `ebrooks` the password `Spring2026`. Write every password in the lab notebook.
6. **Check:** password login over SSH is allowed. Run `sudo sshd -T | grep passwordauthentication`. It should print `passwordauthentication yes`.
7. **Do not install the Wazuh agent yet.** The attacker VM is cloned from this one next, and it must not carry an agent.
8. Shut down the VM and take a snapshot named `base-os`.

### Step 7. Attacker, SMB-Attacker-01 (30 minutes)

1. Right-click `SMB-Server-01` → **Clone**. Name it `SMB-Attacker-01`. Choose **Generate new MAC addresses for all network adapters**, then **Linked clone**, from the `base-os` snapshot. A linked clone shares the original disk and uses almost no space.
2. Set the clone’s RAM to 1 GB. Add the DHCP static mapping for its new MAC address to `10.0.10.45`.
3. Start the clone, sign in, and give it its own identity:

   ```
   sudo hostnamectl set-hostname smb-attacker-01
   sudo rm /etc/machine-id && sudo systemd-machine-id-setup
   sudo reboot
   ```

4. After reboot, install the tools:

   ```
   sudo apt update && sudo apt -y install hydra
   ip a
   ```

   **Check:** `10.0.10.45`.
5. The SSH server copied from the original is not needed here. Remove it with `sudo apt -y remove openssh-server`.

### Step 8. Install the Wazuh agents (1–2 hours)

**Ubuntu server (SMB-Server-01).**

1. In the Wazuh dashboard, open **Agents management → Summary → Deploy new agent**.
2. Choose **Linux DEB amd64**. Set server address `10.0.10.10` and agent name `SMB-Server-01`.
3. Copy the install command the wizard shows and run it on the server. Then run the start commands it shows:

   ```
   sudo systemctl daemon-reload
   sudo systemctl enable --now wazuh-agent
   ```

4. **Check:** the dashboard lists `SMB-Server-01` as **Active**.
5. **Check:** the agent reads the SSH login log. Run `sudo grep -n "auth.log" /var/ossec/etc/ossec.conf`, which should print a line.

**Windows endpoint (SMB-Endpoint-01).**

1. In the deploy wizard, choose **Windows MSI**, server `10.0.10.10`, name `SMB-Endpoint-01`.
2. Open **PowerShell as Administrator** on the endpoint, paste the wizard’s command, then run `NET START Wazuh`.
3. **Check:** the dashboard lists `SMB-Endpoint-01` as **Active**.

Use the dashboard’s wizard for both agents. It picks an agent version that matches the server. An agent newer than the server will not connect.

**Sysmon on the endpoint (needed for scenario 2).**

1. In Edge on the endpoint, download [Sysmon](https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon) and the community configuration file `sysmonconfig-export.xml` from [SwiftOnSecurity/sysmon-config](https://github.com/SwiftOnSecurity/sysmon-config). Unzip Sysmon to `C:\Tools\Sysmon` and put the XML file in the same folder.
2. In PowerShell as Administrator:

   ```
   cd C:\Tools\Sysmon
   .\Sysmon64.exe -accepteula -i sysmonconfig-export.xml
   ```

3. **Check:** run `Get-Service Sysmon64`. Status should be `Running`.

**Send Sysmon and Defender logs to Wazuh.**

1. Open Notepad **as Administrator** and open `C:\Program Files (x86)\ossec-agent\ossec.conf`.
2. Paste this just before the last line, `</ossec_config>`:

   ```xml
   <localfile>
     <location>Microsoft-Windows-Sysmon/Operational</location>
     <log_format>eventchannel</log_format>
   </localfile>

   <localfile>
     <location>Microsoft-Windows-Windows Defender/Operational</location>
     <log_format>eventchannel</log_format>
   </localfile>
   ```

3. Save, then run `Restart-Service -Name wazuh` in PowerShell as Administrator.
4. **Check:** confirm that Microsoft Defender Real-time protection is On in Windows Security.

### Step 9. Freeze the lab (30 minutes)

The presentation says to freeze the lab before any simulation counts as evidence. Freezing means:

1. Start all five VMs, or the four you need, and confirm both agents show **Active**.
2. Create one harmless, known event. On SMB-Server-01, run `sudo -i` and then `exit`. Wazuh should raise a low-level “successful sudo” alert.
3. Take a **screenshot** that shows the dashboard alert, the agent list, and the laptop clock. This is the first piece of evidence.
4. Shut down each VM and take a snapshot named `frozen-YYYY-MM-DD`.
5. Write the version of every component in the lab notebook: VirtualBox, pfSense, Wazuh, Ubuntu, the Windows build, and Sysmon.

After the freeze, you can always restore the `frozen` snapshot, re-run a scenario, and get the same starting point.

---

## 6. Run the three scenarios

### Before every run

- Assign four roles. With four teammates, each person takes one:
  - **Attacker** runs the attack and says the start time out loud.
  - **Analyst** watches the Wazuh dashboard and calls out the alert.
  - **Responder** follows the playbook steps.
  - **Scribe** fills in the evidence log and takes screenshots.
- Do one **dry run** first and throw away its times. Then do the **recorded run**.
- All times are in Eastern time and include seconds.
- In the dashboard, open **Threat Hunting** (called **Discover** in some versions), set the time range to the last 15 minutes, and turn on auto-refresh.

### Finding the right Wazuh rule IDs

Rule IDs in this plan are what we expect, not guarantees. Confirm them on your Wazuh version by searching the built-in rules on SMB-SIEM-01:

```
sudo grep -rn 'id="5763"' /var/ossec/ruleset/rules/
sudo grep -rln "sysmon" /var/ossec/ruleset/rules/
sudo grep -rln "Defender" /var/ossec/ruleset/rules/
```

Whatever ID actually fires is the one that goes in the evidence log.

### Scenario 1: brute-force login

**Story.** An untrusted device on the office network guesses passwords for Ethan Brooks’s server account. HR suspended Ethan, but no one disabled the account (query Q5 in the database). The server holds student records.

**Set up, once.** On SMB-Attacker-01, create a short password list:

```
nano passwords.txt
```

Type about 15 common passwords, one per line, for example `password`, `123456`, `brightpath`, `Welcome1`, `Summer2026`, and put `Spring2026` last. Save with Ctrl+O, then exit with Ctrl+X.

**Run.**

1. Attacker types `date '+%F %T'` and reads the time out loud. This is the **time executed**.
2. Immediately run:

   ```
   hydra -l ebrooks -P passwords.txt -t 4 -V ssh://10.0.10.20
   ```

3. Hydra tries each password and reports when it finds `Spring2026`.

**Expected detection.** On agent `SMB-Server-01`, there should be one low-level “authentication failed” alert per wrong guess (rule 5760 is expected). Once enough failures pile up, a **level 10 brute-force alert** should fire (rule 5763 is expected). Then a “successful login” alert follows. Because `ebrooks` exists, the rule will probably not be 5712, the rule shown on the presentation slide. Rule 5712 is for usernames that do not exist. Update the slide with the real alert.

**Respond.**

| Step | What to do |
|------|------------|
| Detect | Analyst reads the level 10 alert time. Record `rule.id`, `data.srcip` (should be `10.0.10.45`), and `data.dstuser` (`ebrooks`) |
| Contain | On SMB-Server-01, lock and expire the account and end its sessions: `sudo usermod -L -e 1 ebrooks` and `sudo pkill -KILL -u ebrooks`. In VirtualBox, isolate the attacker: SMB-Attacker-01 → **Devices → Network → Connect Network Adapter** (uncheck). Record the time |
| Eradicate | Look for anything the attacker left: `last -n 20`, `sudo ls -la /home/ebrooks/.ssh/`, `sudo crontab -u ebrooks -l`. Write down what you checked, even if it is empty |
| Recover | Confirm the server and student records are reachable for `kosei` and `mjohnson`. `ebrooks` stays disabled because HR suspended him. Record the time |
| Review | Write down the root cause, which is that a suspended person still had an account. Note the policy changes: same-day access removal, SSH keys or MFA instead of passwords, and automatic blocking |

**Optional extra.** Turn on Wazuh **active response** so Wazuh blocks the attacker’s IP by itself when the brute-force rule fires. Then re-run from the frozen snapshot and compare manual containment time with automatic. Search “active response” and “firewall-drop” in the Wazuh documentation.

### Scenario 2: phishing indicator

**Story.** Priya Nair at the front desk gets an email: “Your BrightPath billing account is overdue. Sign in to view the invoice.” The link goes to a fake login page on the attacker’s machine. Wazuh flags the lookup of a known phishing domain. Nobody needs to type a real password.

**Set up, once.**

1. **Fake page on SMB-Attacker-01.**

   ```
   mkdir ~/phish && cd ~/phish
   nano index.html
   ```

   Paste:

   ```html
   <html><body>
   <h2>BrightPath Billing</h2>
   <p>Sign in to view your overdue invoice.</p>
   <form><input placeholder="Email"><br><input type="password" placeholder="Password"><br>
   <button>Sign in</button></form>
   </body></html>
   ```

2. **Phishing domain in the lab’s DNS.** In pfSense, open **Services → DNS Resolver → Host Overrides → Add**:
   - Host `brightpath-billing`
   - Domain `example`
   - IP `10.0.10.45`

   The name `brightpath-billing.example` now works only inside the lab.
3. **Indicator list in Wazuh.** On SMB-SIEM-01:

   ```
   echo "brightpath-billing.example:phishing" | sudo tee /var/ossec/etc/lists/phishing-domains
   sudo chown wazuh:wazuh /var/ossec/etc/lists/phishing-domains
   sudo nano /var/ossec/etc/ossec.conf
   ```

   Inside the `<ruleset>` section, next to the other `<list>` lines, add:

   ```xml
   <list>etc/lists/phishing-domains</list>
   ```

4. **Custom alert rule.** Find the built-in rule for Sysmon Event 22 (DNS query):

   ```
   sudo grep -rn -B2 -A4 "Event 22" /var/ossec/ruleset/rules/ | head -40
   ```

   Note its rule ID. We expect `61650`. Then open the local rules file:

   ```
   sudo nano /var/ossec/etc/rules/local_rules.xml
   ```

   Add this at the bottom, replacing `61650` if your ID is different:

   ```xml
   <group name="brightpath,phishing,">
     <rule id="100100" level="12">
       <if_sid>61650</if_sid>
       <list field="win.eventdata.queryName" lookup="match_key">etc/lists/phishing-domains</list>
       <description>BrightPath: endpoint looked up known phishing domain $(win.eventdata.queryName)</description>
       <mitre>
         <id>T1566.002</id>
       </mitre>
     </rule>
   </group>
   ```

   Then run `sudo systemctl restart wazuh-manager`.

**Run.**

1. On SMB-Attacker-01, start the fake site: `cd ~/phish && sudo python3 -m http.server 80`.
2. On SMB-Endpoint-01, note the time from the taskbar clock or with `Get-Date -Format "yyyy-MM-dd HH:mm:ss"`. This is the **time executed**.
3. In Edge, open `http://brightpath-billing.example`. That is the “click”.

**Expected detection.** Rule `100100`, level 12, on agent `SMB-Endpoint-01`, showing the domain name.

Do not test with `nslookup`. It skips the Windows DNS service, so Sysmon never sees the lookup. Use the browser or `Resolve-DnsName brightpath-billing.example`.

**Respond.**

| Step | What to do |
|------|------------|
| Detect | Record the alert time, rule ID, domain, and agent |
| Contain | Block the domain for the whole office. In pfSense, change the host override IP from `10.0.10.45` to `0.0.0.0`. If the user typed a password, isolate the endpoint (uncheck its network adapter in VirtualBox). Record the time |
| Eradicate | Delete the email and any downloaded file, then clear Edge’s browsing data. In the real business, also reset Priya’s Microsoft 365 password, sign her out of all sessions, and check her mailbox for new forwarding rules. Write these as playbook steps even though the lab cannot test them |
| Recover | Reconnect the endpoint and confirm normal sites still load. Record the time |
| Review | Write down that the domain was caught only because it was already on the indicator list. That is a limit worth stating. Policy follow-ups: a “report phishing” habit, short awareness training, and DNS filtering |

**What a miss looks like.** If no alert fires, check Event Viewer → **Applications and Services Logs → Microsoft → Windows → Sysmon → Operational** for an Event 22 with the domain. If the event is there and Wazuh did not alert, the problem is the rule or the list. If the event is missing, the problem is Sysmon or Edge. Either way, record it as a finding, fix it, restore the frozen snapshot, and run again.

### Scenario 3: EICAR test file

**Story.** A “worksheet” attachment from a parent turns out to be malware. We use the EICAR test file, which is harmless and which every antivirus is built to detect.

**Run.**

1. On SMB-Endpoint-01, open the [EICAR test file page](https://www.eicar.org/download-anti-malware-testfile/) in Edge and copy the one-line EICAR string.
2. Open Notepad and paste the string. Note the time. This is the **time executed**.
3. Choose **Save As**, set **Save as type** to **All files**, and save as `C:\Users\pnair\Downloads\worksheet.com`.
4. Defender should react within seconds with a “Threats found” notification.

Do not paste the EICAR string into this repo or any file on the laptop itself. Defender will quarantine that file too.

**Expected detection.** A Wazuh alert from agent `SMB-Endpoint-01` for a Microsoft Defender malware detection (Windows Defender event 1116), followed by Defender’s action (event 1117).

**Respond.**

| Step | What to do |
|------|------------|
| Detect | Record the Wazuh alert time and rule ID. Also screenshot **Windows Security → Protection history** |
| Contain | Defender quarantines the file automatically. Containment time is the time of the event 1117 “action taken” alert. In the playbook, if Defender had *not* removed the file, the step is to isolate the PC |
| Eradicate | Confirm the file is gone from Downloads. Run a quick scan in PowerShell as Administrator: `Start-MpScan -ScanType QuickScan` |
| Recover | No restore needed. Note that a snapshot restore would be the recovery path for a real infection |
| Review | Write down that automatic antivirus plus central logging closed the loop with no human action, and that the alert gave Kevin a record even though Priya might not report it. Policy follow-ups: Defender stays on and updated on every device, including the two Windows 10 PCs in the database that are past end of support |

---

## 7. Evidence log

Fill one block per recorded run. When the first scenario runs, keep the log in `docs/soc-evidence-log.md`. Store screenshots in `docs/evidence/` with names like `S1_2026-12-05_1402_alert.png`.

```
Scenario:            S1 Brute-force login
Method:              hydra, 15-password list, against ebrooks on SMB-Server-01
Run type:            Recorded (dry run done on ____)
Time executed:       2026-__-__ __:__:__
Detected:            Yes / No
Alert:               rule ____ level __ "________________"
Time detected:       __:__:__        Time to detect: __:__:__
Contained at:        __:__:__        Time to contain: __:__:__
Recovered at:        __:__:__        Time to recover: __:__:__
Screenshots:         S1_..._alert.png, S1_..._contain.png
Notes / findings:
```

- Time to detect is the alert time minus the time executed.
- Time to contain is the containment time minus the alert time.
- Time to recover is the recovery time minus the alert time.

---

## 8. Turn lab results into the other deliverables

### Incident response playbook (deliverable 5)

Write one page per scenario using the same five headings. Name real roles from the database:

- **Reporter:** whoever notices, often Priya at the front desk.
- **Responder:** Kevin Osei.
- **Decision maker and parent communication:** Maria Alvarez.
- **Saturday contacts:** from query Q7.

Every action in the playbook must be something the team actually did, or something clearly marked “not testable in the lab”.

### Policies (deliverable 2)

Each scenario should change at least one policy sentence:

| Scenario | Policy | Example rule |
|----------|--------|--------------|
| Brute force | Access control | “Kevin Osei disables every account of a departing or suspended person on the same day HR records the change.” |
| Phishing | Acceptable use | “Staff report a suspicious email to Kevin before clicking any link in it.” |
| EICAR | Acceptable use / device rules | “Microsoft Defender stays on and updating on every center device.” |
| All three | Incident response | Use the same five steps as the playbook |

### Risk assessment (deliverable 1)

Use the database queries for the inventory and current findings: Q2 (no MFA or unencrypted device), Q4 (tutors with too much access), and Q5 (suspended accounts that still have access). The lab shows that the Q5 finding is exploitable.

**Optional evidence:** in the Wazuh dashboard, open **Configuration Assessment** for `SMB-Endpoint-01` and screenshot its CIS benchmark score. It shows which secure-configuration checks the front-desk PC fails.

### Framework mapping for the final report (deliverable 6)

Confirm each number against the current CIS Controls v8.1 and NIST CSF 2.0 lists before submitting.

| Scenario | CIS Controls IG1 | NIST CSF 2.0 |
|----------|------------------|--------------|
| Brute force | 5.3 Disable dormant accounts · 6.2 Access revoking process · 8.2 Collect audit logs | PR.AA-01 · DE.CM-09 · DE.AE-02 · RS.MI-01 |
| Phishing | 9.2 DNS filtering · 14.2 Social engineering training · 8.2 Collect audit logs | PR.AT-01 · DE.CM-01 · DE.AE-02 · RS.MI-01 |
| EICAR | 10.1 Anti-malware software · 10.2 Automatic signature updates | DE.CM-09 · RS.MI-01 · RS.MI-02 |
| All | 17.1–17.3 Incident response management | RS.MA-01 · RC.RP-01 |

### Presentation

- Replace the illustrative alert on the SOC slide (rule 5712, `j.rivera`, 42 seconds) with the real recorded alert and real times.
- Add a results table: each scenario, detected yes or no, time to detect, and time to contain.
- If anything was missed, show it. A documented miss followed by a fix is stronger than a perfect table.

---

## 9. Schedule: presenting next week

The work is about 20–25 hours. With the presentation next week, the lab owner builds over the weekend, and the other three teammates write the risk assessment, policies, and playbook draft from the database at the same time. The writing does not have to wait for the lab.

| Day | Lab owner | Rest of the team |
|-----|-----------|------------------|
| Fri–Sat | Section 4: delete Labtainer, turn off the hypervisor, start every download. Steps 1–3: pfSense and the Windows endpoint | Risk assessment from database queries Q2, Q4, Q5. Freeze the company profile with the database roster |
| Sat–Sun | Steps 4–7: fixed addresses, Wazuh, Ubuntu server, attacker | Draft the four policies and the playbook skeleton (section 8) |
| Sun–Mon | Step 8 agents, Sysmon, Defender logs. Step 9 freeze | Read section 6 so everyone knows their scenario role |
| Mon–Tue | Team session: scenarios 1, 3, then 2, each with a dry run and a recorded run | Same session, in the attacker, analyst, responder, and scribe roles |
| Tue–Wed | Evidence log and screenshots | Finish the playbook from real times. Update policies, framework mapping, and slides |

**If time runs short, cut in this order:**

1. Skip the optional active response test and the Configuration Assessment screenshot.
2. Run scenario 1 first. It needs no Windows VM and is the most reliable.
3. Then scenario 3 (EICAR). It needs Windows, but nothing custom.
4. Scenario 2 (phishing) has the most setup. If it is not finished, present it as designed and not yet tested. That is honest under the evidence rule, and it is better than a result you cannot prove.

---

## 10. Troubleshooting

| Problem | Likely cause and fix |
|---------|----------------------|
| VMs are very slow, green turtle icon | The Windows hypervisor is still on. Repeat section 4.2 |
| “VT-x is disabled” error | Turn on virtualization in the laptop BIOS or UEFI |
| “This PC can’t run Windows 11” | The VM needs EFI, TPM 2.0, and 4 GB RAM. Recreate it and let VirtualBox pick the Windows 11 settings |
| A VM gets a `.100–.199` address instead of its fixed one | Wrong MAC in the pfSense static mapping, or the VM has not renewed. Check the MAC, then reboot the VM |
| Wazuh dashboard will not load | Wait 10 minutes after boot. Check with `sudo systemctl status wazuh-indexer wazuh-manager wazuh-dashboard`. Give the VM more RAM if the indexer keeps stopping |
| Agent shows “Never connected” or “Disconnected” | Check that the agent points at `10.0.10.10` and the server VM is running. Agent version must not be newer than the server |
| No SSH alerts in scenario 1 | Check `/var/log/auth.log` on the server for “Failed password” lines. If the file is missing, run `sudo apt install rsyslog` |
| No Sysmon alerts in scenario 2 | Sysmon not running, wrong channel name in `ossec.conf`, the agent was not restarted, or you used `nslookup` |
| Times do not line up | One VM is in UTC. Set every VM to Eastern time and write all evidence times in Eastern |
| Laptop runs out of disk | Delete installer ISOs and remove old snapshots you no longer need |

---

## 11. References

- [Wazuh quickstart and requirements](https://documentation.wazuh.com/current/quickstart.html)
- [Wazuh virtual machine (OVA)](https://documentation.wazuh.com/current/deployment-options/virtual-machine/virtual-machine.html)
- [Wazuh proof-of-concept guide](https://documentation.wazuh.com/current/proof-of-concept-guide/index.html): step-by-step detection examples, including brute force and malware
- [pfSense installation](https://docs.netgate.com/pfsense/en/latest/install/index.html)
- [Sysmon](https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon)
- [EICAR test file](https://www.eicar.org/download-anti-malware-testfile/)
- [MITRE ATT&CK](https://attack.mitre.org/): T1110 Brute Force, T1566 Phishing
- [CIS Controls v8.1](https://www.cisecurity.org/controls/v8-1)
- [NIST Cybersecurity Framework 2.0](https://www.nist.gov/cyberframework)

---

## 12. Decisions the team still has to make

Decided: the presentation is next week, the lab runs on Sabina’s laptop after deleting Labtainer (with an external drive if it is an SSD), and the brute-force target is `ebrooks`.

Still open:

1. **Roster:** `docs/company-profile.md` still lists an operations lead, a site supervisor, and a bookkeeper. The database has an IT administrator, three lead tutors, and seven tutors. Use the database roster when the profile is frozen.
2. **Wazuh active response:** include the automatic-blocking comparison in scenario 1, or skip it. Skip it if the schedule slips.
