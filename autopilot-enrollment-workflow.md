# Windows Autopilot Enrollment Workflow (OOBE)

Documents the device provisioning flow from unboxing to a compliant, corporate-ready endpoint, and where policy enforcement happens at each stage.

## Flow

**1. Device registration (pre-deployment)**
- Hardware hash captured (via OEM at purchase, or `Get-WindowsAutoPilotInfo` script on existing devices) and uploaded to the Autopilot service in Intune.
- Device assigned to an Autopilot deployment profile and Entra ID dynamic group based on naming convention or purchase order tag.

**2. Out-of-Box Experience (OOBE)**
- User powers on the device for the first time; it recognizes the Autopilot profile and skips the local admin/OEM setup screens.
- Deployment profile enforces: user-driven mode, Entra ID join (not hybrid, unless on-prem AD sync required), and disables the local administrator account creation prompt.
- User signs in with corporate credentials — this triggers Entra ID join and MDM auto-enrollment into Intune.

**3. Enrollment Status Page (ESP)**
- Device shows provisioning progress and blocks the user from reaching the desktop until required apps and policies finish installing.
- This is the enforcement checkpoint: compliance policies, configuration profiles, and required apps (VPN client, endpoint protection, LOB apps) must all report success before ESP releases the device.
- If a required policy fails to apply, ESP holds the device in a non-compliant/blocked state rather than releasing it to the user — preventing an unmanaged device from reaching corporate resources.

**4. Post-enrollment compliance evaluation**
- Once at the desktop, Intune compliance policy evaluates the device on a recurring schedule (typically every 8 hours, or on check-in).
- Checks include: BitLocker enabled, minimum OS build, Defender/antivirus status, password/PIN requirement, jailbreak/root detection (not applicable to Windows, but relevant if extending this model to iOS/Android).
- Non-compliant devices are flagged in Intune and — if Conditional Access is tied to compliance state — lose access to conditional resources (e.g. Exchange Online, SharePoint) until remediated.

**5. Ongoing lifecycle**
- Compliance state feeds Conditional Access decisions continuously, not just at enrollment.
- Deprovisioning: device wipe/retire command issued from Intune on offboarding, removing MDM management and optionally performing a factory reset before reissue.

## Why ESP matters operationally

The Enrollment Status Page is the single most important control point in this flow — it's the difference between "policy exists" and "policy is actually enforced before first use." A device that reaches the desktop without ESP blocking on failure is a device that may never pick up its required baseline until the next scheduled sync, leaving a window where an unmanaged or partially-configured endpoint has network access.
