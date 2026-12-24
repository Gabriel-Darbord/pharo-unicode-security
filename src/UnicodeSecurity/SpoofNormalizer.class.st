"
I write a string in the normalization forms D and C of UAX #15. In the form D, a letter with an accent is a letter and an accent. In the form C, it is one character when there is one.

```smalltalk
(SpoofNormalizer new nfd: 'é') size. ""2""
(SpoofNormalizer new nfc: (SpoofNormalizer new nfd: 'é')) = 'é'. ""true""
```

UTS #39 needs the form D to compare strings, and both forms to know whether a name has only allowed characters.
"
Class {
	#name : 'SpoofNormalizer',
	#superclass : 'Object',
	#instVars : [
		'characters'
	],
	#category : 'UnicodeSecurity-Data',
	#package : 'UnicodeSecurity',
	#tag : 'Data'
}

{ #category : 'instance creation' }
SpoofNormalizer class >> on: someCharacters [
	"The characters are a SpoofCharacters. Without this message, I use the current one."

	^ self new setCharacters: someCharacters
]

{ #category : 'private' }
SpoofNormalizer >> composed: someCodePoints [
	"A mark joins the last character that is not a mark, unless a mark of the same class or of a higher one stands between."

	| result starter lastClass |
	result := OrderedCollection new: someCodePoints size.
	starter := 0.
	lastClass := 0.
	someCodePoints do: [ :each |
			| class composite |
			class := characters combiningClassOf: each.
			composite := (starter > 0 and: [ starter = result size or: [ lastClass ~= 0 and: [ lastClass < class ] ] ]) ifTrue: [
				             self compositionOf: (result at: starter) with: each ].
			composite ifNotNil: [ result at: starter put: composite ] ifNil: [
					result add: each.
					class = 0 ifTrue: [ starter := result size ].
					lastClass := class ] ].
	^ result
]

{ #category : 'private' }
SpoofNormalizer >> compositionOf: aCodePoint with: anotherCodePoint [

	((aCodePoint between: 16r1100 and: 16r1112) and: [ anotherCodePoint between: 16r1161 and: 16r1175 ]) ifTrue: [
		^ 16rAC00 + (aCodePoint - 16r1100 * 588) + (anotherCodePoint - 16r1161 * 28) ].
	((aCodePoint between: 16rAC00 and: 16rD7A3) and: [
		 aCodePoint - 16rAC00 \\ 28 = 0 and: [ anotherCodePoint between: 16r11A8 and: 16r11C2 ] ]) ifTrue: [
		^ aCodePoint + anotherCodePoint - 16r11A7 ].
	^ characters compositionOf: aCodePoint with: anotherCodePoint
]

{ #category : 'private' }
SpoofNormalizer >> decompose: aCodePoint into: aCollection [
	"The file gives one step, so what comes out is decomposed again."

	(aCodePoint between: 16rAC00 and: 16rD7A3) ifTrue: [ ^ self decomposeHangul: aCodePoint - 16rAC00 into: aCollection ].
	(aCodePoint >= 16rC0 and: [ characters hasDecomposition: aCodePoint ])
		ifTrue: [ characters decompositionOf: aCodePoint do: [ :each | self decompose: each into: aCollection ] ]
		ifFalse: [ aCollection add: aCodePoint ]
]

{ #category : 'private' }
SpoofNormalizer >> decomposeHangul: anIndex into: aCollection [
	"A syllable is a leading consonant, a vowel and at times a trailing consonant. Section 3.12 of the Unicode Standard numbers them."

	aCollection
		add: 16r1100 + (anIndex // 588);
		add: 16r1161 + (anIndex \\ 588 // 28).
	anIndex \\ 28 > 0 ifTrue: [ aCollection add: 16r11A7 + (anIndex \\ 28) ]
]

{ #category : 'normalizing' }
SpoofNormalizer >> decomposed: someCodePoints [
	"Answer the code points of the form D, in an ordered collection."

	| result |
	result := OrderedCollection new: someCodePoints size + 8.
	someCodePoints do: [ :each | self decompose: each into: result ].
	self reorder: result.
	^ result
]

{ #category : 'initialization' }
SpoofNormalizer >> initialize [

	super initialize.
	characters := SpoofCharacters current
]

{ #category : 'normalizing' }
SpoofNormalizer >> nfc: aString [

	aString isAsciiString ifTrue: [ ^ aString ].
	^ self stringOf: (self composed: (self decomposed: (aString asArray collect: [ :each | each asInteger ])))
]

{ #category : 'normalizing' }
SpoofNormalizer >> nfd: aString [
	"A string of ASCII is in both forms already."

	aString isAsciiString ifTrue: [ ^ aString ].
	^ self stringOf: (self decomposed: (aString asArray collect: [ :each | each asInteger ]))
]

{ #category : 'private' }
SpoofNormalizer >> reorder: aCollection [
	"Sort each sequence of marks by their combining classes. Marks of one class keep their order."

	2 to: aCollection size do: [ :index |
			| codePoint class place |
			codePoint := aCollection at: index.
			class := characters combiningClassOf: codePoint.
			class = 0 ifFalse: [
					place := index.
					[ place > 1 and: [ (characters combiningClassOf: (aCollection at: place - 1)) > class ] ] whileTrue: [
							aCollection at: place put: (aCollection at: place - 1).
							place := place - 1 ].
					aCollection at: place put: codePoint ] ]
]

{ #category : 'initialization' }
SpoofNormalizer >> setCharacters: someCharacters [

	characters := someCharacters
]

{ #category : 'private' }
SpoofNormalizer >> stringOf: someCodePoints [

	^ someCodePoints collect: [ :each | Character value: each ] as: String
]
