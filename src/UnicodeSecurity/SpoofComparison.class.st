"
I say whether two strings look alike, and in which way.

```smalltalk
| comparison |
comparison := SpoofComparison of: 'scope' with: (#( 16r455 16r441 16r43E 16r440 16r435 ) collect: #asCharacter as: String).
comparison isConfusable. ""true""
comparison kind. ""#wholeScript""
(SpoofComparison of: 'scope' with: 'scoop') isConfusable. ""false""
```

UTS #39 has three kinds, which my `kind` answers:

- `#singleScript`: one script has both strings, as with `modern` and `modem` in some fonts;
- `#wholeScript`: each string is in one script, but not in the same one;
- `#mixedScript`: at least one of the two mixes scripts, such as `paypal` with one letter in Cyrillic.

The standard counts the strings of the kind `#wholeScript` among the ones of mixed scripts too: `isMixedScript` is true for both kinds.

A string looks like itself. `isEquivalent` tells whether the two are the same text, perhaps written with other code points, which is no spoof.
"
Class {
	#name : 'SpoofComparison',
	#superclass : 'Object',
	#instVars : [
		'first',
		'second',
		'builder'
	],
	#category : 'UnicodeSecurity-Look-alikes',
	#package : 'UnicodeSecurity',
	#tag : 'Look-alikes'
}

{ #category : 'instance creation' }
SpoofComparison class >> of: aString with: anotherString [
	"The strings are in a text from left to right."

	^ self of: aString with: anotherString builder: SpoofSkeletonBuilder leftToRight
]

{ #category : 'instance creation' }
SpoofComparison class >> of: aString with: anotherString builder: aSkeletonBuilder [

	^ self new setFirst: aString second: anotherString builder: aSkeletonBuilder
]

{ #category : 'testing' }
SpoofComparison >> isConfusable [

	^ (builder skeletonOf: first) = (builder skeletonOf: second)
]

{ #category : 'testing' }
SpoofComparison >> isEquivalent [
	"Answer whether the two are canonically equivalent: the same text."

	| normalizer |
	normalizer := SpoofNormalizer on: builder characters.
	^ (normalizer nfd: first) = (normalizer nfd: second)
]

{ #category : 'testing' }
SpoofComparison >> isIntentional [
	"Answer whether the characters that differ are pairs of intentional.txt: they look the same in nearly every font, because they are meant to."

	| normalizer firstPoints secondPoints |
	self isEquivalent ifTrue: [ ^ false ].
	normalizer := SpoofNormalizer on: builder characters.
	firstPoints := (normalizer nfd: first) asArray.
	secondPoints := (normalizer nfd: second) asArray.
	firstPoints size = secondPoints size ifFalse: [ ^ false ].
	firstPoints
		with: secondPoints
		do: [ :one :other |
		(one = other or: [ builder characters isIntentional: one asInteger with: other asInteger ]) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'testing' }
SpoofComparison >> isMixedScript [

	^ #( mixedScript wholeScript ) includes: self kind
]

{ #category : 'testing' }
SpoofComparison >> isSingleScript [

	^ self kind = #singleScript
]

{ #category : 'testing' }
SpoofComparison >> isWholeScript [

	^ self kind = #wholeScript
]

{ #category : 'accessing' }
SpoofComparison >> kind [
	"Answer one of the kinds of my comment, or nil when the strings do not look alike."

	| firstScripts secondScripts |
	self isConfusable ifFalse: [ ^ nil ].
	firstScripts := builder characters resolvedScriptsOf: first.
	secondScripts := builder characters resolvedScriptsOf: second.
	(firstScripts intersects: secondScripts) ifTrue: [ ^ #singleScript ].
	^ (firstScripts isEmpty or: [ secondScripts isEmpty ])
		  ifTrue: [ #mixedScript ]
		  ifFalse: [ #wholeScript ]
]

{ #category : 'printing' }
SpoofComparison >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	first printOn: aStream.
	aStream space.
	second printOn: aStream.
	aStream nextPut: $)
]

{ #category : 'initialization' }
SpoofComparison >> setFirst: aString second: anotherString builder: aSkeletonBuilder [

	first := aString.
	second := anotherString.
	builder := aSkeletonBuilder
]
