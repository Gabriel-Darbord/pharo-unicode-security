"
I say which characters a name can have.

- `generalSecurity` is the General Security Profile of section 3.1 of UTS #39: the characters that people use to write the languages of today.
- `sourceCode` allows also the two joiners at the places where they change how a word looks, as section 5.1.3 of UTS #55 asks: see `SpoofJoiners`.

```smalltalk
| dollar |
dollar := (SpoofProfile generalSecurity) allow: '$'; yourself.
(SpoofName on: 'a$b' profile: dollar) isSafe. ""true""
(SpoofName on: 'a$b') isSafe. ""false""
```

`allow:` adds characters that the syntax of a language has in its names. Pharo needs none: the profile has the underscore and the colon.

UTS #39 asks to test a name as it is and in its other form: a letter with an accent is allowed when its two parts are, and the two parts when the letter is.
"
Class {
	#name : 'SpoofProfile',
	#superclass : 'Object',
	#instVars : [
		'characters',
		'exceptions',
		'allowsJoiners'
	],
	#category : 'UnicodeSecurity-Names',
	#package : 'UnicodeSecurity',
	#tag : 'Names'
}

{ #category : 'instance creation' }
SpoofProfile class >> characters: someCharacters allowsJoiners: aBoolean [

	^ self new setCharacters: someCharacters allowsJoiners: aBoolean
]

{ #category : 'instance creation' }
SpoofProfile class >> generalSecurity [

	^ self characters: SpoofCharacters current allowsJoiners: false
]

{ #category : 'instance creation' }
SpoofProfile class >> sourceCode [

	^ self characters: SpoofCharacters current allowsJoiners: true
]

{ #category : 'accessing' }
SpoofProfile >> allow: aString [
	"Allow each character of the string too."

	exceptions addAll: (aString asArray collect: [ :each | each asInteger ])
]

{ #category : 'accessing' }
SpoofProfile >> characters [

	^ characters
]

{ #category : 'testing' }
SpoofProfile >> isAllowed: aCodePoint [
	"Answer whether the character is allowed alone, as it is or as its parts."

	(self isAllowedAsIs: aCodePoint) ifTrue: [ ^ true ].
	(characters hasDecomposition: aCodePoint) ifFalse: [ ^ false ].
	^ ((SpoofNormalizer on: characters) decomposed: { aCodePoint }) allSatisfy: [ :each | self isAllowedAsIs: each ]
]

{ #category : 'private' }
SpoofProfile >> isAllowedAsIs: aCodePoint [

	^ (characters isAllowed: aCodePoint) or: [ exceptions includes: aCodePoint ]
]

{ #category : 'private' }
SpoofProfile >> isAllowedInCompositionAt: index of: aString [
	"A letter and its marks can make one allowed character."

	| first last |
	first := index.
	[ first > 1 and: [ characters isMark: (aString at: first) asInteger ] ] whileTrue: [ first := first - 1 ].
	last := index.
	[ last < aString size and: [ characters isMark: (aString at: last + 1) asInteger ] ] whileTrue: [ last := last + 1 ].
	first = last ifTrue: [ ^ false ].
	^ ((SpoofNormalizer on: characters) nfc: (aString copyFrom: first to: last)) allSatisfy: [ :each |
		  self isAllowed: each asInteger ]
]

{ #category : 'accessing' }
SpoofProfile >> misplacedJoinersIn: aString [
	"Answer the places of the joiners that change nothing one can see. A profile that has no joiners names them among the restricted characters."

	| joiners |
	allowsJoiners ifFalse: [ ^ #(  ) ].
	joiners := SpoofJoiners on: aString characters: characters.
	^ (1 to: aString size) select: [ :index |
		  (SpoofJoiners isJoiner: (aString at: index) asInteger) and: [ (joiners isGoodAt: index) not ] ]
]

{ #category : 'accessing' }
SpoofProfile >> restrictedIndicesIn: aString [
	"Answer the places of the characters that a name cannot have. The joiners that the profile allows are not among them, wherever they stand."

	^ (1 to: aString size) reject: [ :index |
			  | point |
			  point := (aString at: index) asInteger.
			  (self isAllowed: point) or: [
				  (allowsJoiners and: [ SpoofJoiners isJoiner: point ]) or: [ self isAllowedInCompositionAt: index of: aString ] ] ]
]

{ #category : 'initialization' }
SpoofProfile >> setCharacters: someCharacters allowsJoiners: aBoolean [

	characters := someCharacters.
	allowsJoiners := aBoolean.
	exceptions := Set new
]
