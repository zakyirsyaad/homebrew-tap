#!/usr/bin/env bash
# Sets the cask to Zorvo's latest stable release. Changes nothing when it is already there.
set -euo pipefail

repo="zakyirsyaad/zorvo"
cask="Casks/zorvo.rb"

fail() {
  echo "error: $*" >&2
  exit 1
}

# "latest" leaves out drafts and pre-releases.
tag="$(gh api "repos/$repo/releases/latest" --jq .tag_name)"
version="${tag#v}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "unexpected tag: $tag"

current="$(sed -n 's/^  version "\(.*\)"$/\1/p' "$cask")"
[[ -n "$current" ]] || fail "no version in $cask"
if [[ "$version" == "$current" ]]; then
  echo "The cask is already at $version."
  exit 0
fi
newest="$(printf '%s\n%s\n' "$version" "$current" | sort -V | tail -n 1)"
[[ "$newest" == "$version" ]] || fail "the latest release ($version) is older than the cask ($current)"

dmg="Zorvo_${version}_universal.dmg"
digest="$(gh api "repos/$repo/releases/tags/$tag" --jq ".assets[] | select(.name == \"$dmg\") | .digest")"
sha256="${digest#sha256:}"
[[ "$sha256" =~ ^[0-9a-f]{64}$ ]] || fail "no SHA-256 digest for $dmg"
listed="$(gh release download "$tag" --repo "$repo" --pattern SHA256SUMS.txt --output - | awk -v name="$dmg" '$2 == name { print $1 }')"
[[ "$listed" == "$sha256" ]] || fail "SHA256SUMS.txt does not match the digest of $dmg"

VERSION="$version" SHA256="$sha256" perl -pi -e '
  s/^  version ".*"$/  version "$ENV{VERSION}"/;
  s/^  sha256 ".*"$/  sha256 "$ENV{SHA256}"/;
' "$cask"
grep -qxF "  version \"$version\"" "$cask" || fail "could not set the version"
grep -qxF "  sha256 \"$sha256\"" "$cask" || fail "could not set the digest"
echo "Updated the cask from $current to $version."
