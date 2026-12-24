# Unicode security

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/Pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-unicode-security/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-unicode-security/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

Two names can look the same and be different: the Cyrillic letter U+0430 looks
like the Latin `a`, and some characters are not drawn at all. This library finds
such names and characters, in any text and in Pharo code.

It follows [UTS #39](https://www.unicode.org/reports/tr39/), Unicode Security
Mechanisms, and [UTS #55](https://www.unicode.org/reports/tr55/), Unicode Source
Code Handling, with the data of Unicode 18.0.0. It is written in Pharo only, and
needs no network and no data file.

## Example

```smalltalk
| fake |
fake := 'p' , 16r430 asCharacter asString , 'ypal'.
fake = 'paypal'. "false"
(SpoofComparison of: 'paypal' with: fake) isConfusable. "true"
(SpoofName on: fake) isSafe. "false"
(SpoofName on: fake) problems first description. "'U+0430 at 2: Cyrillic in a name that is mostly Latin'"
```

The same in code. This method seems to change `i`, and it changes another
variable:

```smalltalk
| code |
code := SpoofCode on: 'zero | i | i := 1. ' , 16r456 asCharacter asString , ' := 2'.
code problems first description. "'line 1: U+0456: looks like the name i'"
```

It finds the attacks of [Trojan Source](https://trojansource.codes/). Text in
Arabic, Hebrew, Greek, Russian or Japanese is normal, and stays quiet.

## Load

```smalltalk
Metacello new
	baseline: 'UnicodeSecurity';
	repository: 'github://Gabriel-Darbord/pharo-unicode-security:main/src';
	load
```

The group `Core` has only strings and names. The default group adds the check of
code, its critiques, a command, and a pane in the inspector.

## Check a project

From the command line, without loading its code:

```sh
pharo Pharo.image check-spoofing src
```

It writes the file and the line of each problem, and ends with the status 1 when
there is one. [In CI](docs/source-code.md#in-ci) has an example. In an image,
`SpoofReport onPackage: 'My-Package'` checks a package, and the browser shows the
problems as critiques. Nothing changes code by itself.

## What it does not cover

- A name can be safe and look like another one. The library says it when you give
  it the other names, or asks whether such names can exist.
- It compares characters, not words: `paypa1` and `paypal` are found, and
  `paypal-login` is not.
- The data is about common fonts. In your font two characters can look the same
  that the data does not have, or the other way round.
- It does not say who wrote a name, or why. Most findings in real code are
  mistakes: see [False alarms](docs/false-alarms.md).
- It does not draw code safely. The tools of Pharo still show it in the order of
  the characters.

## Documentation

- [Strings and names](docs/usage.md): look-alikes, safe names, large lists
- [Source code](docs/source-code.md): the checks, reports, critiques, the
  command, the inspector
- [False alarms](docs/false-alarms.md): what is told and is no attack, and what to
  do about it
- [Web addresses](docs/web-addresses.md): with pharo-whatwg-url
- [The standards](docs/standards.md): what they ask, and what is chosen here
- [Unicode data](docs/unicode-data.md): the files, and how to move to another
  version
- [Speed and memory](docs/speed.md): measures, and how to repeat them
- [Tests](docs/testing.md): the files of Unicode, ICU, and planted faults
- [Changelog](CHANGELOG.md)

## See also

- [pharo-bidi](https://github.com/Gabriel-Darbord/pharo-bidi) finds invisible and
  reordering characters. This library uses it for that, and for the order of
  Hebrew and Arabic.
- [pharo-unicode-segmentation](https://github.com/Gabriel-Darbord/pharo-unicode-segmentation)
  cuts a text into the characters that a person sees, into words and into lines.
- [pharo-whatwg-url](https://github.com/Gabriel-Darbord/pharo-whatwg-url) reads
  web addresses, with their international names.

## Licence

The code is under the [MIT licence](LICENSE). The files in `data/18.0.0` and the
tables made from them are data of Unicode, Inc., under the
[Unicode License V3](data/LICENSE.txt).
