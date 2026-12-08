# Final report

BrightPath Tutoring starter cybersecurity program. December 7, 2026.

**Team:** Daniela, Deandra, Sabina, Zainab.

**Question.** What does a usable cybersecurity program look like for a fictional 13-person tutoring center with no security staff and no security operations center?

**Answer.** Write down who owns access, data, and incidents. Fix the accounts the database already shows are dangerous. Watch three things with a free log server: guessed passwords, a known phishing name, and malware on a PC. The lab showed that the tools can alert in seconds, and that a person, a missing log source, or a missing indicator list is what makes the alert late or invisible.

## The company

The frozen profile is `docs/company-profile.md`, taken from `docs/tutoring_lab_db.sql` on December 7, 2026. BrightPath has one New York site, 13 people, and Microsoft 365. Kevin Osei is the only IT administrator. Maria Alvarez is the director and the decision maker. Card numbers stay with a payment vendor. The monitoring lab is a separate virtual network. It is not the center’s real tenant.

The earlier profile listed an operations lead, a site supervisor, and a bookkeeper. Those roles are not in the database and are not used.

## Risks and policies

The assessment is `docs/risk-assessment.md`. The highest risks are Ethan Brooks’s still-active suspended account, Marcus Johnson’s missing MFA and Write access to student records, two unencrypted Windows 10 PCs, an untested backup, and monitoring that stays blind when a log source is not connected.

The four policies are short on purpose.

| Policy | File | Lab sentence |
|--------|------|----------------|
| Acceptable use | `docs/policies/acceptable-use.md` | Report a suspicious message before clicking. Leave Defender on. |
| Access control | `docs/policies/access-control.md` | Disable a suspended person’s accounts the same day. |
| Data handling | `docs/policies/data-handling.md` | Tutors do not get Write on Restricted records. Keep an offline copy. |
| Incident response | `docs/policies/incident-response.md` | Detect, Contain, Eradicate, Recover, Review. |

The playbook, `docs/ir-playbook.md`, uses those same five steps and the lab times. Steps the lab could not perform are marked, not implied.

## What the lab showed

The lab was frozen before the graded tests with a sudo alert on SMB-Server-01 at December 7, 2026, 00:26:35, rule 5403. Full times are in `docs/soc-evidence-log.md`.

| Test | Detected | Time to detect | Time to contain | Miss that we kept |
|------|----------|----------------|-----------------|-------------------|
| Brute force, rules 5763 and 40112 | Yes | 8 seconds | about 6 minutes | A six-password run at 15:51 did not raise rule 5763. |
| Phishing, rule 100100 | Yes, on the second attempt | 10 seconds | about 8 minutes | The first click, before 18:39, never reached Wazuh. |
| EICAR, rules 62123 and 62124 | Yes, on the third attempt | under a minute | 16 seconds | Quarantines at 17:05 and 17:13 stayed on the PC. |

The pattern is the same in all three. Once the right log was connected, detection was seconds. Containment of the password took minutes because a person had to lock the account. Containment of the test file took 16 seconds because Defender did it alone. The phishing name was blocked in about eight minutes by changing one DNS record to `0.0.0.0`.

Recovery was confirmed for each test: the administrator could still work, Wikipedia loaded after the phishing block, and the test file was gone after a quick scan. No backup restore was required. A quarterly restore remains a policy requirement and was not performed in the lab.

## NIST Cybersecurity Framework 2.0

The map uses CSF 2.0 subcategory identifiers. CIS IG1 safeguards for the same findings are in the risk assessment.

