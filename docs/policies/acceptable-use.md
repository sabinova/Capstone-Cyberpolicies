# Acceptable use policy

**Owner:** Maria Alvarez, Lab Director
**Enforced by:** Kevin Osei, IT and systems administrator
**Applies to:** Every BrightPath employee and every center device in `docs/company-profile.md`
**Status:** Adopted for the capstone on December 7, 2026

## Purpose

Say what staff may do with BrightPath email, files, and computers, and what they do when a message looks wrong.

## Rules

1. Center email and center files are for BrightPath work. Personal shopping, personal file sharing, and personal software installs wait until the person is off the center device.
2. Staff report a suspicious email or text to Kevin before clicking a link or opening an attachment. Priya Nair is the person most likely to receive a parent or billing message. She reports it even if the message uses BrightPath’s name.
3. A billing or password page is opened only from a bookmark or an address Maria or Kevin has already approved. Staff do not sign in from a link in an email.
4. Microsoft Defender stays on, with real-time protection and automatic updates, on every Windows device. Staff do not turn it off to open a file.
5. Staff do not download unknown programs, browser extensions, or “worksheet” attachments that Kevin has not approved.
6. Passwords are not shared, not written on a note at the front desk, and not reused from a personal account. Multi-factor authentication stays on.
7. A lost or stolen device is reported to Kevin the same day. Saturday reports go to Priya, who calls Kevin.

## What the lab changed

The phishing test loaded a fake BrightPath billing page. Wazuh raised rule 100100 only after the name was already on an indicator list, and only after the click was visible to Sysmon. Rule text that matches the test: staff report the message to Kevin before they click.

The EICAR test was quarantined in seconds once Defender was on. The same file was invisible to Wazuh until the Defender log was connected. Rule text that matches the test: Defender stays on, and Kevin confirms the monitoring agent is reading that log.

## Exceptions

Maria can approve a one-time exception in writing. Kevin records it. An exception expires after 30 days.
