# Incident response policy

**Owner:** Maria Alvarez, Lab Director
**Enforced by:** Kevin Osei, IT and systems administrator
**Applies to:** Every BrightPath employee
**Status:** Adopted for the capstone on December 7, 2026

This policy and `docs/ir-playbook.md` use the same five steps. The playbook holds the tested times. This policy holds the rule.

## Purpose

Make sure a suspected incident has one reporter, one responder, and one decision maker, and that the work follows one sequence.

## Roles

| Role | Person | Job |
|------|--------|-----|
| Reporter | Whoever notices. Often Priya Nair at the front desk. | Tell Kevin. Do not investigate alone. |
| Responder | Kevin Osei | Detect, contain, eradicate, and recover. |
| Decision maker | Maria Alvarez | Decide whether parents are told, and what is said. |
| Saturday contact | Priya Nair, 10:00–14:00, 212-555-0103 | Call Kevin, then Maria. Marcus Johnson and Grace Mensah are also on site and are not the incident leads. |

Kevin’s shift is weekdays. A Saturday report still comes to him by phone.

## The five steps

1. **Detect.** Kevin treats a Wazuh alert, a Defender quarantine, or a staff report as the start. He writes down the time, the rule or the symptom, the person, and the device.
2. **Contain.** He stops the spread before a long investigation. The target is 15 minutes from the alert. For a stolen or guessed password, he disables the account. For a phishing name, he blocks the name. For malware Defender did not remove, he takes the device off the network. He writes down the time. All three lab containments were inside that 15 minutes: about 6 minutes, about 8 minutes, and 16 seconds.
3. **Eradicate.** He removes the cause: the attacker’s access, the fake page, the file, the unknown program. He checks for a new mailbox rule, a new SSH key, or a scheduled task. He writes down the time.
4. **Recover.** He confirms the person can do normal work and the attacker cannot. A real ransomware event uses the offline copy, and only after Kevin checks that the copy is clean. He writes down the time.
5. **Review.** Maria and Kevin record what was late, what the tool missed, and which policy sentence changes. A miss with a timestamp is kept. It is not hidden.

## Severity

- **High.** Restricted data may have been opened, ransomware is suspected, or an administrator account is involved. Maria is told immediately.
- **Medium.** One staff account or one device, contained the same day, no sign that student records were copied.
- **Low.** A blocked phishing click or a quarantined test file with no sign of spread. Kevin still logs it.

Parent communication belongs to Maria. Staff do not text parents about an incident on their own.

If private information is or may have been accessed, Maria notifies the affected people within 30 days of discovery, following New York General Business Law § 899-aa. That sentence is a class-project summary of the statute, not legal advice. The lab did not test a notification.

## What must be true before an incident

Kevin can sign in to the monitoring dashboard. Defender is on. The agent is reading both the Defender log and the Sysmon log. The lab’s first phishing click and its first two EICAR quarantines were invisible until those logs were connected. An alert source that is not connected does not count as detection.

## Testing

The three lab scenarios are the test of this policy. Results and times are in `docs/soc-evidence-log.md`. The playbook is updated when a later test disagrees with it.