| What BrightPath did | NIST CSF 2.0 |
|---------------------|--------------|
| Database roster, devices, and systems | ID.AM-01 hardware inventory. ID.AM-02 software and services inventory. |
| Classifications and who may see Restricted data | ID.AM-05 assets prioritized by classification. PR.AA-05 access permissions defined and reviewed. |
| Policies for access, data, use, and incidents | GV.PO-01 cybersecurity policy established. GV.RR-02 roles and responsibilities established. |
| Unique accounts, same-day removal, MFA | PR.AA-01 identities and credentials managed. PR.AA-03 users authenticated. |
| Report-before-click expectation | PR.AT-01 personnel trained for general cybersecurity tasks. |
| Wazuh, Sysmon, and Defender logs | DE.CM-01 networks monitored. DE.CM-09 computing hardware and software monitored. |
| Rules 5763, 40112, 100100, and 62123 | DE.AE-02 potentially adverse events analyzed. DE.AE-08 an incident declared when the criteria are met. |
| Lock the account, block the name, quarantine the file | RS.MA-01 incident plan executed. RS.MI-01 incidents contained. |
| Remove the page, clear the browser, confirm the file is gone | RS.MI-02 incidents eradicated. |
| Wikipedia loaded, administrator access still worked, scan was clean | RC.RP-01 recovery portion of the plan executed. RC.RP-05 normal operation confirmed. |

Govern and Identify are the profile, the database, and the policies. Protect is MFA, least privilege, Defender, and the backup rule. Detect is the lab. Respond and Recover are the playbook times.

## Two cases, and what BrightPath copies

Marks & Spencer (April 2025) was helped by a rehearsed response. A help-desk password reset became the way in. The company was badly hurt and survived. The lesson for Maria is that the five steps have to be practiced, and that a password reset is itself an incident step with a named owner. In this program, Priya does not reset passwords. Kevin does, and Maria decides what parents hear.

KNP Logistics, also reported as Knights of Old (June 2023), lost the business after a guessed password, no MFA, and backups the ransomware could encrypt. About 700 jobs ended. Ethan Brooks is that pattern at tutoring-center scale: Suspended, MFA off, weak password, access still granted. The lab logged in with that pattern. The weekly offline copy is the control KNP did not have. It is required in the data-handling policy and was not restored during the lab, so the report does not claim it was tested.

Presentation 2 uses the Verizon 2026 DBIR, not the 2025 SMB percentages. Those 2026 figures stay on the slides: exploited vulnerabilities 31%, credential abuse somewhere in the chain 39%, human element 62%, third party 48%, median patch time 43 days. This report does not mix the two editions. BrightPath’s first month is still accounts, MFA, Defender, and one backup that has been restored once. The restore has not been done, so that item stays open.

## What to do first

1. Disable Ethan Brooks everywhere, the same day, and leave the account disabled.
2. Turn MFA on for Marcus Johnson. Remove his Write on student records. Remove Omar Haddad’s Read on the logs.
3. Keep Defender on, and keep the Wazuh agent reading both the Defender log and the Sysmon log.
4. Replace or encrypt BP-DT-008 and BP-DT-012.
5. Take the first weekly offline copy and schedule the first restore test.

## Limits

The lab is not Microsoft 365. It did not send a real phishing email, did not steal a session, and did not restore a backup. Parent notification was not practiced with real parents. No student, parent, or card data was used. Screenshot files named in the evidence log still need to be placed in `docs/evidence/` from the lab session before the slides are submitted. A result in the log without its screenshot should be recaptured or marked missing.

The full slide-by-slide replacement text is in `docs/slide-updates.md`. Sections 6 and 7 of `docs/teammate-drafts/research-paper-draft.pdf` are the blank lab and residual-risk sections. Fill them from the evidence log, the playbook, and the residual-risk table. Leave the four policy texts and the Verizon 2026 figures as the teammate wrote them.

## What to change on the slides

Replace the sample SOC alert. The slide that shows rule 5712, user `j.rivera`, and 42 seconds is an illustration. The recorded alert is rule **5763**, level 10, user **ebrooks**, detected in **8 seconds**, contained in about **6 minutes**, on December 7, 2026.

Use this results table on the results slide.

| Scenario | Detected | Time to detect | Time to contain |
|----------|----------|----------------|-----------------|
| Brute force | Yes | 8 seconds | 6 minutes |
| Phishing | Yes, second attempt | 10 seconds | 8 minutes |
| EICAR test file | Yes, third attempt | under 1 minute | 16 seconds |

Say the misses out loud. The short password list did not raise the brute-force rule. The first phishing click and the first two quarantines never reached the dashboard because the log source was not connected. That is the point of the program: a tool that is not wired up does not protect the center.
