# Security policy

## Supported versions

| Version | Supported |
| ------- | --------- |
| `main` | Yes |
| Debug APK from the latest successful Actions run | Yes, until the next one |

There are no tagged releases yet.

## Reporting a vulnerability

Do not open a public issue for a security problem.

Use GitHub private vulnerability reporting. If that page asks the maintainer to turn the feature on, it is under Settings → Code security → Private vulnerability reporting.

1. Open https://github.com/arun-prasad-t/video-fenix/security/advisories/new
2. Describe the issue, the impact, and how to reproduce it
3. Name the commit or the Actions run you built

## Scope

- Video Fenix is a patched Firefox for Android tree. A vulnerability in Firefox itself should also go to [Mozilla](https://www.mozilla.org/en-US/security/bug-bounty/).
- This repository does not host user accounts or a backend.
- Report a patch or script that leaks credentials, weakens HTTPS, or disables a sandbox.

## Safe harbor

Good-faith research that follows this policy and avoids privacy harm is welcome.
