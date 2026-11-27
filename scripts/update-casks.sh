#!/usr/bin/env bash
# Points both casks at the latest published release of nemura0/nemura-stereometer.
#
#   scripts/update-casks.sh                      ask GitHub for the latest release (needs gh)
#   scripts/update-casks.sh --tag v1.2.3 --from DIR
#                                                use the files in DIR instead (tests)
#
# Each file is downloaded and hashed, and the hash must match the release's SHA256SUMS. Drafts
# and pre-releases are never picked (GitHub's "latest" skips them). Prints "updated <version>"
# when a cask changed, "up to date" otherwise, and "no release yet" when there is none.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO="nemura0/nemura-stereometer"
# cask file -> release file name, with VERSION standing for the version
CASKS=(
  "stereometer.rb=NEMURA-Stereometer-VERSION.dmg"
  "stereometer-plugins.rb=NEMURA-Stereometer-Plugins-VERSION.pkg"
)

die() {
  echo "error: $*" >&2
  exit 1
}

tag="" from=""
while (($# > 0)); do
  case "$1" in
    --tag) tag="${2:?--tag needs a value}"; shift 2 ;;
    --from) from="${2:?--from needs a directory}"; shift 2 ;;
    *) die "unknown option $1" ;;
  esac
done

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

if [[ -z "$from" ]]; then
  if ! tag="$(gh api "repos/$REPO/releases/latest" --jq .tag_name 2>"$work/err")"; then
    grep -q "Not Found" "$work/err" && { echo "no release yet"; exit 0; }
    cat "$work/err" >&2
    die "could not read the latest release of $REPO"
  fi
fi
[[ "$tag" =~ ^v([0-9]+\.[0-9]+\.[0-9]+)$ ]] || die "release tag '$tag' is not vMAJOR.MINOR.PATCH"
version="${BASH_REMATCH[1]}"

fetch() { # file name -> $work/<name>
  if [[ -n "$from" ]]; then
    cp "$from/$1" "$work/$1" || die "missing $1 in $from"
  else
    curl -fsSL --retry 3 -o "$work/$1" \
      "https://github.com/$REPO/releases/download/$tag/$1" || die "could not download $1"
  fi
}

fetch SHA256SUMS
# Verify every file before touching any cask, so a bad release never half-updates the tap.
shas=()
for entry in "${CASKS[@]}"; do
  file="${entry#*=}"
  file="${file//VERSION/$version}"
  fetch "$file"
  sha="$(shasum -a 256 "$work/$file" | cut -d' ' -f1)"
  listed="$(awk -v f="$file" '$2 == f || $2 == "*" f {print $1}' "$work/SHA256SUMS")"
  [[ "$sha" == "$listed" ]] || die "$file: hash $sha, SHA256SUMS says '${listed:-nothing}'"
  shas+=("$sha")
done

changed=0
for i in "${!CASKS[@]}"; do
  cask="$ROOT/Casks/${CASKS[i]%%=*}"
  sha="${shas[i]}"
  before="$(shasum "$cask")"
  VERSION="$version" SHA="$sha" perl -pi -e '
    s/^  version "[^"]*"$/  version "$ENV{VERSION}"/;
    s/^  sha256 (:no_check|"[0-9a-f]{64}")$/  sha256 "$ENV{SHA}"/;' "$cask"
  grep -qxF "  version \"$version\"" "$cask" || die "$cask: version line not found"
  grep -qxF "  sha256 \"$sha\"" "$cask" || die "$cask: sha256 line not found"
  [[ "$before" == "$(shasum "$cask")" ]] || changed=1
done

if ((changed)); then echo "updated $version"; else echo "up to date"; fi
