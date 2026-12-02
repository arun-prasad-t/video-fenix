# shellcheck shell=bash
# Pinned Firefox for Android (Fenix) source. Video Fenix patches apply to this commit.
# Tag: FIREFOX_161_0_RELEASE
# https://github.com/mozilla-firefox/firefox/releases/tag/FIREFOX_161_0_RELEASE

# Sourced by the other scripts. These names are the API.
# shellcheck disable=SC2034
readonly VIDEOFEN_GECKO_VERSION='161.0'
readonly VIDEOFEN_GECKO_TAG='FIREFOX_161_0_RELEASE'
readonly VIDEOFEN_GECKO_COMMIT='9c70d5d48c866afc2e581d6b7ff6de98a1371d99'

# GitHub Releases use major.minor from here. The patch number is the number of
# commits on main, so each merge gets a higher Android versionCode.
# shellcheck disable=SC2034
readonly VIDEOFEN_VERSION_BASE='0.3'
