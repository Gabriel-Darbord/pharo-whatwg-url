#!/usr/bin/env bash
# Gets the files of Unicode 18.0.0 from which WhatwgUnicodeTableBuilder and its
# subclass write the tables, and the test files, which it puts in data/unicode/.
# It checks that they are the ones of unicode.sha256.
#
#   scripts/unicode.sh <new directory> [<new version>]
#
# With a new version it gets the files of that one, and writes their sums and the
# version in the repository instead of the check.
#
# Then, in an image that has the group Tools:
#
#   WhatwgUnicodeTableBuilder buildFrom: '<new directory>' asFileReference
set -euo pipefail

version=18.0.0
root="$(cd "$(dirname "$0")/.." && pwd)"
sums="$root/scripts/unicode.sha256"
target="${1:?the directory for the files}"
wanted="${2:-$version}"
if ! [[ "$wanted" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
	echo "not a full version, such as 18.0.0: $wanted" >&2
	exit 1
fi
mkdir -p "$target"
cd "$target"
paths=(idna/IdnaMappingTable.txt ucd/UnicodeData.txt ucd/DerivedNormalizationProps.txt
	ucd/extracted/DerivedBidiClass.txt ucd/extracted/DerivedJoiningType.txt
	ucd/DerivedCoreProperties.txt ucd/PropList.txt ucd/PropertyValueAliases.txt
	ucd/Scripts.txt ucd/ScriptExtensions.txt ucd/emoji/emoji-data.txt
	ucd/extracted/DerivedBinaryProperties.txt ucd/extracted/DerivedGeneralCategory.txt
	idna/IdnaTestV2.txt ucd/NormalizationTest.txt)
for path in "${paths[@]}"; do
	curl --fail --silent --show-error --location --retry 3 --remote-name \
		"https://www.unicode.org/Public/$wanted/$path"
done
if [ "$wanted" = "$version" ]; then
	shasum -a 256 --check "$sums"
else
	shasum -a 256 "${paths[@]##*/}" > "$sums"
	OLD="$version" NEW="$wanted" perl -pi -e 's/\Q$ENV{OLD}\E/$ENV{NEW}/g' \
		"$root/scripts/unicode.sh" "$root/data/README.md" "$root/docs/standards.md"
fi
cp IdnaTestV2.txt NormalizationTest.txt "$root/data/unicode/"
