# Cybersecurity Policy for a Small Business

Capstone project: design and demonstrate a starter cybersecurity program for a fictional 13-person tutoring center that has no security staff and no security operations center (SOC).

The program is “good enough” for a firm this size. It is not an enterprise security department. It tells the business what to do first, writes that down in short policies, and shows that a free monitoring stack can detect practice incidents.

**Team:** Daniela · Deandra · Sabina · Zainab

**Status:** Lab tests recorded on December 7, 2026. Screenshots are in `docs/evidence/`. The research paper and Presentation 2 draft still need the lab results pasted in. The exact slide replacements are in `docs/slide-updates.md`.

## What we are building

| # | Deliverable | What “done” looks like |
|---|-------------|------------------------|
| 1 | Risk assessment | Asset inventory, threats, and ratings mapped to CIS Controls Implementation Group 1 |
| 2 | Policy package | Four short policies: acceptable use, access control, data handling, incident response |
| 3 | SOC lab | Isolated VirtualBox network with pfSense and Wazuh, alerts firing |
| 4 | Attack simulation log | Three planned scenarios with detection times and screenshots |
| 5 | Incident response playbook | Tested against the lab records. Must agree with the incident response policy |
| 6 | Final report | The chain above, mapped to NIST Cybersecurity Framework 2.0 |

Risk ratings decide which policies and alerts come first. The lab is frozen (a timestamped alert screenshot) before any simulation is treated as evidence. If a result has no timestamp or screenshot, it did not happen.

## In scope and out of scope

**In:** security policies, risk management, SOC monitoring, and incident response for one fictional company.

**Out:** physical security, a PCI or HIPAA compliance project, and any real student, parent, or payment data. Payment card numbers are not stored in this project. The business is assumed to take cards through a vendor, and we only protect the records the center itself holds (invoices, contact details, payment status).

## Repository layout

```
docs/company-profile.md       fictional firm, frozen December 7, 2026
docs/tutoring_lab_db.sql      staff, devices, systems, and access (MySQL)
docs/soc-lab-plan.md          step-by-step SOC lab build and the three scenarios
docs/soc-evidence-log.md      recorded times for the three tests
docs/risk-assessment.md       findings mapped to CIS Controls IG1
docs/ir-playbook.md           Detect, Contain, Eradicate, Recover, Review
docs/final-report.md          the chain above, mapped to NIST CSF 2.0
docs/slide-updates.md         notes on what changed from the draft slides
docs/Presentation_2_Updated.pptx
docs/BrightPath_Research_Paper.docx
docs/policies/                acceptable use, access control, data handling, incident response
docs/evidence/                lab screenshots for the three tests
docs/teammate-drafts/         research paper, blueprint, and Presentation 2 draft
```

Virtual machine disks and installer images stay off GitHub. See `.gitignore`.

## How we use git

`main` is the shared branch. The GitHub remote is `https://github.com/sabinova/Capstone-Cyberpolicies.git`.

1. Pull before you start: `git pull`.
2. Do your work on a short-lived branch, for example `sabina/company-profile`.
3. Commit in small pieces with a sentence that says why the change exists.
4. Open a pull request so another teammate can read it before it lands on `main`.
5. Do not commit VM disks, ISOs, passwords, or `.env` files.

Suggested first branch names:

- `deandra/scenario` — company story and scope
- `zainab/cases` — case studies and threat notes
- `sabina/lab` — network diagram, Wazuh notes, simulation log
- `daniela/report` — report outline and NIST mapping

## Frameworks

- **CIS Controls Implementation Group 1** — the short list of what to do first.
- **NIST Cybersecurity Framework 2.0** — how the deliverables roll up in the final report.

## Sources already cited in the presentation

- Verizon Business (2025). *Data Breach Investigations Report*, SMB snapshot.
- IBM (2025). *Cost of a Data Breach*.
- Reuters, The Guardian, and BBC Panorama (2025) on Marks & Spencer.
- The Record (October 2023) on KNP Logistics / Knights of Old.
- UK NCSC advisory on critical PHP issues (October 2026).
