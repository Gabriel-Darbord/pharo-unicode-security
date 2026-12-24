"
I am something suspicious in a string: which characters, where, and why.

```smalltalk
| problem |
problem := (SpoofName on: 'p' , 16r430 asCharacter asString , 'ypal') problems first.
problem kind. ""#mixedScripts""
problem start. ""2""
problem codePoints. ""#('U+0430')""
problem description. ""'U+0430 at 2: Cyrillic in a name that is mostly Latin'""
```

My kind is a symbol, so that a program can choose what it wants to know. The class that found me lists its kinds.

I write code points and not the characters, which would look harmless. I do not know the names of the characters: this list alone would be larger than all the tables of this library.
"
Class {
	#name : 'SpoofProblem',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'string',
		'start',
		'stop',
		'reason'
	],
	#category : 'UnicodeSecurity-Names',
	#package : 'UnicodeSecurity',
	#tag : 'Names'
}

{ #category : 'instance creation' }
SpoofProblem class >> kind: aSymbol in: aString from: start to: stop reason: anotherString [

	^ self new
		  setKind: aSymbol
		  string: aString
		  start: start
		  stop: stop
		  reason: anotherString
]

{ #category : 'accessing' }
SpoofProblem >> codePoints [
	"Answer the code points of the suspicious part, written as in U+0430."

	^ self suspect asArray collect: [ :each | 'U+' , (each asInteger printPaddedWith: $0 to: 4 base: 16) ]
]

{ #category : 'accessing' }
SpoofProblem >> description [

	^ '{1} at {2}: {3}' format: {
			  (' ' join: self codePoints).
			  start.
			  reason }
]

{ #category : 'accessing' }
SpoofProblem >> kind [

	^ kind
]

{ #category : 'printing' }
SpoofProblem >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self description;
		nextPut: $)
]

{ #category : 'accessing' }
SpoofProblem >> reason [

	^ reason
]

{ #category : 'initialization' }
SpoofProblem >> setKind: aSymbol string: aString start: aStart stop: aStop reason: anotherString [

	kind := aSymbol.
	string := aString.
	start := aStart.
	stop := aStop.
	reason := anotherString
]

{ #category : 'accessing' }
SpoofProblem >> start [

	^ start
]

{ #category : 'accessing' }
SpoofProblem >> stop [

	^ stop
]

{ #category : 'accessing' }
SpoofProblem >> string [
	"Answer the whole string."

	^ string
]

{ #category : 'accessing' }
SpoofProblem >> suspect [
	"Answer the suspicious part of the string."

	^ string copyFrom: start to: stop
]
