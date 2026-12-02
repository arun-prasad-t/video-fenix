# Video Fenix

An Android browser for watching and saving video, built on Firefox for Android (Fenix) rather than a new engine.

This repository is the fork layer. It does not contain the Firefox source. `scripts/fetch-upstream.sh` downloads Firefox 161.0, and `scripts/apply.sh` applies the patches in `patches/`. Fenix, Android Components, and GeckoView all live in that tree under `mobile/android/`.

Video Fenix is not affiliated with Mozilla. Firefox and Firefox for Android are trademarks of the Mozilla Foundation. Do not ship this with Mozilla branding.

The interface is a cinema dark theme: black surfaces, off-white text, and a play-red accent. New installs open in dark. Light mode stays available in Customize, with the same accent on an off-white field. A new install that already saved the old light setting keeps that choice until Dark is selected.

## What the first patch does

`patches/0001-video-fenix-identity-and-watch-mode.patch`

- Installs beside Firefox. Application id is `org.arunprasad.videofen` (`.debug`, `.nightly`, `.beta` on the other build types). The launcher name is Video Fenix.
- Drops Firefox's `sharedUserId`, so a release build does not try to share data with Firefox.
- On startup, raises Gecko's media cache and read-ahead, including the cellular values. Stock Fenix keeps about 32 MB and 30 seconds of media on cellular, then pauses the download. A slow link then stalls and has to ramp up again. Watch mode keeps about 1 GB available to the cache and reads 10 minutes ahead.

That buffer covers progressive video that Gecko's media cache handles. Site players that use Media Source Extensions, including YouTube, keep their own buffer in page script. The next patch raises the ceiling Gecko uses before it discards that buffer.

In-app strings still say Firefox in many places. The launcher name is changed. A branding pass has to land before any public release.

## Streaming

`patches/0003-deeper-streaming-buffer.patch`

On top of the media cache from the first patch, startup also sets:

- Media Source eviction ceilings of 512 MB of video and 64 MB of audio. Stock Gecko drops Media Source data after about 150 MB of video and 20 MB of audio, which is the buffer YouTube and other site players are allowed to keep.
- VP9 for Media Source. Android leaves it off until a benchmark or a hardware decoder opts in. YouTube uses VP9 for a lot of streams.
- The Android hardware decoder, forced on.
- A 64 MB in-memory cache for a single small file, up from 8 MB.
- 12 persistent connections to one server, up from 6, so an adaptive player can fetch several segments at once.

The page still decides how far ahead to buffer. This change stops Gecko from throwing that data away early, and it lets the player pick a VP9 stream.

## Watch player and downloads

`patches/0005-watch-player-and-downloads.patch`

Two experimental switches sit at the top of Settings, under Video Fenix. Both start on.

- **Watch player.** A built-in extension is allowed to message the app, which is what Gecko requires before a page can hand a video address over. When a page is playing a video the site actually exposes, a Download button sits at the bottom right. Tap it and each quality is listed with a size when the playlist or the file provides one. Play opens that quality in the Watch player. A page that only offers a blob, which is how YouTube plays, can show the button without a file to take. Encrypted video is not saved.
- **Video downloads.** Any file you download from a page, not only the Watch sheet, is fetched in eight parts at once when the server allows it. The Watch sheet opens on its own and shows one bar and a percentage for each part. The file still lands in Firefox’s download list when the parts are joined. A file the server will not split uses the normal single download. An encrypted playlist is refused.

The home screen wordmark is Video Fenix: an ivory play mark on the launcher color. The first-run welcome says Video Fenix. A full replacement of every Firefox string, including the legal terms, is still a later pass.

## Tab groups

`patches/0004-chrome-style-tab-groups.patch`

Firefox 161 already implements tab groups: a name, a color, drag one tab onto another, and a groups page in the tab manager. The debug build left three pieces off. This patch turns them on.

- Drag a tab onto another to group them. The group follows your finger while you reorder.
- The browser menu gains Add to group. Open the menu, tap More, then Add to group, and pick a new group or an existing one. You can name it and pick a color. Secret Settings can hide that menu row again.
- While the open tab is in a group, a strip lists the other tabs in that group, the same idea as Chrome's group chip. Tap one to switch, or add a tab to the group from the strip.

Groups are saved with the profile. Ungroup, edit, share, and delete are the actions already built into the tab manager.

Long-press a link and choose **Open in new tab in group**. The new tab joins the group you are already in. If the page is not in a group yet, the current tab and the new tab become a group named after the site, and the group strip appears. The same actions work in a private tab: drag private tabs together, or use Add to group in the menu. A private group stays on the private tab page.

## Launcher icon

The default adaptive icon is a browser window: an ivory page, a short address bar, and a play mark in the page, on `#14161C`. The monochrome icon is the same window, so a themed launcher can tint it. Settings still offers Firefox's alternate icon artwork.

## Get a tree you can build

```bash
./scripts/fetch-upstream.sh
./scripts/apply.sh
```

`external/` is gitignored. Building still needs Mozilla's Android bootstrap (SDK, NDK, Rust) in `external/firefox`:

https://firefox-source-docs.mozilla.org/mobile/android/

A debug package that uses Mozilla's prebuilt GeckoView, instead of compiling the engine, is:

```bash
./scripts/build-debug.sh
```

The APK is copied to `outputs/`. The script pins an artifact-mode mozconfig, limits the build to two jobs, and gives Gradle 2 GB. Expect a long first run: it downloads the Android SDK and GeckoView.

## GitHub build

Pushes to `main`, and pull requests into `main` that change patches, the build scripts, or the APK workflow, run `.github/workflows/debug-apk.yml` on a free public-repo runner. The job clones Firefox 161, applies the patches, and builds `fenix-arm64-v8a-debug.apk`. That file includes `lib/arm64-v8a/libxul.so`. The first run takes a long time because it downloads the SDK and GeckoView. Run it by hand from the Actions tab when a change does not touch those paths.

A pull request only uploads that file as a workflow artifact, kept for 14 days. A merge to `main` also publishes a GitHub Release. The tag is `v0.3.<commit count>` (`0.3` comes from `scripts/versions.sh`). The asset is `video-fenix-0.3.<commit count>-arm64.apk`, and the APK’s own version name and version code match that number, so a later release installs over the earlier one. Download it from the repository’s Releases page.

Every build is signed with `signing/video-fenix-debug.keystore`. Android only installs an update when the new APK has the same signature as the copy already on the phone. A fresh GitHub runner was creating a new debug key for each build, so the phone asked you to uninstall first. Builds that use this key install on top of each other. The APKs published before this key still have other signatures, so the first install of a build that uses this key needs the old Video Fenix removed. After that, updates install on top.

Every push and pull request also runs the `checks` job in `.github/workflows/ci.yml` (`./scripts/check.sh`). That is the check to require before merge. It does not download Firefox. Documentation-only pulls stay mergeable because they are not waiting on an APK job that never starts.

Extensions already work in this tree. uBlock Origin installs from addons.mozilla.org. Bundling it, a video shelf, and saving non-DRM files are still later patches.

## Bumping Firefox

Patches are against commit `9c70d5d48c866afc2e581d6b7ff6de98a1371d99` (`FIREFOX_161_0_RELEASE`). To move forward, change `scripts/versions.sh`, re-fetch, and rebase the patch. Do not vendor the Firefox history into this repo.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Patches and scripts in this repository are MPL-2.0 ([LICENSE](LICENSE)). The Firefox tree they apply to stays under its own Mozilla licenses ([NOTICE.md](NOTICE.md)). Security reports go through [SECURITY.md](SECURITY.md), not a public issue.
