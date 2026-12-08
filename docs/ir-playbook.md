# Incident response playbook

Tested against `docs/soc-evidence-log.md` on December 7, 2026. Times are Eastern. The steps match `docs/policies/incident-response.md`.

These steps match the research paper’s incident policy. Maria Alvarez is the Security Program Manager and the decision maker. Kevin Osei is IT support and does the technical work. The containment target is 15 minutes from the alert. All three measured containments met it.

**Reporter:** Priya Nair, front desk, unless the monitoring alert is what starts the case.
**Responder:** Kevin Osei.
**Decision maker and parent communication:** Maria Alvarez.
**Saturday, 10:00–14:00:** Priya Nair, 212-555-0103, calls Kevin and then Maria. Marcus Johnson and Grace Mensah are on site. They are not the incident leads.

Anything marked **Not testable in the lab** was not done. It is still the business step.

## Scenario 1 — guessed password

**Story.** Ethan Brooks is Suspended and still has an account. MFA is off. From another machine, an attacker tries common passwords and then signs in.

**Lab result.** Detected. High severity, because the login succeeded.

### Detect

Wazuh on SMB-Server-01 raised rule 5763, level 10, at 16:02:55 (“sshd: brute force trying to get access to the system”), then rule 40112, level 12, at 16:02:57 (“Multiple authentication failures followed by a success”). Hydra had started at 16:02:47. Time to detect was about 8 seconds.

In the business, Kevin is the person who sees that alert. If Priya hears that a tutor cannot sign in, she calls Kevin and does not reset the password herself.

An earlier run at 15:51, with only six passwords, produced failure alerts and a success alert, and did not produce rule 5763. The graded run is 16:02. Both runs are kept.

### Contain

At 16:09:00 Kevin locked and expired the account (`sudo usermod -L -e 1 ebrooks`) and stopped any process still running as that user. Time to contain was about 6 minutes. The account stays locked.

**Not testable in the lab:** telling Maria, and removing the same person from Microsoft 365, the booking tool, and billing on the same day. The policy requires all of those. The lab only has the server account.

### Eradicate

Checked at 16:09. There was no `/home/ebrooks/.ssh/` directory and no crontab for `ebrooks`. `last` showed reboots, not a leftover session. Nothing else had to be deleted.

### Recover

At 16:09 the administrator prompt for Kevin still worked. Ethan does not get the account back while he is Suspended. No system restore was required.

### Review

The alert was faster than the person. Eight seconds to detect, six minutes to lock the account. The first password list was too short to trip the brute-force rule, so a single success alert still has to be treated as serious. Policy change: a Suspended person loses every account the same day.

## Scenario 2 — phishing link

**Story.** Priya receives a message that a BrightPath billing account is overdue. The link opens a fake sign-in page. She is supposed to report it before clicking. The lab clicked on purpose so the alert could be timed.

**Lab result.** Detected on the second attempt. Medium in the lab, because no password was typed. High if a password had been typed.

### Detect

The graded click was at 18:45:57. Sysmon recorded `brightpath-billing.example` at 18:46:02 and 18:46:03. Wazuh raised rule 100100, level 12, at 18:46:07 and 18:46:08 on SMB-Endpoint-01: “BrightPath: endpoint looked up known phishing domain.” Time to detect was 10 seconds. The two alerts are one click looked up twice.

The first browser open, before 18:39, loaded the same page and produced no alert. Edge did not use the Windows DNS client, and the agent was not reading the Sysmon log yet. The agent started reading that log at 18:45:49.

In the business, Priya reports the email to Kevin before she clicks. Kevin still checks whether the name was looked up.

### Contain

At 18:53:50 the lab DNS entry for `brightpath-billing.example` was changed from the attacker’s address, 10.0.10.45, to 0.0.0.0. A later lookup returned 0.0.0.0. Time to contain was about 8 minutes. No password was typed, so the PC was not taken off the network.

**Not testable in the lab:** if a password had been typed, Kevin would reset Priya’s Microsoft 365 password, sign her out of every session, and disconnect that PC until the reset was done.

### Eradicate

At 19:00 the fake page was stopped and the folder was deleted. At 19:01 Edge history and cached files for the last hour were cleared. There was no email to delete and no downloaded file.

**Not testable in the lab:** resetting the Microsoft 365 password, ending sessions, and checking the mailbox for a new forwarding rule. Those three stay in this playbook because the lab has no Microsoft 365 tenant.

### Recover

At 19:03 Wikipedia loaded in Edge. Ordinary browsing worked. The phishing name still resolved only to 0.0.0.0. Time from the alert to recovery was about 17 minutes.

### Review

The name was caught because it was already on the indicator list. A new lookalike domain would not match rule 100100 until someone adds it. The first click was a real miss and is part of the record. Policy change: staff report the message before they click, and the agent must be reading Sysmon or the click is invisible.

## Scenario 3 — malicious file

**Story.** A worksheet attachment is malware. The lab used the harmless EICAR test file, saved as `worksheet.com` in Priya’s Downloads folder.

**Lab result.** Detected on the third attempt. Low as a contained test file. High if Defender had not removed it.

### Detect

At 17:21:52 Wazuh raised rule 62123, level 12, on SMB-Endpoint-01: Windows Defender detected severe potentially unwanted software. The path in the alert is `powershell.exe`, because PowerShell downloaded the file. Protection history names `C:\Users\pnair\Downloads\worksheet.com`. Same incident.

Two earlier downloads were quarantined on the PC at 17:05 and 17:13 and never became Wazuh alerts. The Defender log was not connected until 17:21:16. Rule 60642, “Software protection service scheduled successfully,” is not a detection.

In the business, Defender is the first reporter. Kevin still needs the alert, because Priya may not see the quarantine.

### Contain

At 17:22:08 rule 62124 recorded Defender’s action. Protection history showed Quarantined, Severe, Virus, at 17:22. Time to contain was 16 seconds. Defender did this without a person.

**Not testable as a separate click:** if Defender had not removed the file, Kevin would disconnect SMB-Endpoint-01 from the network and then scan it.

### Eradicate

At 17:47 the file was gone from Downloads, and a Defender quick scan finished with no new threat.

### Recover

No files had to be restored. The PC kept working. For real ransomware, recovery is a restore from the weekly offline copy after Kevin checks that the copy is clean. A virtual-machine snapshot is the lab version of that restore. It was not needed here.

Time from the alert to the clean scan was about 25 minutes. Most of that was the wait before the check, not the scan.

### Review

Local antivirus worked immediately. Central logging did not, until the Defender channel was added. Policy change: Defender stays on and updating, and Kevin confirms the agent is reading the Defender operational log. The two Windows 10 PCs in the database are included until they are replaced.

## After every case

Kevin writes four times into the evidence log: executed, detected, contained, recovered. Maria decides whether parents are told. The team keeps misses. A result with no time and no screenshot is not used in the report.
