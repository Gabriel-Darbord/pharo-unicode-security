#!/bin/sh
# Downloads the files of Unicode that this repository keeps, for one Unicode
# version, into data/<version>/. Only a change of Unicode version needs it.
#
#   scripts/fetch-unicode-data.sh 18.0.0
#
# Then write the tables again, in an image that has the group Tests:
#
#   (SpoofDataGenerator on: 'data/18.0.0' asFileReference) generate
set -eu

version=${1:?"usage: $0 <Unicode version, such as 18.0.0>"}
cd "$(dirname "$0")/.."

for file in \
	security/ReadMe.txt \
	security/IdentifierStatus.txt \
	security/IdentifierType.txt \
	security/confusables.txt \
	security/intentional.txt \
	ucd/CompositionExclusions.txt \
	ucd/DerivedCoreProperties.txt \
	ucd/IndicSyllabicCategory.txt \
	ucd/NormalizationTest.txt \
	ucd/PropList.txt \
	ucd/PropertyValueAliases.txt \
	ucd/ScriptExtensions.txt \
	ucd/Scripts.txt \
	ucd/UnicodeData.txt \
	ucd/extracted/DerivedJoiningType.txt
do
	mkdir -p "data/$version/$(dirname "$file")"
	curl --fail --silent --show-error --location \
		--output "data/$version/$file" \
		"https://www.unicode.org/Public/$version/$file"
done
curl --fail --silent --show-error --location \
	--output data/LICENSE.txt https://www.unicode.org/license.txt
