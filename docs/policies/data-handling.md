# Data handling policy

**Owner:** Maria Alvarez, Lab Director
**Enforced by:** Kevin Osei, IT and systems administrator
**Applies to:** Every BrightPath system listed in `docs/company-profile.md`
**Status:** Adopted for the capstone on December 7, 2026

## Purpose

Say who may see student, parent, and billing records, and how those records are stored.

## Classifications

| Classification | Examples | Who may see them |
|----------------|----------|------------------|
| Public | Website pages | Anyone |
| Internal | Email, lesson plans, policies | Staff, as their job requires |
| Confidential | Schedules and bookings | Front desk, leads, assigned tutors, Maria, Kevin |
| Restricted | Student records, billing, payroll, security logs | Named people only. See below. |

## Rules

1. Student records are Restricted. Leads may write session notes. Tutors may read the records their job needs. A tutor does not receive Write on the whole student-records system. Marcus Johnson’s Write grant is removed.
2. Billing and payroll are Restricted. Maria has Admin. Priya may read billing status at the front desk. Tutors do not receive billing access.
3. Security logs are Restricted. Kevin is the only administrator. Omar Haddad’s Read grant is removed. Tutors are not given log access.
4. Card numbers, bank account numbers, and government ID numbers are not stored. The payment vendor holds the card. BrightPath keeps the invoice and the paid or unpaid status.
5. Staff do not email a full student file to a personal account, and they do not put Restricted files on a personal USB drive. A file shared with a parent is the one file that parent needs, not a folder of other students.
6. Every center device uses disk encryption. BP-DT-008 and BP-DT-012 are unencrypted and are replaced or encrypted before they hold Restricted data again.
7. Kevin copies student records and shared files to an offline or immutable store every week. Once a quarter, he and Maria restore one file and record the date. A cloud vendor’s recycle bin is not this copy.
8. The public website and the booking tool are vendor systems. Kevin keeps them on the asset list and asks the vendor to confirm patches. He writes down the date and the answer.

## What the lab changed

The lab did not hold real student data. It showed the path a stolen password and a malicious file would take into a machine that does hold those records. Device encryption and the weekly copy are the controls that limit that loss. Neither restore test was run inside the virtual lab. Both are required here anyway.

## Exceptions

Maria can approve a written, time-limited share of one Restricted file. Kevin records who received it and when it expires.
