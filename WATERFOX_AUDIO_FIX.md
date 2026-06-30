# Waterfox Twitch audio-buffer fix

This local build patches AdGuard Extra 1.1.36 for the Firefox/Waterfox Twitch
audio overlap reported in [AdguardTeam/AdGuardExtra#659](https://github.com/AdguardTeam/AdGuardExtra/issues/659).

## Download

[Download AdGuard Extra 1.1.39 for Waterfox](build/adguard-extra-1.1.39-waterfox-audio-fix.xpi)

SHA-256: `793d32bc246e1b02a159e75ea1d18c4f9498ccf64187bde87f88c54f6ae335b6`

AdGuard Extra swaps the Twitch media playlist while an ad is active. Firefox can
retain media data from both playlist timelines, which produces old and live
audio at the same time. Version 1.1.39 seeks the existing media element to its
live buffered edge when the backup stream begins and again when the ad ends.
It does not recreate the player or reload the page, because either action can
create another Twitch playback/ad cycle. Backup playlists are accepted only
when they contain the current user-selected resolution. This preserves
`Original` at the channel's actual source resolution instead of silently
falling back to 360p or 160p.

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
