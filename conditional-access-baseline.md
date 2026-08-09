# Conditional Access Baseline Policy Set

A baseline set of Entra ID Conditional Access policies tying identity, device compliance, and MFA together — the layer that turns Intune compliance state into an actual access control decision.

## Policy 1 — Require MFA for all users

- **Assignment:** All users, all cloud apps
- **Conditions:** Exclude break-glass emergency access accounts
- **Grant control:** Require multifactor authentication
- **Rationale:** Baseline MFA enforcement independent of device state — covers the case of credential compromise even on an otherwise compliant device.

## Policy 2 — Require compliant device for corporate resource access

- **Assignment:** All users, target apps (Exchange Online, SharePoint, Teams, LOB apps)
- **Conditions:** Device platforms = Windows, iOS, Android
- **Grant control:** Require device to be marked as compliant (ties directly to Intune compliance policy evaluation)
- **Rationale:** This is the enforcement link — a device that fails the compliance checks in `Get-NonCompliantDevices.ps1` (stale check-in, missing BitLocker, outdated build) loses access here, not just a flag in a report.

## Policy 3 — Block legacy authentication

- **Assignment:** All users, all cloud apps
- **Conditions:** Client apps = Exchange ActiveSync clients, other clients (legacy auth protocols)
- **Grant control:** Block
- **Rationale:** Legacy auth protocols don't support MFA and are a common bypass path for credential-stuffing attacks.

## Policy 4 — Require MFA for high-risk sign-ins (if Entra ID P2 available)

- **Assignment:** All users
- **Conditions:** Sign-in risk = Medium and above (via Entra ID Protection)
- **Grant control:** Require MFA and require password change on high risk
- **Rationale:** Adds a risk-adaptive layer on top of the static baseline — catches anomalous sign-ins (impossible travel, leaked credentials) even from an otherwise compliant, MFA-enrolled device.

## Deployment note

New Conditional Access policies should always be rolled out in **Report-only mode** first, with sign-in log review over 1–2 weeks to catch unintended lockouts (e.g. service accounts, break-glass accounts, legacy line-of-business apps that can't support modern auth) before switching to On.
