#!/usr/bin/env bash
# Gets the index files of the Encoding Standard, at one commit of its
# repository, from which WhatwgEncodingIndexBuilder writes the tables, and
# checks that they are the ones of encodings.sha256.
#
#   scripts/encodings.sh <new directory>
#
# Then, in an image that has the group Tools:
#
#   WhatwgEncodingIndexBuilder buildFrom: '<new directory>' asFileReference
set -euo pipefail

commit=12e5ae955f719d0cbb597547af9e1c68b28db923
sums="$(cd "$(dirname "$0")" && pwd)/encodings.sha256"
target="${1:?the directory for the files}"
mkdir -p "$target"
cd "$target"
while read -r _ file; do
	curl --fail --silent --show-error --location --retry 3 --remote-name \
		"https://raw.githubusercontent.com/whatwg/encoding/$commit/$file"
done < "$sums"
shasum -a 256 --check "$sums"
