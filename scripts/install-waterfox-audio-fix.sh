#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
xpi="$repo_root/build/adguard-extra-1.1.39-waterfox-audio-fix.xpi"
profile=${1:-"$HOME/.waterfox/3t9eyoqa.default-release"}
extension_id='adguard-extra@adguard.com'
installed_xpi="$profile/extensions/$extension_id.xpi"
backup_dir="$profile/adguard-extra-local-backups"
user_js="$profile/user.js"

if pgrep -f '(^|/)(waterfox|waterfox-bin)( |$)' >/dev/null \
    || pgrep -x waterfox-g >/dev/null; then
    printf 'Waterfox is running. Close it normally, then run this installer again.\n' >&2
    exit 1
fi

if [[ ! -f $xpi ]]; then
    "$repo_root/scripts/build-waterfox-audio-fix.sh" >/dev/null
fi
if [[ ! -d $profile || ! -d $profile/extensions ]]; then
    printf 'Waterfox profile not found: %s\n' "$profile" >&2
    exit 1
fi

mkdir -p "$backup_dir"
timestamp=$(date +%Y%m%d-%H%M%S)
if [[ -f $installed_xpi ]]; then
    cp --preserve=mode,timestamps "$installed_xpi" "$backup_dir/$extension_id-$timestamp.xpi"
fi
if [[ -f $user_js ]]; then
    cp --preserve=mode,timestamps "$user_js" "$backup_dir/user.js-$timestamp"
fi

install -m 0644 "$xpi" "$installed_xpi"
if [[ ! -f $user_js ]] || ! rg -q '^user_pref\("xpinstall\.signatures\.required", false\);$' "$user_js"; then
    printf '\n// Required for the locally patched AdGuard Extra XPI.\nuser_pref("xpinstall.signatures.required", false);\n' >> "$user_js"
fi

printf 'Installed %s into %s\n' "$(unzip -p "$installed_xpi" manifest.json | jq -r '.name + " " + .version')" "$profile"
printf 'Backup: %s\n' "$backup_dir"
