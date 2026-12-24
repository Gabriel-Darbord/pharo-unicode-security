# Source code

`SpoofCode` checks a piece of Pharo code. `SpoofReport` checks many. Nothing here
changes code.

```smalltalk
| code problem |
code := SpoofCode on: 'isAdmin' , 16r200B asCharacter asString , ' ^ true'.
problem := code problems first.
problem kind. "#restrictedCharacter"
problem line. "1"
problem visibleSuspect. "'U+200B'"
problem section. "'5.1.3'"
```

`section` is the section of [UTS #55](https://www.unicode.org/reports/tr55/) that
asks for the check. The code needs not compile.

## The checks

Each check is a class. `without:` turns it off, `with:` turns it on.

| Class | Section | What it finds |
|---|---|---|
| `SpoofReorderingCheck` | 5.1.6 | a line that is shown in another order, and an invisible character between the words of the code |
| `SpoofLineEndCheck` | 1.2.1 | a character that ends a line for some editors and not for Pharo |
| `SpoofNameCheck` | 5.1.1 | a name that looks like another one in the scope, or like `self` or `:=`, or like a part of the number before it |
| `SpoofProfileCheck` | 5.1.3 | a character that is not for names, and digits of two systems in a name or a number |
| `SpoofChunkCheck` | 5.1.2 | a word in a name that mixes scripts and does not show it |
| `SpoofInvisibleCheck` | 1.2.3 | an invisible character in a string, a symbol or a character |
| `SpoofLiteralCheck` | 5.1.1 | two strings or characters that look alike |
| `SpoofTextCheck` | 5.1.2 | a word in a string that mixes scripts and does not show it |
| `SpoofCommentEndCheck` | 5.1.5 | a comment that seems to end before some code |
| `SpoofAsciiNameCheck` | 5.1.1 | names such as `l1` and `ll`. Off by default |

```smalltalk
| code |
code := SpoofCode on: 'l1 := ll'.
code problems size. "0"
code with: SpoofAsciiNameCheck.
code problems size. "1"
```

Pharo ends a number at the first character that cannot be in it, and takes digits of
all scripts. So `1e5` with a Cyrillic letter is a message to 1, and `1` with the Bengali
digit four, which looks like 8, is 14. Both are told:

```smalltalk
(SpoofCode on: 'foo ^ 1' , 16r435 asCharacter asString , '5') problems first kind. "#lookAlikeNumber"
(SpoofCode on: 'foo ^ 1' , 16r9EA asCharacter asString) problems first kind. "#mixedDigits"
```

A text in Arabic or Hebrew is normal in a comment and in a string. The checks tell
of it only when it changes the order of something else.

## A report

```smalltalk
(SpoofReport onPackage: 'UnicodeSecurity') problems. "#()"
```

- `onPackage:` and `onPackages:` check the definitions, the comments and the
  methods of packages.
- `onImage` checks all the code of the image. This takes some time: see
  [Speed and memory](speed.md).
- `onDirectory:` checks Tonel files, without loading them. `exclude:` leaves
  files out.

`problems` answers the problems, and `asText` a line for each one:

```smalltalk
(SpoofReport onDirectory: 'src' asFileReference)
	exclude: #( '*-Tests/*' );
	asText.
```

A name is compared with the variables of its class, also those of the superclasses,
with the classes, the globals and the messages of the image, and with the names of
all the code in the report.

## In the browser

The package `UnicodeSecurity-Critiques` has four rules for the critiques of the
browser: names, strings and characters, ends of lines and comments, and the
definition and the comment of a class. A line in another order is the rule of
pharo-bidi, which is loaded too. Each rule can be turned off in the settings of
Pharo or banned for a method, as other rules.

## In the inspector

Inspect a string that has an invisible character: the pane "Hidden characters"
lists each one with its place, its code point, its short name, and whether the
text needs it. An emoji of a family needs its joiners, and a Persian word its
non-joiner. The pane is absent when there is nothing to show.

`SpoofInvisibles` answers the same in a program:

```smalltalk
| string |
string := 'admin' , 16r200B asCharacter asString.
(SpoofInvisibles on: string) intervals. "{(6 to: 6)}"
(SpoofInvisibles on: string) nameAt: 6. "'ZWSP'"
```

## From the command line

```sh
pharo Pharo.image check-spoofing src
pharo Pharo.image check-spoofing src --exclude '*-Tests/*' --without SpoofTextCheck
```

A line of the answer has the path, the line, the suspicious part with its code
points, the reason and the kind:

```
src/Foo/Foo.class.st:8: s{U+0435}lf: looks like the name self (lookAlikeName)
1 problem in 3 sources.
```

- The code is not loaded, so none of it runs.
- You can give several folders, or one file.
- The value of an option stands after a space. Commas separate several values.
- The status is 0 when all is well. It is 1 when there is a problem, when a file is
  not in UTF-8, when there is no file to check, and when an argument is wrong.

The names are compared with those of the image that runs the command. Load the
projects that yours needs into it, if you want their names too. This also gives the
variables of a superclass that is not in your files.

## In CI

This is a job of GitHub Actions. It needs an image with the group `Command`:

```yaml
  spoofing:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - run: curl -fsSL https://get.pharo.org/64/140+vm | bash
      - run: |
          ./pharo Pharo.image eval --save "Metacello new
            baseline: 'UnicodeSecurity';
            repository: 'github://Gabriel-Darbord/pharo-unicode-security:main/src';
            load: 'Command'"
      - run: ./pharo Pharo.image check-spoofing src
```

Put a commit in the place of `main`, so that a change of this library does not
change your checks. [The CI of this repository](../.github/workflows/ci.yml) runs
the command on its own code.
