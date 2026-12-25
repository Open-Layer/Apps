# Deployment and Operations

Apps has no server component. Its two apps go to the internal testing track of Google Play and to TestFlight, as [ADR 0002](../docs/adr/0002-distribution-signing-and-release.md) decided. [Releases](../docs/releases.md) says how to create the keys, sign a version and upload it. No release is available yet.

Before publishing deployment instructions, document and verify:

- Supported environments, prerequisites and resource requirements.
- Installation and configuration from a clean environment.
- Environment variables and secret management.
- Network exposure, authentication and service health checks.
- Persistent storage, backups and tested restoration.
- Upgrade, migration and rollback procedures.
- Troubleshooting and operational limitations.

Use documented, reproducible procedures. Do not commit real secrets, access production without authorization, or execute destructive operations without explicit approval.

Do not claim that a deployment method is supported until it has been implemented and verified.
