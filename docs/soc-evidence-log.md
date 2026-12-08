# SOC evidence log

Times are Eastern, from the laptop clock and the Wazuh Events view. The lab was frozen before these tests with the sudo alert on SMB-Server-01 at Dec 7, 2026 00:26:35, rule 5403.

## Scenario 1 — brute-force login

Recorded run. Target: `ebrooks` on SMB-Server-01 (`10.0.10.20`), from SMB-Attacker-01, using Hydra and a 10-password list ending in `Spring2026`.

| Event | Time | Evidence |
|-------|------|----------|
| Hydra started | 16:02:47 | Attacker console |
| Brute-force alert | 16:02:55 | Rule 5763, level 10, agent SMB-Server-01 |
| Failures followed by success | 16:02:57 | Rule 40112, level 12, agent SMB-Server-01 |
| Account locked | 16:09:00 | `sudo usermod -L -e 1 ebrooks` |
| Recovery confirmed | 16:09:00 | Same minute: server still at the `kosei` prompt; no SSH key and no crontab for `ebrooks` |

- Time to detect: about 8 seconds (16:02:55 minus 16:02:47).
- Time to contain: about 6 minutes (16:09:00 minus 16:02:55).
- First run at 15:51 used only six passwords. Wazuh recorded the failures (rules 5760 and 5503) and the success (rule 5715), but not rule 5763. The graded run is the 16:02 test.
- Eradication check: `/home/ebrooks/.ssh/` does not exist. `crontab` for `ebrooks` does not exist. `last` showed reboots, not a leftover session.
- `ebrooks` stays locked. That is the same-day removal the access control policy will require.

Screenshots: `docs/evidence/S1_failures_and_success.png`, `docs/evidence/S1_hydra_graded.png`, `docs/evidence/S1_bruteforce_alert.png`, `docs/evidence/S1_account_locked.png`. Lab freeze: `docs/evidence/05_lab_freeze_sudo_alert.png`.

## Scenario 2 — phishing

Recorded run. Fake billing page on SMB-Attacker-01 (`~/phish/index.html`, Python on port 80). pfSense host override: `brightpath-billing.example` → `10.0.10.45`. Wazuh list `etc/lists/phishing-domains` and local rule 100100, level 12, on top of Sysmon DNS rule 61650.

The first browser open, before 18:39, loaded the page and produced no Wazuh alert. Edge resolved the name without the Windows DNS client, so Sysmon wrote no Event 22, and the agent was not reading the Sysmon log yet. The agent began reading `Microsoft-Windows-Sysmon/Operational` at 18:45:49. The graded click used Edge with asynchronous DNS turned off, plus `Resolve-DnsName`.

| Event | Time | Evidence |
|-------|------|----------|
| Graded click | 18:45:57 | `Get-Date` on SMB-Endpoint-01 |
| DNS answer | 18:45:57 | `brightpath-billing.example` → `10.0.10.45` |
| Sysmon Event 22 | 18:46:02 and 18:46:03 | QueryName `brightpath-billing.example` |
| Phishing alerts | 18:46:07 and 18:46:08 | Rule 100100, level 12, agent SMB-Endpoint-01 |
| Domain blocked | 18:53:50 | Host override changed to `0.0.0.0`. `Resolve-DnsName` returned `0.0.0.0`, not `10.0.10.45` |
| Fake page removed | 19:00 | Python stopped with Ctrl+C. `rm -rf ~/phish`. `ls` reported no such folder |
| Edge data cleared | 19:01 | Browsing history and cached files for the last hour. The panel closed immediately |
| Normal browsing restored | 19:03 | `https://www.wikipedia.org` loaded in Edge on SMB-Endpoint-01 |

- Time to detect: 10 seconds (18:46:07 minus 18:45:57). Two alerts because the name was looked up twice. Same click.
- Time to contain: about 8 minutes (18:53:50 minus 18:46:07).
- Description: “BrightPath: endpoint looked up known phishing domain.” No password was typed.
- Eradication finished at 19:01. The fake page was gone at 19:00, and Edge history and cache for the last hour were cleared at 19:01. No email, no downloaded file, and no password. A Microsoft 365 password reset, sign-out of all sessions, and a check for mailbox forwarding rules stay playbook steps, because the lab has no Microsoft 365 tenant.
- Time to eradicate: about 15 minutes (19:01 minus 18:46:07).
- Time to recover: about 17 minutes (19:03 minus 18:46:07). The endpoint stayed on the network. Recovery was confirmed when Wikipedia loaded.
- Review: Wazuh caught the name only because `brightpath-billing.example` was already on the indicator list. The first browser open did not alert, because Edge skipped the Windows DNS client and the agent was not reading Sysmon yet. A domain that is not on the list would not match rule 100100.

Screenshots: `docs/evidence/S2_dns_override.png`, `docs/evidence/S2_phishing_page.png`, `docs/evidence/S2_first_click_no_alert.png`, `docs/evidence/S2_phishing_alert.png`, `docs/evidence/S2_dns_blocked.png`, `docs/evidence/S2_page_removed.png`, `docs/evidence/S2_recovery_page.png`.

## Scenario 3 — EICAR test file

Recorded run. On SMB-Endpoint-01, Priya’s account (`pnair`) downloaded the official 68-byte test file with PowerShell to `C:\Users\pnair\Downloads\worksheet.com`. Defender real-time protection was on.

The Defender threat log was not in the agent configuration during the first two downloads. Those files were quarantined on the PC and never reached Wazuh. The log was added, the agent began reading `Microsoft-Windows-Windows Defender/Operational` at 17:21:16, and the download was run again. That third run is the graded one.

| Event | Time | Evidence |
|-------|------|----------|
| Agent starts reading the Defender log | 17:21:16 | Agent log: analyzing `Microsoft-Windows-Windows Defender/Operational` |
| Detection alert | 17:21:52 | Rule 62123, level 12, agent SMB-Endpoint-01 |
| Quarantine alert | 17:22:08 | Rule 62124, level 3, agent SMB-Endpoint-01 |
| Protection history | 17:22 | Severe, Virus, status Quarantined, file `worksheet.com` |
| File gone from Downloads | 17:47 | `Get-Item` printed nothing |
| Quick scan finished | 17:47 | `Start-MpScan -ScanType QuickScan` returned to the prompt |

- Time to contain: 16 seconds (17:22:08 minus 17:21:52). Defender did this by itself.
- Rule 62123 is the detection: “Windows Defender: Antimalware platform detected Severe potentially unwanted software.” The path in that alert is `powershell.exe`, because PowerShell was the program that downloaded the file. Protection history names the file `C:\Users\pnair\Downloads\worksheet.com`. Same incident.
- Rule 62124 is the action Defender took. Rule 60642 is only a schedule check and does not count.
- Earlier local-only quarantines, both Severe: 17:05 and 17:13. Windows event 1116 at 17:13:05 and event 1117 at 17:13:23 and 17:05:54. Wazuh had no malware rule for either, because it was not reading that log yet.

- Eradication confirmed at 17:47. The file is no longer in Downloads, and a Defender quick scan finished with no new threat. No restore was needed. A snapshot restore would be the recovery path for a real infection.
- Time to recover: about 25 minutes from the detection at 17:21:52 to the clean scan at 17:47. Most of that was the gap before the check was run, not the scan itself.

Screenshots: `docs/evidence/S3_local_quarantine_miss.png`, `docs/evidence/S3_defender_quarantine.png`, `docs/evidence/S3_eicar_alert.png`, `docs/evidence/S3_scan_clean.png`.
