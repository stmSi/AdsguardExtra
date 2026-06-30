#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
patch_file="$repo_root/patches/adguard-extra-1.1.36-waterfox-audio.patch"
output_dir="$repo_root/build"
output_xpi="$output_dir/adguard-extra-1.1.38-waterfox-audio-fix.xpi"
release_url="https://static.adtidy.org/extensions/adguardextra/release/firefox.xpi"
expected_sha256="1892ea893bb74ba47cdd9d4c94b23e9a98e57e208e77dfa560191f888958fcfc"

work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT
source_xpi="$work_dir/adguard-extra-firefox.xpi"
unpack_dir="$work_dir/unpacked"

if [[ ${ADGUARD_EXTRA_XPI:-} ]]; then
    cp "$ADGUARD_EXTRA_XPI" "$source_xpi"
else
    curl --fail --location --silent --show-error "$release_url" --output "$source_xpi"
fi

actual_sha256=$(sha256sum "$source_xpi" | awk '{print $1}')
if [[ $actual_sha256 != "$expected_sha256" ]]; then
    printf 'Refusing to patch an unknown AdGuard Extra build.\nExpected: %s\nActual:   %s\n' \
        "$expected_sha256" "$actual_sha256" >&2
    exit 1
fi

mkdir -p "$unpack_dir" "$output_dir"
unzip -q "$source_xpi" -d "$unpack_dir" -x 'META-INF/*'
patch --silent --directory="$unpack_dir" --strip=1 < "$patch_file"
find "$unpack_dir" -type f \( -name '*.orig' -o -name '*.rej' \) -delete

node --check "$unpack_dir/userscript.js"
jq -e '
    .version == "1.1.38"
    and .name == "AdGuard Extra (Waterfox audio fix)"
    and (.browser_specific_settings.gecko.update_url | not)
' "$unpack_dir/manifest.json" >/dev/null
rg -q "key: 'ResetPlayerAtAdStart'" "$unpack_dir/userscript.js"
rg -q "key: 'ResetPlayerAfterAd'" "$unpack_dir/userscript.js"
rg -q 'isNewMediaPlayerInstance: true' "$unpack_dir/userscript.js"

temp_xpi="$work_dir/adguard-extra-waterfox-audio-fix.xpi"
(
    cd "$unpack_dir"
    zip -q -r "$temp_xpi" .
)
mv "$temp_xpi" "$output_xpi"

unzip -tq "$output_xpi" >/dev/null
printf '%s\n' "$output_xpi"
