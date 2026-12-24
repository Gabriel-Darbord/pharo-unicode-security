# Tests

Load the group `Tests` and run the package `UnicodeSecurity-Tests`:

```smalltalk
Metacello new
	baseline: 'UnicodeSecurity';
	repository: 'tonel://path/to/pharo-unicode-security/src';
	load: 'Tests'
```

The tests read `data/` and the pages of `docs/` from the repository that the package
was loaded from. When it is somewhere else, say where:

```smalltalk
SpoofDataFiles directory: 'path/to/pharo-unicode-security/data/18.0.0' asFileReference
```

## The files of Unicode

`SpoofDataTest` reads each file again, in another way than the generator. It checks
the answer for each line, and for every code point from U+0000 to U+10FFFF: a
character that no line names must have the default. It also counts the lines, so a
file that is cut short fails.

`SpoofNormalizerTest` runs all lines of `NormalizationTest.txt`.

## The examples of the standards

`SpoofSecurityMechanismsTest` has the examples of UTS #39 and
`SpoofSourceCodeHandlingTest` those of UTS #55, rewritten in Pharo. The name of a test
has the number of the section. [The standards](standards.md) says where the data and
the text differ.

## Trojan Source

`SpoofTrojanSourceTest` has the attacks of [the paper](https://trojansource.codes/),
rewritten in Pharo, after
[its repository](https://github.com/nickboucher/trojan-source) at the commit
`e3dc153fcf465f4a84424ea874ff39be29adb1f7`: a comment that hides code, code that is a
comment, a string that is longer than it looks, a name with a letter of another
script, and a name with an invisible character.

## ICU

The class `SpoofChecker` of ICU4J does the same work as the part for UTS #39. We
compared 100,000 random pairs with ICU4J 79.1. Its data is that of Unicode 18.0.0,
as here, so no character is left out.

Each pair is a real name of `scripts/compare/names.txt` and the same name with some
characters replaced, taken away or added. For both directions the skeletons and the
kind are compared, and for both names the restriction level and the number of
systems of digits.

Each difference was explained, and the test accepts only these causes. The numbers
are those of the seed 39. The seeds 1, 2, 3 and 4242 give no other cause:

| Answers that differ | Cause |
|--:|---|
| 975 levels, 330 kinds | ICU4J 79.1 does not have the script `Hntl`, Han with Latin, which UTS #39 has since 18.0.0. A name with Latin and Han is Highly Restrictive for ICU, and Single Script here. |
| 32 levels | ICU looks at each character as it is. Section 3.1 allows a character also when its other form is allowed. |
| None here, one level with the seed 4242 | Latin with digits that only a script which is not Recommended has together, such as U+09E6 and U+1040. ICU says Moderately Restrictive. Section 5.2 asks for a Recommended script there, so the name is Minimally Restrictive here. |
| 48 skeletons | The same characters in another order. A mark follows an invisible character, or the name has a control character that the bidirectional algorithm takes out. The standard leaves the place open. |

To repeat it, with another seed in the place of 39 if you want. A pair that has a new
cause makes the test fail, and the test shows it:

```sh
curl -fLO https://repo1.maven.org/maven2/com/ibm/icu/icu4j/79.1/icu4j-79.1.jar
java -cp icu4j-79.1.jar scripts/compare/SpoofCheckerCases.java build/cases.txt 100000 39
```

Then run `SpoofICUTest` in an image that was started with the environment variable
`SPOOF_CASES`, the path of this file. Without the variable the test is skipped. The
optional workflow of the repository does it for each change. Java is for this
comparison only.

## Planted faults

A test that cannot fail says nothing. `SpoofPlantedFaultTest` puts a fault in the
tables, in the mix of scripts and in the reordering, and checks that the comparison
or the tests above find each one.

## All code of an image

[False alarms](false-alarms.md) has the result for a fresh image of Pharo 14. This
does it again:

```smalltalk
SpoofReport onImage asText.
```

The CI runs the command `check-spoofing` on the code of this repository.

## Examples

`SpoofExamplesTest` runs the examples of the README, of these pages and of the class
comments, and compares what each line prints. The page
[Web addresses](web-addresses.md) needs pharo-whatwg-url, so the group `Tests` loads
it.
