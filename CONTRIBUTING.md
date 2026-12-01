# Contributing to Video Fenix

Maintainer: **[@arun-prasad-t](https://github.com/arun-prasad-t)**.

This repository is the fork layer. It holds patches and scripts. It does not hold the Firefox tree. Read [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md). Security issues go to [SECURITY.md](SECURITY.md), not a public issue.

## Pull requests

1. Branch from `main`.
2. Fill in the pull request template.
3. Run `./scripts/check.sh` before you ask for merge. CI runs that same script as the `checks` job on every pull request.
4. Keep patches named `NNNN-slug.patch`, numbered from `0001` with no gaps. They apply to the commit in `scripts/versions.sh`.
5. Do not commit `external/`, `outputs/`, APKs, keystores, or `local.properties`.
6. Do not describe a build as official Firefox, and do not ship Mozilla branding.

A pull request from someone other than the code owner requests a review from `@arun-prasad-t` via [CODEOWNERS](.github/CODEOWNERS). GitHub does not let the pull request author approve their own pull request, so this repository does not require a second approving review while it has one maintainer. That requirement would make every maintainer pull request unmergeable.

The phone build (`.github/workflows/debug-apk.yml`) runs when a pull request changes `patches/`, the build scripts, or that workflow. Other pulls do not start it. Run it from the Actions tab when you still want an APK.

## GitHub settings

These live in the repository settings. The files in this repo cannot turn them on.

Under **Settings → General → Pull Requests**:

- Allow auto-merge
- Automatically delete head branches
- Always suggest updating pull request branches

Under **Settings → Code security and analysis**:

- Private vulnerability reporting, so the link in `SECURITY.md` opens a private report
- Dependabot alerts

Under **Settings → Rules → Rulesets**, add a ruleset for the default branch:

- Require a pull request before merging
- Required approvals: **0**. Do not require a review from code owners. With one maintainer, GitHub will not accept the author's own approval, and that rule blocks every maintainer pull request.
- Require the status check named `checks`. Do not require `apk`. That job is path-filtered and takes a long time, so a docs-only pull request would wait forever.
- Require conversation resolution
- Block force pushes and deletion of `main`
- Let repository admins bypass on pull requests only, so a stuck check can still be merged and a direct push to `main` cannot

## Local tree

```bash
./scripts/fetch-upstream.sh
./scripts/apply.sh
./scripts/build-debug.sh
```

`fetch-upstream.sh` clones Firefox into `external/firefox`, which is gitignored. Bumping Firefox means changing `scripts/versions.sh`, fetching again, and rebasing the patches. Do not vendor Firefox history into this repo.

## License

Patches and scripts in this repository are MPL-2.0 (`LICENSE`), so they can sit on the Firefox tree. The downloaded Firefox source stays under its own Mozilla licenses (`NOTICE.md`).
