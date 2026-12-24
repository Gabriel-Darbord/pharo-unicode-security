# Strings and names

There are four questions, and a class for each:

| Question | Class |
|---|---|
| Do these two strings look alike? | `SpoofComparison` |
| Is this name safe, without knowing other names? | `SpoofName` |
| Which of my many names look alike? | `SpoofNameGroups` |
| Can somebody make a name that looks like mine? | `SpoofLookAlikes` |

The examples write the unusual characters as code points, so that you see them.

## Two strings

```smalltalk
| cyrillic |
cyrillic := #( 16r455 16r441 16r43E 16r440 16r435 ) collect: #asCharacter as: String.
(SpoofComparison of: 'scope' with: cyrillic) isConfusable. "true"
(SpoofComparison of: 'scope' with: cyrillic) kind. "#wholeScript"
(SpoofComparison of: 'modern' with: 'rnodern') kind. "#singleScript"
(SpoofComparison of: 'scope' with: 'scoop') kind. "nil"
```

The kind is one of those of UTS #39:

- `#singleScript`: one script has both strings;
- `#wholeScript`: each string has one script, and not the same one;
- `#mixedScript`: at least one of the two mixes scripts.

A string looks like itself. `isEquivalent` is true when the two are the same text,
perhaps with an accent written in another way.

### Hebrew and Arabic

The order on the screen of a string with such letters depends on the text around
it. `SpoofComparison` takes a text from left to right, as in code. For another
text, give the builder of the skeletons:

```smalltalk
| builder |
builder := SpoofSkeletonBuilder rightToLeft.
(SpoofComparison of: 'scope' with: 'scoop' builder: builder) isConfusable. "false"
```

`firstStrong` lets the first letter of each string choose.

### The skeleton

Two strings look alike when they have the same skeleton:

```smalltalk
SpoofSkeletonBuilder leftToRight skeletonOf: 'modern'. "'rnodern'"
```

Use a skeleton only for a comparison. Do not show it, and do not store it: the
next version of Unicode gives another one.

## A safe name

```smalltalk
| name |
name := SpoofName on: 'p' , 16r430 asCharacter asString , 'ypal'.
name isSafe. "false"
name problems first kind. "#mixedScripts"
name problems first start. "2"
name problems first codePoints. "#('U+0430')"
name problems first reason. "'Cyrillic in a name that is mostly Latin'"
```

A problem has one of these kinds:

| Kind | What is wrong |
|---|---|
| `#restrictedCharacter` | the character is not for names |
| `#joiner` | an invisible joiner that changes nothing at this place |
| `#mixedScripts` | a script that the rest of the name does not use |
| `#mixedDigits` | digits of two number systems |
| `#repeatedMark` | the same mark two times on a letter |
| `#manyMarks` | more than four marks on a letter |
| `#hiddenMark` | a mark that cannot be seen on this letter |

### How strict

`restrictionLevel` answers how much a name mixes scripts:

```smalltalk
SpoofName levels. "#(#asciiOnly #singleScript #highlyRestrictive #moderatelyRestrictive #minimallyRestrictive #unrestricted)"
(SpoofName on: 'paypal') restrictionLevel. "#asciiOnly"
```

A name is safe up to `#highlyRestrictive`: there Latin mixes only with the scripts
of Chinese, Japanese and Korean. `limit:` takes another level.

### Other characters

The profile says which characters a name can have. Your syntax may need more:

```smalltalk
| profile |
profile := SpoofProfile generalSecurity
	allow: '$';
	yourself.
(SpoofName on: 'a$b') isSafe. "false"
(SpoofName on: 'a$b' profile: profile) isSafe. "true"
```

## Many names

```smalltalk
| names |
names := SpoofNameGroups new.
names addAll: #( 'modern' 'modem' 'scope' 'rnodern' ).
names lookAlikes. "#(#('modern' 'modem' 'rnodern'))"
names lookAlikesOf: 'modern'. "#('modem' 'rnodern')"
```

No name is compared with each other name, so a list of 100,000 names is no
problem: see [Speed and memory](speed.md). Use it when somebody chooses a user
name: ask `lookAlikesOf:` before you accept it.

## Names that you do not know

A name can be safe, in one script, and still look like yours:

```smalltalk
| lookAlikes |
lookAlikes := SpoofLookAlikes safe: 'scope'.
lookAlikes hasWholeScript. "true"
(lookAlikes scripts includes: #Cyrl). "true"
(SpoofComparison of: 'scope' with: (lookAlikes exampleIn: #Cyrl)) isConfusable. "true"
(SpoofName on: (lookAlikes exampleIn: #Cyrl)) isSafe. "true"
((SpoofLookAlikes safe: 'fly') scripts includes: #Cyrl). "false"
```

`safe:` counts only the characters that a safe name can have. `of:` counts all of
them, and then nearly every name has look-alikes.
