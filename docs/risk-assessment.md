# Risk assessment

BrightPath Tutoring, frozen December 7, 2026. Inventory and findings come from `docs/tutoring_lab_db.sql` queries Q2, Q4, and Q5, plus the three lab tests in `docs/soc-evidence-log.md`.

This is a starter assessment for a 13-person firm. Ratings use three levels.

- **High.** Likely, and the loss would include student records, a working account, or a week of the business.
- **Medium.** Real, and either less likely or limited to one device or one extra permission.
- **Low.** Worth fixing, and not the first week of work.

## Assets

Hardware is the 14 devices in the database, including the unassigned spare laptop BP-LT-014. Software and services are the seven systems in the company profile: Microsoft 365 email, shared files, student records, scheduling, billing, security logging, and the public website.

Kevin Osei owns the inventory. A new device or a new vendor system is added the week it arrives. Maria Alvarez approves anything that will hold Restricted data.

## Findings

| ID | Finding | Evidence | Rating | First control |
|----|---------|----------|--------|----------------|
| R1 | Ethan Brooks is Suspended and can still sign in. MFA is off. BP-DT-012 is unencrypted Windows 10. | Q2 and Q5. Lab: Hydra found `Spring2026` at 16:02. Rules 5763 and 40112. | High | Same-day removal of access. MFA on every account. |
| R2 | Marcus Johnson has MFA off, Write on Restricted student records, and unencrypted Windows 10 (BP-DT-008). | Q2 and Q4. Not exploited in the lab. | High | Turn MFA on. Remove Write. Encrypt or replace the PC. |
| R3 | Two assigned PCs run Windows 10 after its October 14, 2025 end of support. Both disks are unencrypted. | Device table: BP-DT-008 and BP-DT-012. | High | Replace or upgrade. Turn on device encryption. |
| R4 | A known phishing name was caught only because it was already on a list. The first browser click did not alert. | Rule 100100 at 18:46:07. Miss before 18:39. | High | Staff report mail before clicking. DNS filtering. Sysmon and Defender logs connected. |
| R5 | A test file was quarantined on the PC at 17:05 and 17:13 and did not appear in Wazuh until the Defender log was connected. | Rules 62123 and 62124 at 17:21. | High | Defender stays on. The monitoring agent reads the Defender log. |
| R6 | Omar Haddad, a tutor, can read the security logs. | Q4. | Medium | Remove that Read grant. Only Kevin administers logging. |
| R7 | The lab network is one flat subnet. A compromised PC can reach the server. | Lab design, 10.0.10.0/24. | Medium | In production, keep parent Wi-Fi off the staff network. |
| R8 | Backups have no recorded restore test. | Assumed from the company profile. Not run in the lab. | High | Weekly offline or immutable copy. Quarterly restore test. |
| R9 | The website and booking tool have a vendor, and nobody was tracking patches. | Company profile. Not run in the lab. | Medium | Kevin asks the vendor and writes down the answer. |

R1 is the finding the lab proved. A suspended account with a weak password and no MFA was enough for a remote login. Locking the account took about six minutes after an eight-second alert. The tool was fast. The person was the delay.

## What to do first

Week one, Kevin:

1. Disable Ethan Brooks’s access the same day, on every system, and keep the account disabled.
2. Turn MFA on for Marcus Johnson and Ethan Brooks.
3. Remove Marcus’s Write on student records, and remove Omar’s Read on the security logs.
4. Confirm Microsoft Defender real-time protection is on for every Windows device, including the two Windows 10 PCs until they are replaced.

This month:

5. Replace or upgrade BP-DT-008 and BP-DT-012, and encrypt the disks.
6. Start the weekly offline copy and put the first restore test on Maria’s calendar.
7. Teach the Saturday roster, Priya, Marcus, and Grace, how to report a suspicious email without clicking it.

## CIS Controls IG1

These are Implementation Group 1 safeguards from CIS Controls v8.1. They are the small-business set, not the full control list.

| Finding | CIS IG1 safeguard | How BrightPath meets it |
|---------|-------------------|-------------------------|
| R1, R2 | 5.2 Unique passwords. 5.3 Disable dormant accounts. 6.2 Access revoking process. 6.3 MFA for externally exposed applications. | One account per person. Suspended people lose access the same day. MFA is on for every active account. |
| R2, R6 | 3.3 Configure data access control lists. 5.4 Restrict administrator privileges. 6.1 Access granting process. | Tutors do not get Write on Restricted data or access to the logs. Kevin is the only day-to-day administrator. |
| R3 | 1.1 Asset inventory. 3.6 Encrypt data on end-user devices. | The device table is the inventory. Unencrypted Windows 10 devices are replaced. |
| R4 | 9.2 DNS filtering. 14.2 Train the workforce to recognize social engineering. 8.2 Collect audit logs. | The lab list is the model. Staff report the email before the click. |
| R5 | 10.1 Deploy and maintain anti-malware. 10.2 Automatic signature updates. 8.2 Collect audit logs. | Defender stays on and updating. Wazuh reads the Defender log, or the quarantine never reaches Kevin. |
| R7 | 1.1 Asset inventory. | The flat lab network is recorded as a finding. Parent traffic does not share the staff network. |
| R8 | 17.1 Designate incident personnel. | The backup test is part of recovery, owned by Kevin and checked by Maria. |
| R9 | 2.1 Software inventory. | The website is a named asset with Kevin as the owner. |
| All | 17.1 Designate personnel. 17.2 Keep contact information. 17.3 Maintain a reporting process. | Maria decides. Kevin responds. Priya reports. Saturday numbers are in the playbook. |

## Residual risk after the lab

The research paper scores risks as likelihood times impact. These residual scores assume the written controls are adopted. They do not mean Microsoft 365 has already been changed.

| Paper risk | Before | After the tested controls | Why it moved, or did not |
|------------|--------|---------------------------|--------------------------|
| R1 Ransomware | 4 × 5 = 20 Critical | 3 × 5 = 15 Critical | Defender quarantined the test file in 16 seconds and Wazuh saw it. The offline restore was not tested, so the impact stays 5. |
| R4 Backups | 4 × 4 = 16 Critical | 4 × 4 = 16 Critical | No restore was run. |
| R2 Accounts | 3 × 4 = 12 High | 2 × 4 = 8 Moderate | Rule 5763 fired in 8 seconds. The account was locked in about 6 minutes, inside the 15-minute target. |
| R3 Broad access | 3 × 4 = 12 High | 2 × 4 = 8 Moderate | The extra grants are named and the policy removes them. The lab did not click through Microsoft 365 to delete them. |
| R5 Unpatched software | 4 × 3 = 12 High | 4 × 3 = 12 High | The Windows 10 PCs remain. The 14-day patch rule was not timed. |
| R6 Third parties | 3 × 4 = 12 High | 3 × 4 = 12 High | No vendor review was performed. |

The paper’s sample alert rules are not the rules that fired. Use 5763 and 40112 for password guessing, 100100 for a listed phishing name, and 62123 for malware. A new-country sign-in and a mass-rename rule were not built.
