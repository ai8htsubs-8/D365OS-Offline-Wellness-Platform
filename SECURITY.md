# Security Policy

D365OS is a private offline application. The security model assumes personal data remains on the device unless the user explicitly creates a local backup.

## Supported Scope

Security work applies to:

- Android application code
- Local SQLite storage design
- Local secure storage design
- Biometric gate design
- Local notification privacy
- Local backup and restore flows

Cloud services, accounts, analytics, ads, and remote telemetry are out of scope by product decision.

## Security Principles

- Store sensitive secrets only through platform-backed secure storage.
- Keep personal ritual, health-adjacent, and progress data local.
- Avoid logging personal note content, measurements, photos, or reminder text.
- Require explicit user action for backup export.
- Prefer least privilege Android permissions.
- Treat notification text as potentially visible on a locked device.

## Reporting

Please report security concerns privately to the project owner. Do not post personal data, backups, or vulnerability details in public issues.
