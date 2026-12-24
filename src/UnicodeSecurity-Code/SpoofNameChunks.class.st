"
I cut a name into its words, which section 5.1.2.1 of UTS #55 calls identifier chunks, and find the words that mix scripts without showing it.

```smalltalk
(SpoofNameChunks on: 'HTTPRequestHandler_v2') chunks. ""#('HTTP' 'Request' 'Handler' '_' 'v2')""
```

A programmer mixes scripts in one name on purpose: a Russian server has the name HTTP with a Russian word after it. This is no problem, because each word has one script. A word is confusing when it mixes scripts and when another word, in fewer scripts, looks the same: section 5.1.2.2.
"
Class {
	#name : 'SpoofNameChunks',
	#superclass : 'Object',
	#instVars : [
		'name',
		'characters'
	],
	#category : 'UnicodeSecurity-Code-Model',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpoofNameChunks class >> on: aString [

	^ self on: aString characters: SpoofCharacters current
]

{ #category : 'instance creation' }
SpoofNameChunks class >> on: aString characters: someCharacters [

	^ self new setName: aString characters: someCharacters
]

{ #category : 'accessing' }
SpoofNameChunks >> chunks [

	^ self intervals collect: [ :each | name copyFrom: each first to: each last ]
]

{ #category : 'accessing' }
SpoofNameChunks >> confusingIntervals [

	^ self intervals select: [ :each | self isConfusing: (name copyFrom: each first to: each last) ]
]

{ #category : 'accessing' }
SpoofNameChunks >> intervals [
	"Answer the places of the words in the name."

	| starts |
	name ifEmpty: [ ^ #(  ) ].
	starts := (2 to: name size) select: [ :index | self isBoundaryBefore: index ].
	^ #( 1 ) , starts with: (starts collect: [ :each | each - 1 ]) , { name size } collect: [ :start :stop | start to: stop ]
]

{ #category : 'testing' }
SpoofNameChunks >> isBoundaryBefore: index [
	"The rules CamelBoundary, HATBoundary and snake_boundary. A letter counts with the marks after it."

	| type previous |
	type := self typeAt: index.
	(self isMark: type) ifTrue: [ ^ false ].
	previous := self typeAt: (self placeOfLetterBefore: index).
	((self isPunctuation: type) or: [ self isPunctuation: previous ]) ifTrue: [ ^ true ].
	(type == #Lt and: [ (self isGreekAt: index) not ]) ifTrue: [ ^ true ].
	(#( Lu Lt ) includes: type) ifFalse: [ ^ false ].
	previous == #Ll ifTrue: [ ^ true ].
	(previous == #Lt and: [ (self isGreekAt: (self placeOfLetterBefore: index)) not ]) ifTrue: [ ^ true ].
	^ (self typeAt: (self placeOfLetterAfter: index)) == #Ll
]

{ #category : 'testing' }
SpoofNameChunks >> isConfusing: aChunk [
	"Section 5.1.2.2: the chunk mixes more scripts than the level highlyRestrictive allows, and another string looks the same, is safe, and has only one of its scripts. When there is no such string, a reader sees the mix.
	The standard takes the restriction level, which is also the last one for a character that is not for names. Such a character mixes nothing, and it is for another check, so I take the level of the scripts."

	| visible |
	aChunk isAsciiString ifTrue: [ ^ false ].
	visible := aChunk reject: [ :each | characters isIgnorable: each asInteger ].
	(#( asciiOnly singleScript highlyRestrictive ) includes: (SpoofName on: visible) scriptLevel) ifTrue: [ ^ false ].
	^ ((SpoofLookAlikes safe: visible characters: characters) exampleWithin: (self scriptsOf: visible)) isNotNil
]

{ #category : 'private' }
SpoofNameChunks >> isGreekAt: index [

	^ (characters scriptsOf: (name at: index) asInteger) includes: #Grek
]

{ #category : 'private' }
SpoofNameChunks >> isMark: aType [

	^ aType == #Mn or: [ aType == #Me ]
]

{ #category : 'private' }
SpoofNameChunks >> isPunctuation: aType [
	"Not #Po, which stands inside a word in some languages."

	^ #( Pc Pd Ps Pe Pi Pf ) includes: aType
]

{ #category : 'private' }
SpoofNameChunks >> placeOfLetterAfter: index [

	| place |
	place := index + 1.
	[ self isMark: (self typeAt: place) ] whileTrue: [ place := place + 1 ].
	^ place
]

{ #category : 'private' }
SpoofNameChunks >> placeOfLetterBefore: index [

	| place |
	place := index - 1.
	[ place > 1 and: [ self isMark: (self typeAt: place) ] ] whileTrue: [ place := place - 1 ].
	^ place
]

{ #category : 'private' }
SpoofNameChunks >> scriptsOf: aString [

	^ aString inject: SpoofScripts none into: [ :sum :each |
			  | own |
			  own := characters augmentedScriptsOf: each asInteger.
			  own isAll
				  ifTrue: [ sum ]
				  ifFalse: [ sum | own ] ]
]

{ #category : 'initialization' }
SpoofNameChunks >> setName: aString characters: someCharacters [

	name := aString.
	characters := someCharacters
]

{ #category : 'private' }
SpoofNameChunks >> typeAt: index [
	"Answer the general category, or nil outside the name."

	^ (index between: 1 and: name size) ifTrue: [ characters generalCategoryOf: (name at: index) asInteger ]
]
