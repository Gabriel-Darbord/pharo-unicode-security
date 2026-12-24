"
I cut the text of a Tonel file into sources: the comment of a class, its definition, the properties of each method, and each method with its first line. Each one knows its place in the file. The reader of Tonel does not tell the places, so I find them here; it reads the body of a method for me.

What does not look like Tonel is one last source, up to the end of the file, so nothing is left out.

```smalltalk
| code |
code := (SpoofTonelFile path: 'Foo.class.st' contents: 'Foo >> bar [
	^ 3
]') sources first.
code origin line. ""1""
```
"
Class {
	#name : 'SpoofTonelFile',
	#superclass : 'Object',
	#instVars : [
		'path',
		'contents',
		'stream',
		'line',
		'counted'
	],
	#category : 'UnicodeSecurity-Code-Reports',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Reports'
}

{ #category : 'instance creation' }
SpoofTonelFile class >> path: aString contents: anotherString [

	^ self new setPath: aString contents: anotherString
]

{ #category : 'private' }
SpoofTonelFile >> lineAt: index [
	"The sources come in the order of the file, so count from the last one."

	counted + 1 to: index - 1 do: [ :each |
			| character |
			character := contents at: each.
			(character = Character cr or: [ character = Character lf and: [ each = 1 or: [ (contents at: each - 1) ~= Character cr ] ] ])
				ifTrue: [ line := line + 1 ] ].
	counted := index - 1.
	^ line
]

{ #category : 'private' }
SpoofTonelFile >> moveAfterBody [

	[ (TonelSourceScanner on: stream) scan ]
		on: TonelParseError
		do: [ ^ false ].
	^ true
]

{ #category : 'private' }
SpoofTonelFile >> moveAfterProperties [
	"Tonel counts the braces too, also those in strings."

	| depth |
	depth := 0.
	[ stream atEnd ] whileFalse: [
			| character |
			character := stream next.
			character = ${ ifTrue: [ depth := depth + 1 ].
			character = $} ifTrue: [ depth := depth - 1 ].
			depth = 0 ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'private' }
SpoofTonelFile >> moveToBracket [
	"The properties of a method and the definition of a class start with a brace, and the body of a method with a square bracket."

	[ stream atEnd ] whileFalse: [
			('{[' includes: stream peek)
				ifTrue: [ ^ true ]
				ifFalse: [ stream next ] ].
	^ false
]

{ #category : 'private' }
SpoofTonelFile >> nextComment [
	"Tonel writes two double quotes for one that is in the comment."

	| start |
	stream next.
	start := stream position + 1.
	[ stream atEnd ] whileFalse: [
		stream next = $" ifTrue: [ (stream peekFor: $") ifFalse: [ ^ self sourceFrom: start to: stream position - 1 type: #comment ] ] ].
	^ self restFrom: start
]

{ #category : 'private' }
SpoofTonelFile >> nextSource [

	| start |
	stream peek = $" ifTrue: [ ^ self nextComment ].
	start := stream position + 1.
	self moveToBracket ifFalse: [ ^ self restFrom: start ].
	stream peek = ${ ifTrue: [
			^ self moveAfterProperties
				  ifTrue: [ self sourceFrom: start to: stream position type: #definition ]
				  ifFalse: [ self restFrom: start ] ].
	^ self moveAfterBody
		  ifTrue: [ self sourceFrom: start to: stream position type: #tonelMethod ]
		  ifFalse: [ self restFrom: start ]
]

{ #category : 'private' }
SpoofTonelFile >> restFrom: start [

	stream setToEnd.
	^ self sourceFrom: start to: contents size type: #code
]

{ #category : 'initialization' }
SpoofTonelFile >> setPath: aString contents: anotherString [

	path := aString.
	contents := anotherString
]

{ #category : 'private' }
SpoofTonelFile >> skipSpaces [
	"Only the four characters that Tonel writes between its parts. Any other one is in a source, so that it is checked."

	[ stream atEnd not and: [ #( 32 10 13 9 ) includes: stream peek asInteger ] ] whileTrue: [ stream next ]
]

{ #category : 'private' }
SpoofTonelFile >> sourceFrom: start to: stop type: aSymbol [

	^ SpoofCode on: (contents copyFrom: start to: stop) origin: (SpoofFilePlace path: path line: (self lineAt: start)) type: aSymbol
]

{ #category : 'accessing' }
SpoofTonelFile >> sources [

	stream := contents readStream.
	line := 1.
	counted := 0.
	^ Array streamContents: [ :out |
			  [
				  self skipSpaces.
				  stream atEnd ] whileFalse: [ out nextPut: self nextSource ] ]
]
