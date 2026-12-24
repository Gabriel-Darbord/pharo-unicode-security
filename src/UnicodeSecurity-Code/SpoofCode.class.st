"
I check a piece of Pharo code for characters that make it look different from what it is, as UTS #55 asks.

```smalltalk
| code |
code := SpoofCode on: 'zero | i | i := 1. ' , 16r456 asCharacter asString , ' := 2'.
code problems size. ""1""
code problems first description. ""'line 1: U+0456: looks like the name i'""
```

`on:` takes a method or an expression, which needs not compile. `onMethod:` and `onCommentOf:` take code of the image, `onDefinition:` the definition of a class.

Each kind of problem has a class, a subclass of `SpoofCodeCheck`. `without:` turns one off and `with:` turns one on:

```smalltalk
(SpoofCode on: 'l1 := ll')
	with: SpoofAsciiNameCheck;
	problems.
```

I change nothing. Text in Arabic or Hebrew is no problem by itself.
"
Class {
	#name : 'SpoofCode',
	#superclass : 'Object',
	#instVars : [
		'source',
		'origin',
		'type',
		'checks',
		'scope',
		'parts'
	],
	#category : 'UnicodeSecurity-Code-Model',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpoofCode class >> on: aString [
	"The string is a method, or code such as in a Playground. It needs not compile."

	^ self new setSource: aString origin: nil type: #code
]

