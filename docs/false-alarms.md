# False alarms

A finding says that something looks like something else. It does not say that
somebody wants to deceive you. In real code most findings are mistakes: a key of
another keyboard layout, or a character that came with a copied text.

## What to do with one

1. Look at the code points in the answer, not at the text.
2. If the character is a mistake, replace it.
3. If you need the character in a string, write its code point:
   `16r200B asCharacter`. A reader then sees it.
4. If it must stay, leave out the check or the file: `without:` and `exclude:` in a
   report, `--without` and `--exclude` for the command, or a ban of the rule in the
   browser.

## All the code of Pharo 14

All 776 packages of a fresh image of Pharo 14 (build 830) were checked: 149,075
definitions, comments and methods. There are 14 findings, and each was looked at:

| Findings | What it is | Right? |
|--:|---|---|
| 8 | a Latin `e` inside two Serbian words in Cyrillic, in sample texts | yes |
| 2 | the control character U+0005 inside a string | yes |
| 1 | a form feed, U+000C, between two lines of a method | yes |
| 2 | a comment that quotes code between pairs of apostrophes | no |
| 1 | a string of test data with one letter of each of several alphabets | no |

So 11 are right and 3 are wrong. "Right" means that the character is there and that
a reader cannot see it. None is an attack.

No finding is about the Arabic, Hebrew, Greek, Russian, Japanese and other texts of
the image. The tests also have comments in these languages, which stay quiet.

## Known false alarms

| What | Kind | Why it is told |
|---|---|---|
| `''code''` in a comment, when the code between does something | `#commentEnd` | Two apostrophes look like the end of a comment. Quote code in another way, such as with a backquote. |
| Test data with letters of many alphabets in one word | `#confusingWord` | Such a word mixes scripts, as a spoof does. |
| A name of one letter in Cyrillic or Greek, such as U+0445 | `#lookAlikeName` | The image has a message `x`. A formula in Greek letters can have this. |
| The Lithuanian letter i with a dot and an accent | `#hiddenMark` | The standard asks for it: a dot over i cannot be seen. |
| A name with a letter of a script that is no longer used, or a mathematical letter | `#restrictedCharacter` | Section 3.1 of UTS #39 does not allow it in names. `SpoofProfile>>allow:` adds a character for `SpoofName`. |
| The Kelvin sign, or an accent written as its own character | `#lookAlikeName` | It is the same text for Unicode. It is another name for Pharo, so it is told. |

## What stays quiet

These look strange and are normal, so they are not told:

- names that mix scripts at the start of a word, such as `HTTP` and then a Russian
  word;
- curved quotes in a comment;
- the joiners of Persian, Hindi and emoji, the variation selectors of emoji and Han
  characters, the direction marks in a string with Hebrew or Arabic;
- names in pure ASCII such as `l1` and `ll`. A font for code shows the
  difference, and `SpoofAsciiNameCheck` finds them if you want it.
