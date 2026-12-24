#!/usr/bin/env bash
# Gets the files of Unicode 18.0.0 from which WhatwgUnicodeTableBuilder and
# WhatwgPatternTableBuilder write the tables, and checks that they are the ones
# of unicode.sha256.
#
#   scripts/unicode.sh <new directory>
#
# Then, in an image that has the group Tools:
#
#   WhatwgUnicodeTableBuilder buildFrom: '<new directory>' asFileReference.
#   WhatwgPatternTableBuilder buildFrom: '<new directory>' asFileReference
set -euo pipefail

version=18.0.0
sums="$(cd "$(dirname "$0")" && pwd)/unicode.sha256"
target="${1:?the directory for the files}"
mkdir -p "$target"
cd "$target"
for path in idna/IdnaMappingTable.txt ucd/UnicodeData.txt ucd/DerivedNormalizationProps.txt \
	ucd/extracted/DerivedBidiClass.txt ucd/extracted/DerivedJoiningType.txt \
	ucd/DerivedCoreProperties.txt ucd/PropList.txt ucd/PropertyValueAliases.txt \
	ucd/Scripts.txt ucd/ScriptExtensions.txt ucd/emoji/emoji-data.txt \
	ucd/extracted/DerivedBinaryProperties.txt ucd/extracted/DerivedGeneralCategory.txt; do
	curl --fail --silent --show-error --location --retry 3 --remote-name \
		"https://www.unicode.org/Public/$version/$path"
done
shasum -a 256 --check "$sums"