{ #category : 'instance creation' }
SpoofCode class >> on: aString origin: anObject type: aSymbol [
	"The type is `#code`, `#comment` for a text without code, or `#definition` for the definition of a class, whose strings are names. The origin says where the source comes from."

	^ self new setSource: aString origin: anObject type: aSymbol
]

{ #category : 'instance creation' }
SpoofCode class >> onCommentOf: aClass [

	^ self new setSource: (aClass comment ifNil: [ '' ]) asString origin: aClass type: #comment
]

{ #category : 'instance creation' }
SpoofCode class >> onDefinition: aClass [

	^ self new setSource: aClass definitionString asString origin: aClass type: #definition
]

{ #category : 'instance creation' }
SpoofCode class >> onMethod: aCompiledMethod [

	^ self new setSource: aCompiledMethod sourceCode asString origin: aCompiledMethod type: #code
]

{ #category : 'accessing' }
SpoofCode >> checks [

	^ checks
]

{ #category : 'accessing' }
SpoofCode >> checks: someChecks [

	checks := someChecks
]

{ #category : 'private' }
SpoofCode >> collectParts [

	| text atoms index |
	text := self scannedSource.
	atoms := (BidiCodeScanner on: text) atoms.
	index := 1.
	^ Array streamContents: [ :stream |
			  [ index <= atoms size ] whileTrue: [
					  | last |
					  last := (self isQuote: (atoms at: index))
						          ifTrue: [ self lastAtomOfText: index in: atoms ]
						          ifFalse: [ self lastAtomOfName: index in: atoms ].
					  stream nextPut: (self partFrom: (atoms at: index) to: (atoms at: last)).
					  index := last + 1 ] ]
]

{ #category : 'accessing' }
SpoofCode >> comments [

	^ self parts select: [ :each | each kind == #comment ]
]

{ #category : 'accessing' }
SpoofCode >> declaredNames [
	"Answer the names that other sources can use: all names of a definition, and the message of a method."

	self isComment ifTrue: [ ^ #(  ) ].
	self isDefinition ifTrue: [ ^ self names collect: [ :each | each string ] ].
	^ self messageNames
]

{ #category : 'initialization' }
SpoofCode >> initialize [

	super initialize.
	checks := SpoofCodeCheck default.
	scope := SpoofScope reservedWords
]

{ #category : 'testing' }
SpoofCode >> isAscii [

	^ source isAsciiString
]

{ #category : 'testing' }
SpoofCode >> isComment [

	^ type == #comment
]

{ #category : 'testing' }
SpoofCode >> isDefinition [

	^ type == #definition
]

{ #category : 'testing' }
SpoofCode >> isKeyword: aPart [

	^ aPart stop < source size and: [ (source at: aPart stop + 1) = $: ]
]

{ #category : 'private' }
SpoofCode >> isPieceOfName: anAtom [

	| point characters |
	anAtom kind == #word ifTrue: [ ^ true ].
	anAtom start = anAtom stop ifFalse: [ ^ false ].
	point := (source at: anAtom start) asInteger.
	point > 127 ifFalse: [ ^ false ].
	characters := SpoofCharacters current.
	^ (characters isIgnorable: point) or: [
			  (characters isMark: point) or: [
				  (characters isLetter: point) or: [ #( Nd Nl Pc ) includes: (characters generalCategoryOf: point) ] ] ]
]

{ #category : 'private' }
SpoofCode >> isQuote: anAtom [

	^ anAtom kind == #sign and: [ anAtom start = anAtom stop and: [ '''"' includes: (self scannedSource at: anAtom start) ] ]
]

{ #category : 'private' }
SpoofCode >> kindOfNameFrom: start to: stop [
	"Invisible characters alone are no name."

	((source at: start) between: $0 and: $9) ifTrue: [ ^ #number ].
	start to: stop do: [ :index | (SpoofCharacters current isIgnorable: (source at: index) asInteger) ifFalse: [ ^ #name ] ].
	^ #sign
]

{ #category : 'private' }
SpoofCode >> lastAtomOfName: index in: atoms [
	"The scanner cuts a name at a character that Pharo does not take in names, such as an accent or an invisible character. Put the pieces together. A colon ends the name."

	| last |
	last := index.
	(self isPieceOfName: (atoms at: index)) ifFalse: [ ^ index ].
	[
		last < atoms size and: [
				(atoms at: last) stop + 1 = (atoms at: last + 1) start and: [
					(source at: (atoms at: last) stop) ~= $: and: [ self isPieceOfName: (atoms at: last + 1) ] ] ] ] whileTrue: [
		last := last + 1 ].
	^ last
]

{ #category : 'private' }
SpoofCode >> lastAtomOfText: index in: atoms [
	"Answer the place of the atom that is the closing quote, or of the last atom when the text has no end."

	index + 1 to: atoms size do: [ :each | (atoms at: each) kind == #sign ifTrue: [ ^ each ] ].
	^ atoms size
]

{ #category : 'accessing' }
SpoofCode >> literals [
	"Answer the strings and the characters."

	^ self parts select: [ :each | each isLiteral ]
]

{ #category : 'private' }
SpoofCode >> messageNames [
	"Answer the first name, or the keywords of the first line."

	| first part |
	first := self placeOfMessage.
	part := self parts at: first ifAbsent: [ ^ #(  ) ].
	part kind == #name ifFalse: [ ^ #(  ) ].
	(self isKeyword: part) ifFalse: [ ^ { part string } ].
	^ Array streamContents: [ :stream |
			  first to: self parts size by: 2 do: [ :index |
					  part := self parts at: index.
					  (part kind == #name and: [ self isKeyword: part ]) ifFalse: [ ^ stream contents ].
					  stream nextPut: part string ] ]
]

{ #category : 'private' }
SpoofCode >> nameFrom: start to: stop [

	| end |
	end := (stop > start and: [ (source at: stop) = $: ])
		       ifTrue: [ stop - 1 ]
		       ifFalse: [ stop ].
	^ SpoofCodePart
		  kind: (self kindOfNameFrom: start to: end)
		  in: source
		  from: start
		  to: end
]

{ #category : 'accessing' }
SpoofCode >> names [

	^ self parts select: [ :each | each kind == #name ]
]

{ #category : 'accessing' }
SpoofCode >> origin [
	"Answer the method, the class or the place in a file that the source comes from, or nil."

	^ origin
]

{ #category : 'accessing' }
SpoofCode >> partAt: index [
	"Answer the part that has this place, or nil."

	^ self parts detect: [ :each | index between: each start and: each stop ] ifNone: [ nil ]
]

{ #category : 'private' }
SpoofCode >> partFrom: first to: last [

	(self isQuote: first) ifTrue: [ ^ self textFrom: first to: last ].
	(self isPieceOfName: first) ifTrue: [ ^ self nameFrom: first start to: last stop ].
	^ first stop > first start
		  ifTrue: [
				  SpoofCodePart
					  kind: #character
					  in: source
					  from: first start + 1
					  to: first stop ]
		  ifFalse: [
				  SpoofCodePart
					  kind: #sign
					  in: source
					  from: first start
					  to: first stop ]
]

{ #category : 'accessing' }
SpoofCode >> parts [

	^ parts ifNil: [
			  parts := self isComment
				           ifTrue: [
						           { (SpoofCodePart
							            kind: #comment
							            in: source
							            from: 1
							            to: source size) } ]
				           ifFalse: [ self collectParts ] ]
]

{ #category : 'private' }
SpoofCode >> placeOfMessage [
	"In a Tonel file, the name of the class and two signs come before the message."

	type == #tonelMethod ifFalse: [ ^ 1 ].
	^ (self parts findFirst: [ :each | each kind == #sign and: [ (source at: each start) = $> ] ]) + 2
]

{ #category : 'accessing' }
SpoofCode >> problems [
	"Answer the problems in the order of the source. Of two checks that name the same characters, the first one is told."

	| found isAscii |
	found := OrderedCollection new.
	isAscii := self isAscii.
	checks do: [ :check |
			(isAscii and: [ check needsOtherThanAscii ]) ifFalse: [
				(check problemsIn: self) do: [ :each |
					(found anySatisfy: [ :other | other isAtSamePlaceAs: each ]) ifFalse: [ found add: each ] ] ] ].
	^ found asArray sort: [ :a :b | a start <= b start ]
]

{ #category : 'accessing' }
SpoofCode >> scannedSource [
	"The strings of a definition are names. With spaces for the quotes, the scanner takes them for names."

	^ self isDefinition
		  ifTrue: [ source copyReplaceAll: '''' with: ' ' ]
		  ifFalse: [ source ]
]

{ #category : 'accessing' }
SpoofCode >> scope [

	^ scope
]

{ #category : 'accessing' }
SpoofCode >> scope: aScope [
	"Take the names that the names of the code are compared with."

	scope := aScope
]

{ #category : 'initialization' }
SpoofCode >> setSource: aString origin: anObject type: aSymbol [

	source := aString.
	origin := anObject.
	type := aSymbol
]

{ #category : 'accessing' }
SpoofCode >> signs [

	^ self parts select: [ :each | each kind == #sign ]
]

{ #category : 'accessing' }
SpoofCode >> source [

	^ source
]

{ #category : 'private' }
SpoofCode >> textFrom: first to: last [
	"The last atom is the closing quote. A text without an end goes on to the end of the source."

	| kind stop |
	kind := (source at: first start) = $"
		        ifTrue: [ #comment ]
		        ifFalse: [ #string ].
	stop := (last ~~ first and: [ self isQuote: last ])
		        ifTrue: [ last start - 1 ]
		        ifFalse: [ source size ].
	^ SpoofCodePart
		  kind: kind
		  in: source
		  from: first start + 1
		  to: stop
]

{ #category : 'accessing' }
SpoofCode >> unusualNames [
	"Answer the names and the signs that are not ASCII, in the order of the source."

	self isAscii ifTrue: [ ^ #(  ) ].
	^ self parts select: [ :each | (each kind == #name or: [ each kind == #sign ]) and: [ each isAscii not ] ]
]

{ #category : 'accessing' }
SpoofCode >> with: aCheckClass [

	self without: aCheckClass.
	checks := checks copyWith: aCheckClass new
]

{ #category : 'accessing' }
SpoofCode >> without: aCheckClass [

	checks := checks reject: [ :each | each class == aCheckClass ]
]
