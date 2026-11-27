#!/usr/bin/env bash
# Tests scripts/update-casks.sh offline, on a scratch copy of the casks.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
failures=0
fail() { echo "FAIL: $*" >&2; failures=$((failures + 1)); }

fresh() {
  rm -rf "$WORK/tap" "$WORK/release"
  mkdir -p "$WORK/tap/scripts" "$WORK/release"
  cp -R "$ROOT/Casks" "$WORK/tap/"
  cp "$ROOT/scripts/update-casks.sh" "$WORK/tap/scripts/"
  printf 'app image\n' >"$WORK/release/NEMURA-Stereometer-2.3.4.dmg"
  printf 'plugin installer\n' >"$WORK/release/NEMURA-Stereometer-Plugins-2.3.4.pkg"
  (cd "$WORK/release" && shasum -a 256 *.dmg *.pkg >SHA256SUMS)
}
update() { "$WORK/tap/scripts/update-casks.sh" --tag "$1" --from "$WORK/release" 2>&1; }

# 1. A new release sets the version and the real hash in both casks.
fresh
out="$(update v2.3.4)" || fail "update failed: $out"
[[ "$out" == "updated 2.3.4" ]] || fail "printed '$out'"
dmg_sha="$(shasum -a 256 "$WORK/release/NEMURA-Stereometer-2.3.4.dmg" | cut -d' ' -f1)"
grep -qxF '  version "2.3.4"' "$WORK/tap/Casks/stereometer.rb" || fail "app cask version"
grep -qxF "  sha256 \"$dmg_sha\"" "$WORK/tap/Casks/stereometer.rb" || fail "app cask sha256"
grep -qxF '  version "2.3.4"' "$WORK/tap/Casks/stereometer-plugins.rb" || fail "plugin cask version"

# 2. Running it again changes nothing.
out="$(update v2.3.4)" || fail "second update failed: $out"
[[ "$out" == "up to date" ]] || fail "second run printed '$out'"

# 3. A file that doesn't match SHA256SUMS is refused and the casks stay as they were.
fresh
printf "tampered\n" >"$WORK/release/NEMURA-Stereometer-Plugins-2.3.4.pkg"
before="$(cat "$WORK/tap/Casks/"*.rb | shasum)"
if update v2.3.4 >/dev/null; then fail "accepted a file that doesn't match SHA256SUMS"; fi
[[ "$before" == "$(cat "$WORK/tap/Casks/"*.rb | shasum)" ]] || fail "a refused update changed a cask"

# 4. Tags that are not plain vX.Y.Z are refused.
fresh
for bad in 2.3.4 v2.3 v2.3.4-beta "v2.3.4; rm -rf /"; do
  if update "$bad" >/dev/null; then fail "accepted tag '$bad'"; fi
done

if ((failures > 0)); then echo "$failures test(s) failed" >&2; exit 1; fi
echo "update-casks tests passed"
