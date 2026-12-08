# Access control policy

**Owner:** Maria Alvarez, Lab Director
**Enforced by:** Kevin Osei, IT and systems administrator
**Applies to:** Every BrightPath account and every system in `docs/company-profile.md`
**Status:** Adopted for the capstone on December 7, 2026

## Purpose

Give each person only the access their job needs, and take it away when the job changes.

## Rules

1. One person, one account. No shared logins. The front desk does not use a tutor’s password.
2. Maria approves new access. Kevin creates it. Tutors receive email, read-only shared files, read-only scheduling, and read-only student records for their own work. Tutors do not receive Write or Admin on Restricted systems, and they do not receive access to security logs.
3. Multi-factor authentication is on for every account before the person is given access. An account with MFA off is not left active.
4. Kevin is the only day-to-day administrator. Maria holds the break-glass administrator password offline and uses it only when Kevin is unavailable.
5. Kevin disables every account of a departing or suspended person on the same day the status changes. Disabling includes email, files, student records, scheduling, billing, and the website. A Suspended status with live access is a failure of this rule.
6. Passwords are unique to BrightPath. A password that appears in a short common-password list is not acceptable. The lab password `Spring2026` is an example of one that failed this test.
7. Kevin reviews who can reach Restricted data once a quarter. Maria reads that review.

## What the lab changed

Ethan Brooks was already Suspended in the database and could still be logged into. Hydra reached the account at 16:02:47. Wazuh raised rule 5763 at 16:02:55 and rule 40112 at 16:02:57. Kevin’s lab action at 16:09:00 was `sudo usermod -L -e 1 ebrooks`. The account stays locked.

That is the same-day removal this policy requires. The six-minute gap is the time a person needs. The alert itself took eight seconds.

Marcus Johnson’s Write on student records, and Omar Haddad’s Read on the security logs, are removed under rule 2. Those two grants were not replayed in the lab. They are database findings Q4.

## Exceptions

Only Maria can approve administrator access for anyone other than Kevin. She writes down the reason and the end date.
