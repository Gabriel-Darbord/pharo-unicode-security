"
I tell whether an invisible joiner in a string changes how the string looks. Persian and some languages of India need these two characters to write common words:

- U+200C, zero width non-joiner;
- U+200D, zero width joiner.

At any other place nobody sees them, and two names that look the same are different. Section 3.1.1.1 of UTS #39 gives the contexts in which they are good, A1, A2 and B.

```smalltalk
(SpoofJoiners on: 'V' , 16r200C asCharacter asString , 'ersion') isGoodAt: 2. ""false""
```

The contexts are defined for a string in the form C. I put the string in this form first. The joiners do not change their order in it, so I count them.
"
Class {
	#name : 'SpoofJoiners',
	#superclass : 'Object',
	#instVars : [
		'characters',
		'string',
		'points'
	],
	#category : 'UnicodeSecurity-Names',
	#package : 'UnicodeSecurity',
	#tag : 'Names'
}

{ #category : 'testing' }
SpoofJoiners class >> isJoiner: aCodePoint [

	^ aCodePoint = 16r200C or: [ aCodePoint = 16r200D ]
]

{ #category : 'instance creation' }
SpoofJoiners class >> on: aString [

	^ self on: aString characters: SpoofCharacters current
]

{ #category : 'instance creation' }
SpoofJoiners class >> on: aString characters: someCharacters [

	^ self new setString: aString characters: someCharacters
]

{ #category : 'contexts' }
SpoofJoiners >> breaksConjunctAt: place [
	"The context A2: the joiner stands after a letter with a virama and before a letter. The virama is the sign that joins two consonants in the scripts of India."

	| first last |
	first := self startOfConjunctBefore: place.
	first = 0 ifTrue: [ ^ false ].
	last := place + 1.
	[ last <= self points size and: [ self isReorderedMarkAt: last ] ] whileTrue: [ last := last + 1 ].
	^ last <= self points size and: [ (self isLetterAt: last) and: [ self isInOneScriptFrom: first to: last ] ]
]

{ #category : 'contexts' }
SpoofJoiners >> breaksConnectionAt: place [
	"The context A1: the joiner stands between two letters that would be connected, as in Arabic."

	| first |
	place = self points size ifTrue: [ ^ false ].
	first := place - 1.
	[ first > 0 and: [ (self joiningTypeAt: first) == #T ] ] whileTrue: [ first := first - 1 ].
	^ first > 0 and: [
			  (#( L D ) includes: (self joiningTypeAt: first)) and: [
				  (#( R D ) includes: (self joiningTypeAt: place + 1)) and: [ self isInOneScriptFrom: first to: place + 1 ] ] ]
]

{ #category : 'testing' }
SpoofJoiners >> isGoodAt: index [
	"Answer whether the joiner at this place of the string changes how the string looks."

	| place |
	place := self placeOf: index.
	^ (self points at: place) = 16r200C
		  ifTrue: [ (self breaksConnectionAt: place) or: [ self breaksConjunctAt: place ] ]
		  ifFalse: [ self makesConjunctAt: place ]
]

{ #category : 'private' }
SpoofJoiners >> isInOneScriptFrom: first to: last [
	"All three contexts ask this."

	^ ((first to: last) inject: SpoofScripts all into: [ :sum :index | sum & (characters scriptsOf: (self points at: index)) ])
		  isNotEmpty
]

{ #category : 'private' }
SpoofJoiners >> isLetterAt: index [

	^ characters isLetter: (self points at: index)
]

{ #category : 'private' }
SpoofJoiners >> isReorderedMarkAt: index [

	| point |
	point := self points at: index.
	^ (characters generalCategoryOf: point) == #Mn and: [ (characters combiningClassOf: point) ~= 0 ]
]

{ #category : 'private' }
SpoofJoiners >> isViramaAt: index [

	^ (characters combiningClassOf: (self points at: index)) = 9
]

{ #category : 'private' }
SpoofJoiners >> joiningTypeAt: index [

	^ characters joiningTypeOf: (self points at: index)
]

{ #category : 'contexts' }
SpoofJoiners >> makesConjunctAt: place [
	"The context B: the joiner stands after a letter with a virama, and no vowel sign comes next."

	| first |
	first := self startOfConjunctBefore: place.
	first = 0 ifTrue: [ ^ false ].
	(place < self points size and: [ characters isDependentVowel: (self points at: place + 1) ]) ifTrue: [ ^ false ].
	^ self isInOneScriptFrom: first to: place
]

{ #category : 'private' }
SpoofJoiners >> placeOf: index [
	"Answer the place of this joiner in the form C."

	| count |
	count := (string first: index) count: [ :each | self class isJoiner: each asInteger ].
	self points withIndexDo: [ :each :place |
			(self class isJoiner: each) ifTrue: [ count := count - 1 ].
			count = 0 ifTrue: [ ^ place ] ].
	^ self error: 'There is no joiner at this place.'
]

{ #category : 'private' }
SpoofJoiners >> points [
	"Answer the code points of the string in the form C."

	^ points ifNil: [ points := ((SpoofNormalizer on: characters) nfc: string) asArray collect: [ :each | each asInteger ] ]
]

{ #category : 'initialization' }
SpoofJoiners >> setString: aString characters: someCharacters [

	string := aString.
	characters := someCharacters
]

{ #category : 'private' }
SpoofJoiners >> startOfConjunctBefore: place [
	"Answer the place of the letter that has a virama before this place, or 0. Marks may stand on both sides of the virama."

	| index |
	index := place - 1.
	[ index > 0 and: [ (self isReorderedMarkAt: index) and: [ (self isViramaAt: index) not ] ] ] whileTrue: [ index := index - 1 ].
	(index > 0 and: [ self isViramaAt: index ]) ifFalse: [ ^ 0 ].
	index := index - 1.
	[ index > 0 and: [ (characters generalCategoryOf: (self points at: index)) == #Mn ] ] whileTrue: [ index := index - 1 ].
	^ (index > 0 and: [ self isLetterAt: index ])
		  ifTrue: [ index ]
		  ifFalse: [ 0 ]
]
