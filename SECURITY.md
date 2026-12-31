# Security policy

## Supported versions

Security fixes are made against the latest release and the `main` branch.

## Reporting a vulnerability

If you discover a security issue, please report it privately and responsibly.

Use GitHub's private vulnerability reporting for this repository:
https://github.com/ASPTechInc/PopSeat/security/advisories/new

Please do not open a public GitHub issue for security vulnerabilities.

## Scope

Relevant issues include:

- sending data other than the seat number and order or sending it without HTTPS
- crafted order data or seat numbers causing the application to crash or misbehave
- vulnerable dependencies that are shipped inside the application
- ways to read, change or delete orders on the [order server](server/README.md) without a staff
  account or to change prices

Issues that require a rooted device or physical access to an unlocked phone are generally out of
scope.

## What to include

When reporting, include:

- a clear description of the vulnerability
- steps to reproduce it
- the affected version or commit
- potential impact
- any suggested mitigation or fix

Please do not include personal data.

## Response expectations

We aim to acknowledge valid reports within 5 business days and to provide a
clear remediation plan when possible.

## Disclosure policy

We ask reporters to allow a reasonable time for a fix to be developed and
released before public disclosure. We will coordinate responsibly to avoid
exposing users to unnecessary risk.
