# Agent notes

Video Fenix is the fork layer for an Android video browser on Firefox 161. The Firefox source is not in git.

- Fetch with `scripts/fetch-upstream.sh`. Apply with `scripts/apply.sh`. Debug APK with `scripts/build-debug.sh`.
- Before finishing, run `./scripts/check.sh`.
- Do not commit `external/`, APKs, or secrets.
- Keep the application id `org.arunprasad.videofen`. Do not ship Mozilla branding.
- Patch files are `patches/NNNN-slug.patch` against `scripts/versions.sh`.
- Playback changes must say whether they affect the media cache or Media Source Extensions.
- Review rules for Bugbot live in `.cursor/BUGBOT.md`. Editor rules live in `.cursor/rules/`.
