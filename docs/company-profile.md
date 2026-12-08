# Company profile

**Status:** Frozen on December 7, 2026. The roster, systems, and access findings come from `docs/tutoring_lab_db.sql`. Later policies cite this file.

**Name:** BrightPath Tutoring
**One-line description:** A single-site tutoring center in New York with 13 people, cloud email, shared files, and records about students and staff.

This company is fictional. The project uses no real student, parent, or payment data. Phone numbers are 212-555-01xx. Email addresses use `brightpath-tutoring.example`.

## Why this firm

Small businesses use the same kind of internet services as large ones: cloud email, shared files, and customer records. Most of them have no security staff and no one watching the logs. Verizon’s 2025 Data Breach Investigations Report found ransomware in 88% of breaches at small and medium businesses, compared with 39% at large organizations.

The capstone question is: what does a usable cybersecurity program look like for a 13-person firm that cannot hire a security operations center?

## Who they are

BrightPath is a local after-school and weekend tutoring center. It has one site. Kevin Osei is the only IT administrator. There is no security hire and no security operations center.

The database is the roster. It replaces the earlier draft that listed an operations lead, a site supervisor, and a bookkeeper.

| Employee | Role | Access | Account | MFA |
|----------|------|--------|---------|-----|
| Maria Alvarez | Lab Director | Admin | Active | On |
| Kevin Osei | IT and systems administrator | Admin | Active | On |
| Priya Nair | Front desk coordinator | Staff | Active | On |
| Daniel Kim | Lead math tutor | Staff | Active | On |
| Aisha Bello | Lead STEM and CS tutor | Staff | Active | On |
| Thomas Reyes | Writing center lead | Staff | Active | On |
| Sofia Chen | Math tutor | Tutor | Active | On |
| Marcus Johnson | Math tutor | Tutor | Active | Off |
| Lena Petrova | Statistics tutor | Tutor | Active | On |
| Omar Haddad | CS tutor | Tutor | Active | On |
| Grace Mensah | Science tutor | Tutor | Active | On |
| Ethan Brooks | Writing tutor | Tutor | Suspended | Off |
| Nadia Rahman | ESL and writing tutor | Tutor | Active | On |

Everyone reports to Maria except the tutors, who report to their lead. Kevin reports to Maria. Kevin is the only day-to-day administrator of email, files, the website, and the security logs. Maria keeps a sealed break-glass administrator password offline.

**Hours, from the database schedule.** Staff cover about 8:00 to 20:00 on weekdays. Saturday hours are 10:00 to 14:00. Saturday contacts are Priya Nair, Marcus Johnson, and Grace Mensah. Kevin is not on the Saturday roster, so a weekend incident starts with Priya calling Kevin, then Maria.

**Scale.** The database has no student table. The risk write-up uses a planning assumption of about 180 active students, mostly minors, with a parent or guardian as the paying contact.

## What is at stake

| System | Classification | What it holds |
|--------|----------------|---------------|
| Cloud email (Microsoft 365) | Internal | Staff email and calendars |
| Shared files | Internal | Lesson plans, worksheets, policies |
| Student records | Restricted | Contact details, session notes, progress |
| Scheduling and booking | Confidential | Bookings and tutor availability |
| Billing and payroll | Restricted | Invoices, payment status, payroll |
| Security logging | Restricted | Alerts from the monitoring lab |
| Public website | Public | Marketing pages |

Card numbers are not stored. Cards are taken by a vendor checkout. The center keeps the invoice and whether it was paid. This project does not attempt PCI or HIPAA compliance. Physical security of the building is out of scope.

## Systems

**Production, the fictional business.**

- Email and identity: Microsoft 365. One account per person. No shared logins.
- Shared files: OneDrive and one SharePoint library. Public links are off unless Maria or Kevin turns one on for a named file.
- Scheduling and student records: a vendor-hosted booking tool.
- Payments: a vendor checkout.
- Website: vendor-hosted. Kevin is the owner. Patching means asking the vendor and recording the answer.
- Backups: once a week, Kevin copies student records and shared files to an offline or immutable store. Once a quarter, Maria and Kevin restore a file from that copy and write down that it worked. Vendor retention is not this backup.

**Agreed with the December 7 research paper and slides.** Payroll is ADP. Approved file storage is OneDrive. Google Drive and Dropbox are not used for business files. Maria Alvarez is the Security Program Manager. Kevin Osei is the IT responder. The policy targets are a 15-minute containment, a 14-day fix for known exploited vulnerabilities, and a restore test every three months. New York General Business Law § 899-aa is cited only in the incident policy, as a class-project summary, not legal advice. Presentation 2 uses the Verizon 2026 DBIR. Those figures are not mixed with the 2025 SMB percentages from the December 1 blueprint.

**Lab, separate from the business.**

The SOC lab is an isolated VirtualBox network. It is not the center’s Microsoft 365 tenant. The build and the three recorded tests are in `docs/soc-lab-plan.md` and `docs/soc-evidence-log.md`.

## Starting problems

These come from the database queries and from the lab. Ratings are in `docs/risk-assessment.md`.

1. Ethan Brooks is Suspended and still has access to email, files, student records, and scheduling. Multi-factor authentication is off. His desktop, BP-DT-012, is unencrypted Windows 10. The lab guessed his password.
2. Marcus Johnson has multi-factor authentication off, an unencrypted Windows 10 desktop (BP-DT-008), and Write on student records.
3. Omar Haddad, a tutor, can read the security logs.
4. Two assigned desktops still run Windows 10. Support for Windows 10 ended on October 14, 2025.
5. Nobody was watching logs before this project. The lab showed that a guessed password, a known phishing name, and a test file can be seen within seconds once logging is actually connected.
6. There was no written sequence for who to call, what to disable, and what to tell parents. The playbook is that sequence.
