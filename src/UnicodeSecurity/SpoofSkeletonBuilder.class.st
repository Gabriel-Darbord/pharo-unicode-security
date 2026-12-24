"
I make the skeleton of a string, as section 4 of UTS #39 defines it. Two strings look alike when they have the same skeleton. The word of the standard is confusable.

```smalltalk
| builder |
builder := SpoofSkeletonBuilder leftToRight.
(builder skeletonOf: 'paypal') = (builder skeletonOf: 'p' , 16r430 asCharacter asString , 'ypal'). ""true""
builder skeletonOf: 'modern'. ""'rnodern'""
```

A skeleton is only good for a comparison. Do not show it, and do not keep it: another version of Unicode gives another skeleton.

Letters of Hebrew and Arabic are shown from right to left, so the order on the screen depends on the direction of the text around them. `leftToRight` is for a string in a text such as source code, and `rightToLeft` for one in a Hebrew or Arabic text. With `firstStrong`, the first letter of the string tells the direction. The library pharo-bidi finds the order.
"
Class {
	#name : 'SpoofSkeletonBuilder',
	#superclass : 'Object',
	#instVars : [
		'characters',
		'normalizer',
		'level'
	],
	#category : 'UnicodeSecurity-Look-alikes',
	#package : 'UnicodeSecurity',
	#tag : 'Look-alikes'
}

{ #category : 'instance creation' }
SpoofSkeletonBuilder class >> firstStrong [
	"The first letter tells the direction, in each paragraph."

	^ self level: nil
]

{ #category : 'instance creation' }
SpoofSkeletonBuilder class >> leftToRight [

	^ self level: 0
]

{ #category : 'instance creation' }
SpoofSkeletonBuilder class >> level: anIntegerOrNil [

	^ self level: anIntegerOrNil characters: SpoofCharacters current
]

{ #category : 'instance creation' }
SpoofSkeletonBuilder class >> level: anIntegerOrNil characters: someCharacters [

	^ self new setLevel: anIntegerOrNil characters: someCharacters
]

{ #category : 'instance creation' }
SpoofSkeletonBuilder class >> rightToLeft [

	^ self level: 1
]

{ #category : 'accessing' }
SpoofSkeletonBuilder >> characters [

	^ characters
]

{ #category : 'accessing' }
SpoofSkeletonBuilder >> internalSkeletonOf: aString [
	"Answer the skeleton of the string in the order of its characters, without a look at directions."

	| prototypes |
	prototypes := OrderedCollection new: aString size * 2.
	(normalizer decomposed: (aString asArray collect: [ :each | each asInteger ])) do: [ :each |
		(characters isIgnorable: each) ifFalse: [ characters prototypeOf: each do: [ :code | prototypes add: code ] ] ].
	^ (normalizer decomposed: prototypes) collect: [ :each | each asCharacter ] as: String
]

{ #category : 'private' }
SpoofSkeletonBuilder >> isMarkOrIgnorable: aCharacter [

	^ (characters isMark: aCharacter asInteger) or: [ characters isIgnorable: aCharacter asInteger ]
]

{ #category : 'initialization' }
SpoofSkeletonBuilder >> setLevel: anIntegerOrNil characters: someCharacters [

	level := anIntegerOrNil.
	characters := someCharacters.
	normalizer := SpoofNormalizer on: someCharacters
]

{ #category : 'accessing' }
SpoofSkeletonBuilder >> skeletonOf: aString [
	"Answer what UTS #39 calls the bidiSkeleton of the string. Without a letter from right to left, the order does not change."

	| paragraphs |
	aString isWideString ifFalse: [ level = 1 ifFalse: [ ^ self internalSkeletonOf: aString ] ].
	paragraphs := (BidiText on: aString level: level) paragraphs.
	(paragraphs allSatisfy: [ :each | each isPlain ]) ifTrue: [ ^ self internalSkeletonOf: aString ].
	^ self internalSkeletonOf: (String streamContents: [ :stream | paragraphs do: [ :each | self writeParagraph: each on: stream ] ])
]

{ #category : 'private' }
SpoofSkeletonBuilder >> writeParagraph: aParagraph on: aStream [
	"Write the characters in the order in which they are shown. `BidiLine>>visualString` leaves out more characters than UTS #39 does, such as the control characters."

	aParagraph line runs do: [ :run |
			run isRightToLeft
				ifTrue: [ self writeRightToLeft: run of: aParagraph string on: aStream ]
				ifFalse: [ aStream nextPutAll: run string ] ]
]

{ #category : 'private' }
SpoofSkeletonBuilder >> writeRightToLeft: aRun of: aString on: aStream [
	"The rules L3 and L4 of UAX #9: a mark stays after its letter, and a bracket is mirrored. What is not drawn cannot stand between a letter and its mark."

	| last |
	last := aRun stop.
	aRun stop to: aRun start by: -1 do: [ :index |
			((self isMarkOrIgnorable: (aString at: index)) and: [ index > aRun start ]) ifFalse: [
					aStream nextPut: ((BidiCharacters current mirrorOf: (aString at: index)) ifNil: [ aString at: index ]).
					index + 1 to: last do: [ :mark | aStream nextPut: (aString at: mark) ].
					last := index - 1 ] ]
]
