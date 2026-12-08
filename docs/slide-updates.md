# Presentation 2 — updated files

The teammate draft is still in `docs/teammate-drafts/`. The finished files are:

- `docs/Presentation_2_Updated.pptx` — 16 slides, with the measured rules, the 15-minute results, and the three alert screenshots.
- `docs/BrightPath_Research_Paper.docx` — the research paper with the four policies, section 6 filled from the lab, and section 7 residual risk.

Copies are also on the Desktop in `Capstone Project Cyber`. The original PowerPoint source was not on this PC, only the PDF, so the new deck is a clean rebuild of the same story rather than an edit inside the teammate’s designed file.

The notes below are what changed from that draft.

Speaker for the lab slides: Sabina.

## Slide 1 — status line

Replace:

`wazuh: build in progress. results: next presentation`

With:

`wazuh: three tests recorded on Dec 7. all three contained inside 15 minutes`

## Slide 8 — alert rules

Replace the four planned lines with the rules that actually fired.

| Level | What Wazuh showed | Risk |
|-------|-------------------|------|
| 10 | Rule 5763, SSH brute force, 8 seconds | R2 |
| 12 | Rule 40112, failures followed by a success | R2 |
| 12 | Rule 100100, known phishing domain, 10 seconds | R2 |
| 12 | Rule 62123, Defender malware detection, 16 seconds to quarantine | R1, R5 |

Delete the “new country” rule and the “mass file renames” rule from this slide. They were not built and were not tested. Say that out loud if someone asks.

## Slide 12 — 15:00

Keep the 15-minute containment target. Add one line under it:

`Lab: 6 min, 8 min, and 16 sec. All three met the target.`

## Slide 13 — replace the sample alert

Delete rule 5712, user `j.rivera`, 12 fails in 60 seconds, and the 42-second example.

Put this on the slide:

```text
Rule: 5763 (level 10) -> sshd: brute force
Agent: SMB-Server-01
User: ebrooks
Attack: 16:02:47 · Alert: 16:02:55
TIME TO DETECT: 8 seconds
Then rule 40112 (level 12): failures followed by a success
Playbook -> CONTAIN: account locked at 16:09 (about 6 minutes)
```

Results table for the same slide:

| Test | Detected | Detect | Contain |
|------|----------|--------|---------|
| Brute force | Yes | 8 sec | 6 min |
| Phishing | Yes, 2nd try | 10 sec | 8 min |
| EICAR file | Yes, 3rd try | under 1 min | 16 sec |

One sentence for the misses: the short password list, the first phishing click, and the 5:05 and 5:13 quarantines did not reach the dashboard until the right log was connected.

Screenshots to drop on this slide, from `docs/evidence/`:

- `S1_bruteforce_alert.png`
- `S2_phishing_alert.png`
- `S3_eicar_alert.png`

## Slide 14

Replace “The lab will prove each row” with “The lab proved the Detect row. Containment met the 15-minute target. Backup restore is still untested, so Recover is not yet proved.”

## Slide 15 — what’s next

Replace the four “what’s next” lines with:

- Lab finished December 7. Evidence is in the repo.
- Playbook written from the measured times.
- Residual risk: ransomware and backups stay Critical. Account risk drops to Moderate only after MFA and the extra permissions are actually removed.
- Still open: quarterly restore test, Windows 10 replacement, vendor review.

## Research paper, sections 6 and 7

`docs/teammate-drafts/research-paper-draft.pdf` leaves section 6 blank and section 7 waiting on the lab. Paste `docs/soc-evidence-log.md`, `docs/ir-playbook.md`, and the residual-risk table in `docs/risk-assessment.md` into those sections. Do not change the Verizon 2026 figures or the four policy texts already in that paper.
