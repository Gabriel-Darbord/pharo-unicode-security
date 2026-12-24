"
I map some code points to one or more code points each, such as a character to its prototype in `confusables.txt`.

I take little memory: `codePoints` has the sources in ascending order, and `starts` and `sizes` say which part of `pool` belongs to each. Equal parts are kept once. A lookup is a binary search, so ask `SpoofCharacters` first whether there is something to find.
"
Class {
	#name : 'SpoofMappings',
	#superclass : 'Object',
	#instVars : [
		'codePoints',
		'starts',
		'sizes',
		'pool'
	],
	#category : 'UnicodeSecurity-Data',
	#package : 'UnicodeSecurity',
	#tag : 'Data'
}

{ #category : 'instance creation' }
SpoofMappings class >> readFrom: aStream [
	"Read what the comment of SpoofData describes."

	| codePoint |
	codePoint := 0.
	^ self withAll: ((1 to: (BidiData readIntegerFrom: aStream)) collect: [ :each |
				   codePoint := codePoint + (BidiData readIntegerFrom: aStream).
				   codePoint -> (BidiData readIntegersFrom: aStream) ])
]

{ #category : 'instance creation' }
SpoofMappings class >> withAll: someAssociations [
	"Each association goes from a code point to a collection of code points. They are in the order of their keys."

	^ self new setAssociations: someAssociations
]

{ #category : 'enumerating' }
SpoofMappings >> at: aCodePoint do: aBlock [
	"Give the block each code point that this one is mapped to. A code point without a mapping gives none."

	| index start |
	index := self indexOf: aCodePoint.
	index = 0 ifTrue: [ ^ self ].
	start := starts at: index.
	start to: start + (sizes at: index) - 1 do: [ :each | aBlock value: (pool at: each) ]
]

{ #category : 'accessing' }
SpoofMappings >> at: aCodePoint ifAbsent: aBlock [

	| index |
	index := self indexOf: aCodePoint.
	index = 0 ifTrue: [ ^ aBlock value ].
	^ self valueAtIndex: index
]

{ #category : 'private' }
SpoofMappings >> indexOf: aCodePoint [
	"Answer 0 when there is no mapping."

	| low high middle found |
	low := 1.
	high := codePoints size.
	[ low <= high ] whileTrue: [
			middle := low + high // 2.
			found := codePoints at: middle.
			found = aCodePoint ifTrue: [ ^ middle ].
			found < aCodePoint
				ifTrue: [ low := middle + 1 ]
				ifFalse: [ high := middle - 1 ] ].
	^ 0
]

{ #category : 'enumerating' }
SpoofMappings >> keysAndValuesDo: aBlock [

	codePoints withIndexDo: [ :each :index | aBlock value: each value: (self valueAtIndex: index) ]
]

{ #category : 'initialization' }
SpoofMappings >> setAssociations: someAssociations [

	| places all |
	codePoints := WordArray new: someAssociations size.
	starts := DoubleByteArray new: someAssociations size.
	sizes := ByteArray new: someAssociations size.
	places := Dictionary new.
	all := OrderedCollection new.
	someAssociations withIndexDo: [ :each :index |
			codePoints at: index put: each key.
			starts at: index put: (places at: each value asArray ifAbsentPut: [
						 all addAll: each value.
						 all size - each value size + 1 ]).
			sizes at: index put: each value size ].
	pool := WordArray withAll: all
]

{ #category : 'accessing' }
SpoofMappings >> size [

	^ codePoints size
]

{ #category : 'private' }
SpoofMappings >> valueAtIndex: anIndex [

	| start |
	start := starts at: anIndex.
	^ (pool copyFrom: start to: start + (sizes at: anIndex) - 1) asArray
]
