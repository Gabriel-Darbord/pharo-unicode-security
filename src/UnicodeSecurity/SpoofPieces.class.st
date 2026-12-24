"
I know which characters give which part of a skeleton: `confusables.txt` read from its end to its beginning. `SpoofCharacters` makes me when `SpoofLookAlikes` asks for me.

```smalltalk
(SpoofCharacters current pieces at: 1 in: #( 97 )) size > 5. ""true""
```

Of the characters with the same target, the same scripts and the same answer to `isAllowed`, I keep one. The scripts of a look-alike do not depend on which one is taken.
"
Class {
	#name : 'SpoofPieces',
	#superclass : 'Object',
	#instVars : [
		'characters',
		'pieces',
		'allowedParts'
	],
	#category : 'UnicodeSecurity-Look-alikes',
	#package : 'UnicodeSecurity',
	#tag : 'Look-alikes'
}

{ #category : 'instance creation' }
SpoofPieces class >> on: someCharacters [

	^ self new setCharacters: someCharacters
]

{ #category : 'initialization' }
SpoofPieces >> add: aPiece to: aCollection [

	(aCollection anySatisfy: [ :each | each canReplace: aPiece ]) ifFalse: [ aCollection add: aPiece ]
]

{ #category : 'accessing' }
SpoofPieces >> at: index in: someCodePoints [
	"Answer the pieces that stand for the skeleton from this place on, the allowed ones first. A character without a line in confusables.txt stands for itself."

	| codePoint found |
	codePoint := someCodePoints at: index.
	found := (pieces at: codePoint ifAbsent: [ #(  ) ]) select: [ :each | each isAt: index in: someCodePoints ].
	(characters hasPrototype: codePoint) ifFalse: [ found := { (self pieceFor: codePoint target: { codePoint }) } , found ].
	^ (found select: [ :each | each isAllowed ]) , (found reject: [ :each | each isAllowed ])
]

{ #category : 'initialization' }
SpoofPieces >> collectAllowedParts [
	"A mark that is not allowed alone can be a part of an allowed letter."

	| normalizer |
	normalizer := SpoofNormalizer on: characters.
	allowedParts := Set new.
	characters decompositionsDo: [ :codePoint :parts |
		(characters isAllowed: codePoint) ifTrue: [ allowedParts addAll: (normalizer decomposed: parts) ] ]
]

{ #category : 'accessing' }
SpoofPieces >> pieceFor: aCodePoint target: someCodePoints [

	^ SpoofPiece
		  codePoint: aCodePoint
		  target: someCodePoints
		  scripts: (characters augmentedScriptsOf: aCodePoint)
		  isAllowed: ((characters isAllowed: aCodePoint) or: [ allowedParts includes: aCodePoint ])
]

{ #category : 'initialization' }
SpoofPieces >> setCharacters: someCharacters [
	"The pieces are kept by the first code point of their targets."

	characters := someCharacters.
	self collectAllowedParts.
	pieces := Dictionary new.
	characters prototypesDo: [ :source :target |
			(characters hasDecomposition: source) ifFalse: [
				self add: (self pieceFor: source target: target) to: (pieces at: target first ifAbsentPut: [ OrderedCollection new ]) ] ]
]
