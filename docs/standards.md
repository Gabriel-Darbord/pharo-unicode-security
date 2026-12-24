# The standards

[UTS #39](https://www.unicode.org/reports/tr39/) (revision for Unicode 18.0.0) says
how to compare strings and what a safe name is.
[UTS #55](https://www.unicode.org/reports/tr55/) (revision 5) says what a tool for
source code should tell. Both leave some choices open. This page says what is chosen.

## UTS #39

| Section | What it asks | Here |
|---|---|---|
| 3.1 | the General Security Profile for names | `SpoofProfile generalSecurity`. A character is allowed when it is allowed in its composed or in its decomposed form. |
| 3.1.1 | joiners only where they change how a word looks | `SpoofJoiners`, with the contexts A1, A2 and B. Only `SpoofProfile sourceCode` allows them. |
| 4 | skeletons, for both directions | `SpoofSkeletonBuilder`. pharo-bidi gives the order. |
| 4 | the three kinds of confusable strings | `SpoofComparison>>kind` |
| 4.1, 4.2 | can another string look like this one? | `SpoofLookAlikes` |
| 5.1 | the scripts of a string | `SpoofScripts`, `SpoofName>>scripts` |
| 5.2 | restriction levels | `SpoofName>>restrictionLevel` |
| 5.3 | digits of several systems | `#mixedDigits` |
| 5.4 | marks that hide | `#repeatedMark`, `#manyMarks`, `#hiddenMark` |

### Choices

- **The level that is safe.** The standard names the levels and does not choose one.
  A name is safe here up to Highly Restrictive. `limit:` changes it.
- **Kinds.** For the standard, a pair of whole-script confusables is mixed-script
  too. `kind` answers the more exact one, and `isMixedScript` is true for both.
- **The same string.** By the definition a string is confusable with itself.
  `SpoofNameGroups` leaves out names that are the same text, also with an accent
  written in two ways.
- **Look-alikes with invisible characters.** Every string has such a look-alike,
  so `SpoofLookAlikes` does not count them.
- **Bopomofo.** The data of 18.0.0 does not allow its letters in names, so a name
  with one has the level Unrestricted.

### Where the text and the data differ

- The table 1a of section 5.1 gives U+3006 the scripts Han, Hiragana and
  Katakana. In `ScriptExtensions.txt` 18.0.0 it has only Han. The library follows
  the data, and a test keeps the example of the text.
- Section 5.4 says that the two forms of the Tamil "shri" are not in the data. The
  data of 18.0.0 has them, so they are found.
- 18.0.0 has a new script code, `Hntl`, for Han with Latin. So a string in Latin
  and Han has a single script.

## UTS #55

[Source code](source-code.md) has the check for each section. The choices are:

- **Names are compared as Pharo compares them** (5.1.1). Pharo does not normalize
  names. So two names that are the same text in two forms are two variables, and
  they are told.
- **Pure ASCII** (5.1.1). The standard allows to leave such pairs out by default.
  It is so here, and `SpoofAsciiNameCheck` finds them.
- **The scope** (5.1.1). A name is compared with the names in the same code, the
  words of the syntax, the variables of the class and its superclasses, and the
  classes, globals and messages of the image. A report adds the names of all its code.
  The standard calls this a diagnostic of type II.
- **Numbers.** Pharo reads a number and a name after it without a space as two parts.
  The name is told when it looks like ASCII, because the two then look like one word.
- **Words that mix scripts** (5.1.2). A name is cut at changes of case, digits,
  underscores and colons. A word is told when it mixes scripts and another word in
  fewer scripts looks the same. A restricted character alone mixes nothing: the
  check for the profile tells it.
- **Strings, symbols and characters.** The standard speaks of names. In Pharo a
  string or a symbol is often a key or a selector, so the checks for look-alikes,
  invisible characters and mixed words read them too. They do not read comments.
- **The end of a comment** (5.1.5). The standard sees no reason for a look-alike of
  the end of a comment. In Pharo this end is the double quote, and curved quotes
  are normal in a text. So it is told only when code follows that would do
  something.
- **Quotes in an example** (1.2.3). In a range such as the one of the standard
  between two Hebrew letters, the Pharo word `to:` keeps the order, so it is quiet.
  A literal array with the same letters has no such word, and is told.
- **Order of a line** (1.3.2, 5.1.6). Two parts from right to left with no Latin
  word between them change places on the screen. This is told when they are two
  parts of the code, such as a string and a comment.

### What is not done

- Section 4 asks an editor to show code in the right order. This library only tells.
- Section 5.2 has a conversion to plain text with direction marks. Pharo does not
  allow such marks between the words of code, so it is not possible.
- Section 3 is for those who design a language.
