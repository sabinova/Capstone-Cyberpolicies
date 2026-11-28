# Company profile (working draft)

**Status:** Not frozen. Items in brackets are decisions the team still has to make. Everything else is taken from the capstone presentation or proposed so the policies have something specific to attach to.

**Working name:** BrightPath Tutoring
**Replace with:** [final fictional name]
**One-line description:** A single-site tutoring center with 13 people, cloud email, shared files, and records about students, parents, and staff.

This company is fictional. The project uses no real student, parent, or payment data.

## Why this firm

Small businesses use the same kind of internet services as large ones: cloud email, shared files, and customer records. Most of them have no security staff and no one watching the logs. Verizon’s 2025 Data Breach Investigations Report found ransomware in 88% of breaches at small and medium businesses, compared with 39% at large organizations. Smaller firms are also less likely to have backups they can actually restore.

The capstone question is: what does a usable cybersecurity program look like for a 13-person firm that cannot hire a SOC?

## Who they are

BrightPath is a local after-school and weekend tutoring center. It has one site, a limited IT budget, and no dedicated IT or security hire. The director and the operations lead share whatever technology work gets done. There is no security operations center.

**Proposed headcount (13).** Confirm or edit before the profile is frozen.

| Role | Count | What they need to open |
|------|------:|------------------------|
| Director | 1 | Email, shared files, booking admin, staff records |
| Operations lead | 1 | Schedules, parent accounts, billing status |
| Front desk | 1 | Check-in, contact details, daily schedule |
| Site supervisor | 1 | Tutor oversight and student progress for the site |
| Tutors | 8 | Only the students assigned to them, plus session notes |
| Bookkeeper (part-time) | 1 | Invoices and payment status, not full student files |

Tutors are a mix of part-time staff. Several people may use a personal laptop as well as a center computer. That matters for the acceptable use and access control policies.

**Proposed scale, so the risk write-up has a size:** about 180 active students, mostly minors, with a parent or guardian as the paying contact. Treat this number as an assumption until the team agrees.

**City and hours:** [city] · [days and hours]. One physical site. No second campus, no franchise.

## What is at stake

The center holds personal data, financial-adjacent records, and information about minors.

| Data | Examples | Who should see it |
|------|----------|-------------------|
| Student profiles | Name, grade, subjects, learning notes | Director, supervisor, assigned tutor |
| Parent and guardian records | Name, phone, email, pickup permissions | Front desk, operations, director |
| Schedules | Who meets whom, and when | Front desk, assigned tutor, operations |
| Payment records | Invoices, amount due, paid or unpaid | Bookkeeper, operations, director |
| Staff records | Contact info, role, pay-related files | Director and bookkeeper only |

Card numbers, bank account numbers, and government ID numbers are **not** stored on center systems. Cards are taken by a payment vendor. The center keeps the invoice and the payment status. This project does not attempt PCI or HIPAA compliance. Physical security of the building is also out of scope.

A website and a booking tool are part of the business. The October 2026 PHP advisories are a useful illustration: a 13-person firm is unlikely to read vulnerability alerts, and its booking site may be PHP run by a vendor. The matching control is an asset inventory, a “patch it or ask the vendor” rule, and one trusted alert source. It is not a custom web-application project.

## Systems the policies will name

Pick one stack and keep it. Policies that say “Microsoft 365 or Google” are harder to grade and harder to follow.

**Proposed production stack (the fictional business):**

- Email and identity: Microsoft 365. One account per person. No shared logins.
- Shared files: OneDrive and one SharePoint document library, not a personal USB drive and not a public link by default.
- Scheduling and student records: a vendor-hosted booking and student-information tool.
- Payments: a vendor checkout. The center does not store card data.
- Website: vendor-hosted, treated as an asset the director must inventory and patch by asking the vendor.
- Backups: the cloud vendors’ retention is not a backup plan. The profile should later name one offline or immutable copy of the files the center cannot afford to lose. This is the lesson from the KNP Logistics failure in the presentation: insurance on paper did not replace multi-factor authentication and a backup that ransomware could not encrypt.

**Lab stack (separate from the business above):**

The SOC lab is a demonstration on an isolated virtual network. It is not the center’s real Microsoft 365 tenant. Tools: VirtualBox, pfSense, Wazuh (free, open source), and the EICAR test file. No live malware. Addresses, host names, and build steps are in `docs/soc-lab-plan.md`.

## Habits the program has to change

These are the starting problems, written so the risk assessment can rate them. They are not findings from a real assessment.

1. There is no written rule for passwords, multi-factor authentication, or who may be an administrator.
2. No one reviews logs. A guessed password or a phishing login would not be noticed the day it happened.
3. Backups have not been restored in a test. A ransomware event could take the only copy of student records.
4. Staff use email and shared links with parents every day. Phishing is a normal work hazard, not a rare one.
5. The website and booking tool have no owner and no patch routine.
6. If something goes wrong, there is no agreed sequence of who to call, what to disconnect, and what to tell parents.

## Decisions to freeze

Copy this list into the team chat and replace each bracket before the risk assessment starts.

1. Company name: BrightPath Tutoring, or [other name].
2. City and operating hours: [ ].
3. Headcount table above: keep, or change the mix.
4. Active students: about 180, or [ ].
5. Cloud suite: Microsoft 365 (proposed) or Google Workspace.
6. Booking tool name: [vendor name, can be fictional].
7. Payment vendor: [name]. Confirm the center does not store card numbers.
8. Backup target: [what is copied, where, and how often].
9. Account that acts as the only global administrator: the director, with a second break-glass account stored offline.

When those nine lines are filled in, change the status at the top of this file from “Not frozen” to “Frozen on [date]” and stop editing the profile unless the whole team agrees. Later policies should cite this file instead of inventing a second version of the company.
