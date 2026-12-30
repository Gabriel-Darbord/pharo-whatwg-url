#!/usr/bin/env bash
# Gets the index files of the Encoding Standard, at one commit of its
# repository, from which WhatwgEncodingIndexBuilder writes the tables, and
# checks that they are the ones of encodings.sha256.
#
#   scripts/encodings.sh <new directory> [<new commit>]
#
# With a new commit, in full, it gets the files of that one, and writes their
# sums and the commit in the repository instead of the check.
#
# Then, in an image that has the group Tools:
#
#   WhatwgEncodingIndexBuilder buildFrom: '<new directory>' asFileReference
set -euo pipefail

commit=12e5ae955f719d0cbb597547af9e1c68b28db923
root="$(cd "$(dirname "$0")/.." && pwd)"
sums="$root/scripts/encodings.sha256"
target="${1:?the directory for the files}"
wanted="${2:-$commit}"
if ! [[ "$wanted" =~ ^[0-9a-f]{40}$ ]]; then
	echo "not a full commit, of 40 hexadecimal digits: $wanted" >&2
	exit 1
fi
mkdir -p "$target"
cd "$target"
files=()
while read -r _ file; do
	files+=("$file")
	curl --fail --silent --show-error --location --retry 3 --remote-name \
		"https://raw.githubusercontent.com/whatwg/encoding/$wanted/$file"
done < "$sums"
if [ "$wanted" = "$commit" ]; then
	shasum -a 256 --check "$sums"
else
	shasum -a 256 "${files[@]}" > "$sums"
	OLD="$commit" NEW="$wanted" perl -pi -e 's/\Q$ENV{OLD}\E/$ENV{NEW}/g' \
		"$root/scripts/encodings.sh" "$root/data/README.md" "$root/docs/standards.md"
fi
