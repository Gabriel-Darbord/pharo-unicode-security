"
I know the names that a name in the code could be taken for.

```smalltalk
| scope |
scope := SpoofScope image.
scope nameLike: 's' , 16r435 asCharacter asString , 'lf'. ""'self'""
scope nameLike: 'self'. ""nil""
```

- `reservedWords` has only the words and the signs of the syntax of Pharo.
- `image` has also the classes, the global variables and the messages of the image.

`addNamesOf:` adds the names of a piece of code. A report does this for all the code that it checks: section 5.1.1 of UTS #55 calls this a diagnostic of type II.

Pharo compares names by their characters, without a normalization. So two names that are the same text in two forms, such as K and the Kelvin sign, are two names, and I find them.
"
Class {
	#name : 'SpoofScope',
	#superclass : 'Object',
	#instVars : [
		'characters',
		'builder',
		'names',
		'hasImage',
		'asciiPrototypes'
	],
	#category : 'UnicodeSecurity-Code-Model',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpoofScope class >> image [

	^ self new
		  addImage;
		  yourself
]

{ #category : 'instance creation' }
SpoofScope class >> reservedWords [

	^ self new
]

{ #category : 'adding' }
SpoofScope >> addImage [
	"Compare with the names of the image too."

	hasImage := true
]

{ #category : 'adding' }
SpoofScope >> addName: aString [

	(names at: (builder skeletonOf: aString) ifAbsentPut: [ OrderedCollection new: 1 ]) in: [ :same |
		(same includes: aString) ifFalse: [ same add: aString ] ]
]

{ #category : 'adding' }
SpoofScope >> addNamesOf: aCode [

	aCode names do: [ :each | self addName: each string ]
]

{ #category : 'private' }
SpoofScope >> asciiPrototypes [
	"Answer the characters that the skeleton of a name in ASCII can have."

	^ asciiPrototypes ifNil: [
		  asciiPrototypes := (33 to: 126) flatCollect: [ :each | builder skeletonOf: each asCharacter asString ] as: Set ]
]

{ #category : 'testing' }
SpoofScope >> hasName: aString [

	^ (names at: (builder skeletonOf: aString) ifAbsent: [ ^ false ]) includes: aString
]

{ #category : 'private' }
SpoofScope >> imageNamesDo: aBlock [
	"Give the block the names in ASCII of the classes, the global variables and the messages. A keyword message gives its keywords."

	| check |
	check := [ :each | (each isNotEmpty and: [ each isAsciiString ]) ifTrue: [ aBlock value: each ] ].
	self class environment keysDo: [ :each | check value: each asString ].
	Symbol selectorTable do: [ :each |
			each ifNotNil: [
					(each includes: $:)
						ifTrue: [ ($: split: each) do: check ]
						ifFalse: [ check value: each asString ] ] ]
]

{ #category : 'initialization' }
SpoofScope >> initialize [

	super initialize.
	characters := SpoofCharacters current.
	builder := SpoofSkeletonBuilder leftToRight.
	names := Dictionary new.
	hasImage := false.
	self reservedWords do: [ :each | self addName: each ]
]

{ #category : 'testing' }
SpoofScope >> isAsciiSkeleton: aString [

	^ aString allSatisfy: [ :each | self asciiPrototypes includes: each ]
]

{ #category : 'testing' }
SpoofScope >> looksAscii: aString [
	"Answer whether a string in ASCII can look the same."

	| skeleton |
	skeleton := builder skeletonOf: aString.
	^ skeleton isNotEmpty and: [ self isAsciiSkeleton: skeleton ]
]

{ #category : 'accessing' }
SpoofScope >> nameLike: aString [
	"Answer another name that looks the same, or nil. A name in ASCII comes first."

	| skeleton same |
	skeleton := builder skeletonOf: aString.
	skeleton ifEmpty: [ ^ nil ].
	same := (names at: skeleton ifAbsent: [ #(  ) ]) copyWithout: aString.
	same detect: [ :each | each isAsciiString ] ifFound: [ :each | ^ each ].
	hasImage ifTrue: [ (self nameOfImageWithSkeleton: skeleton except: aString) ifNotNil: [ :found | ^ found ] ].
	^ same ifEmpty: [ nil ] ifNotEmpty: [ same first ]
]

{ #category : 'private' }
SpoofScope >> nameOfImageWithSkeleton: skeleton except: aString [
	"There are many names in an image, and only a few names in the code that are not ASCII. So no table is made. Most words of another alphabet have a letter that looks like none of ASCII, and need no search. For the others, the first character of the skeleton is enough to leave out most names."

	(self isAsciiSkeleton: skeleton) ifFalse: [ ^ nil ].
	self imageNamesDo: [ :each |
			((characters prototypeOf: each first asInteger) first = skeleton first and: [
				 each ~= aString and: [ (builder skeletonOf: each) = skeleton ] ]) ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'accessing' }
SpoofScope >> reservedWords [
	"The signs count too: a letter or a sign that looks like one of them can hide the syntax."

	^ #( 'self' 'super' 'nil' 'true' 'false' 'thisContext' 'thisProcess' )
	  , ('!"#$%&''()*+,-./:;<=>?@[\]^`{|}~' asArray collect: [ :each | each asString ])
]
