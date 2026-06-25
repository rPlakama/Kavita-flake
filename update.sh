#!/usr/bin/env nix-shell
#! nix-shell -i bash -p curl jq prefetch-npm-deps

set -euo pipefail

REPO="Kareadita/Kavita"
SCRIPT_DIR="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"

release=$(curl -sS "https://api.github.com/repos/$REPO/releases/latest")
latest_version=$(echo "$release" | jq -r '.tag_name' | tr -d v)

rev=$(curl -sS "https://api.github.com/repos/$REPO/git/ref/tags/v${latest_version}" | jq -r '.object.sha')
if [[ "$rev" == "null" || -z "$rev" ]]; then
    echo "error: could not resolve tag v${latest_version}" >&2
    exit 1
fi

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

curl -sS "https://raw.githubusercontent.com/$REPO/v${latest_version}/UI/Web/package-lock.json" \
    -o "$tmpdir/package-lock.json"
npmDepsHash=$(prefetch-npm-deps "$tmpdir/package-lock.json")
rm -f "$tmpdir/package-lock.json"

pushd "$SCRIPT_DIR" >/dev/null
sed -i "s/^  version = \".*\"/  version = \"$latest_version\"/" package.nix
sed -i "s/^    rev = \".*\"/    rev = \"$rev\"/" package.nix
sed -i "s#^\\(\\s*\\)npmDepsHash = \".*\"#\\1npmDepsHash = \"$npmDepsHash\"#" package.nix
popd >/dev/null

nix-build -A kavita.backend.fetch-deps --no-out-link
