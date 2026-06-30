# Waterfox Twitch audio-buffer fix

This local build patches AdGuard Extra 1.1.36 for the Firefox/Waterfox Twitch
audio overlap reported in [AdguardTeam/AdGuardExtra#659](https://github.com/AdguardTeam/AdGuardExtra/issues/659).

## Download

[Download AdGuard Extra 1.1.38 for Waterfox](build/adguard-extra-1.1.38-waterfox-audio-fix.xpi)

SHA-256: `ba3860c5562253b1a225f6b728f384b66e658e34be96f65dc0e45c6ee9fdc02f`

AdGuard Extra swaps the Twitch media playlist while an ad is active. Firefox can
retain media data from both playlist timelines, which produces old and live
audio at the same time. Version 1.1.38 hard-resets Twitch's media element and
media-player instance when the backup stream begins and again when the ad ends,
with a guard against reset loops. It does not reload the page, because a page
reload creates a new Twitch playback session and can trigger another ad cycle.

Build:

```sh
./scripts/build-waterfox-audio-fix.sh
```

Install after closing Waterfox normally:

```sh
./scripts/install-waterfox-audio-fix.sh
```

The installer backs up the current XPI and any existing `user.js`. Because the
modified XPI is not Mozilla-signed, it sets
`xpinstall.signatures.required=false` in this Waterfox profile. This permits
unsigned add-ons in that profile; do not install untrusted XPI files.

The patched manifest removes AdGuard's update URL so an automatic 1.1.36 update
cannot overwrite the fix. Revisit the upstream issue before carrying the patch
to a later AdGuard Extra release.
