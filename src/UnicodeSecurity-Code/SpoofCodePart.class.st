"
I am a part of Pharo code that can deceive a reader: a name, a sign, a comment or a literal.

My `kind` is one of these:

- `#name`: a variable, a class, a message, or one keyword of a message without its colon;
- `#number`: a number, up to the place where Pharo ends it. A name can follow without a space, as in `3factorial`;
- `#sign`: another character of the syntax, such as a parenthesis;
- `#comment` and `#string`: the text between the quotes, on all its lines;
- `#character`: the character after a dollar sign.

`SpoofCode>>parts` makes me. A name with a character that Pharo does not take in names, such as a zero width space, is one part all the same.
"
Class {
	#name : 'SpoofCodePart',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'source',
		'start',
		'stop'
	],
	#category : 'UnicodeSecurity-Code-Model',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpoofCodePart class >> kind: aSymbol in: aString from: start to: stop [

	^ self new
		  setKind: aSymbol
		  in: aString
		  from: start
		  to: stop
]

{ #category : 'testing' }
SpoofCodePart >> isAscii [

	start to: stop do: [ :index | (source at: index) asInteger > 127 ifTrue: [ ^ false ] ].
	^ true
]

{ #category : 'testing' }
SpoofCodePart >> isLiteral [

	^ kind == #string or: [ kind == #character ]
]

{ #category : 'accessing' }
SpoofCodePart >> kind [

	^ kind
]

{ #category : 'printing' }
SpoofCodePart >> printOn: aStream [

	aStream
		nextPutAll: kind;
		nextPutAll: ' from ';
		print: start;
		nextPutAll: ' to ';
		print: stop
]

{ #category : 'initialization' }
SpoofCodePart >> setKind: aSymbol in: aString from: first to: last [

	kind := aSymbol.
	source := aString.
	start := first.
	stop := last
]

{ #category : 'accessing' }
SpoofCodePart >> start [

	^ start
]

{ #category : 'accessing' }
SpoofCodePart >> stop [
	"The place before `start` when the part is empty."

	^ stop
]

{ #category : 'accessing' }
SpoofCodePart >> string [

	^ source copyFrom: start to: stop
]
