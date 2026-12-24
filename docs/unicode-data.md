# Unicode data

## Files

`data/<version>/` holds the files that this project reads, unchanged, at the paths
they have under `https://www.unicode.org/Public/<version>/`. All are under the
Unicode License V3, in `data/LICENSE.txt`.

| What | File |
|---|---|
| What each character looks like | `security/confusables.txt` |
| Pairs that look the same on purpose | `security/intentional.txt` |
| Characters for names | `security/IdentifierStatus.txt`, `security/IdentifierType.txt` |
| Scripts | `ucd/Scripts.txt`, `ucd/ScriptExtensions.txt`, `ucd/PropertyValueAliases.txt` |
| Decompositions, classes of marks, categories, digits | `ucd/UnicodeData.txt`, `ucd/CompositionExclusions.txt` |
| Joiners | `ucd/extracted/DerivedJoiningType.txt`, `ucd/IndicSyllabicCategory.txt` |
| Characters that are not drawn, letters with a dot | `ucd/DerivedCoreProperties.txt`, `ucd/PropList.txt` |
| Tests | `ucd/NormalizationTest.txt` |

The order of Hebrew and Arabic and the mirrored characters come from pharo-bidi.

## The tables

An image needs none of these files. The generator writes what the library needs
into the method `SpoofData class>>packed`, as one string: compressed with gzip, in
base64. At its first use, `SpoofCharacters current` reads it. Characters with the
same properties share one record. [Speed and memory](speed.md) has the sizes.

`SpoofCharacters reset` forgets the tables. They come back when somebody asks.

## The generator

It is in the group `Generator`. This writes the methods again:

```smalltalk
(SpoofDataGenerator on: 'data/18.0.0' asFileReference) generate
```

A test reads the files again, in another way, and compares the answer of the image
for every code point.

## Moving to another version of Unicode

1. Move pharo-bidi to this version first, and change its commit in the baseline.
2. Download the files: `scripts/fetch-unicode-data.sh <version>`.
3. Run the generator on the new directory. It writes the version too.
4. Read the section "Modifications" of UTS #39 and of UTS #55.
5. Run the tests. Those that count the lines of a file need the new numbers.
6. Remove the directory of the old version, and change the version in the README
   and in these pages.
