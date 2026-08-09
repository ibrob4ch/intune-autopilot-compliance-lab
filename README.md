# Intune + Autopilot Compliance Baseline Lab

Device compliance auditing and enrollment workflow documentation, built around Microsoft Intune, Entra ID, and Windows Autopilot — the toolset used daily managing device lifecycle and identity/access reviews in an enterprise IT environment.

## Background

Managing full device lifecycle (provisioning through decommissioning) and MFA/access reviews across a fleet means compliance drift is a constant risk: a device can silently fall out of policy (missing encryption, stale OS build, disabled Defender) between check-ins. This project documents a practical compliance-checking approach and the Autopilot enrollment flow it protects.

## Contents

- [`autopilot-enrollment-workflow.md`](./autopilot-enrollment-workflow.md) — the Out-of-Box Experience (OOBE) flow from device registration through first sign-in, and where compliance policy gets enforced along the way
- [`scripts/Get-NonCompliantDevices.ps1`](./scripts/Get-NonCompliantDevices.ps1) — Microsoft Graph PowerShell script that queries Intune-managed devices and flags ones failing compliance (BitLocker, OS build minimum, Defender status)
- [`conditional-access-baseline.md`](./conditional-access-baseline.md) — a baseline Conditional Access policy set for enforcing MFA and device compliance before granting access to corporate resources

## Tools

Microsoft Graph PowerShell SDK, Microsoft Intune, Entra ID, Windows Autopilot

## Disclaimer

Built as a personal lab/portfolio exercise using Microsoft Graph documentation and public best-practice guidance — not a copy of any employer's actual configuration or internal policy.
