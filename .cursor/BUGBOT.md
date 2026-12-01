# Video Fenix review rules

This repository is a patch layer on Firefox 161 (`scripts/versions.sh`). The Firefox tree is downloaded into `external/` and is not committed.

Flag these:

- A commit of `external/`, `outputs/`, an APK, a keystore, `local.properties`, or anything that looks like a token.
- A patch that is not `NNNN-slug.patch`, skips a number, or does not apply to the pinned commit named in `scripts/versions.sh`.
- Vendoring Firefox history, or telling the build to compile a different Gecko than that pin, without updating `scripts/versions.sh` and saying so.
- Mozilla branding presented as official Firefox. The application id is `org.arunprasad.videofen`. Restoring `sharedUserId` would make a release build try to share data with Firefox.
- A workflow that uses `pull_request_target` with a checkout of the pull request head.
- Making the debug APK job a required check. It is path-filtered and takes hours. The required check is CI's `checks` job, which runs on every pull request.
- Requiring an approving review from a second person while `@arun-prasad-t` is the only maintainer. GitHub will not let the author approve their own pull request, so that rule blocks every maintainer pull request.
- A media-cache change described as fixing YouTube when it only affects progressive downloads. Media Source Extensions keep their own buffer. Say which one the patch touches.
- Dropping the ARM64 `libxul.so` check from the debug APK workflow. A phone build without that library is the wrong ABI.

Do not nitpick wording in patch context lines that still say Firefox. In-app strings are a separate branding pass.
