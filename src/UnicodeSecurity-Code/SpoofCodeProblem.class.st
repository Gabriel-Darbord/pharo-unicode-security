"
I am a place in Pharo code that can deceive a reader. I also know the code, the line, and the section of UTS #55 that asks for the check.

```smalltalk
| problem |
problem := (SpoofCode on: 'isAdmin' , 16r200B asCharacter asString , ' ^ true') problems first.
problem line. ""1""
problem section. ""'5.1.3'""
problem visibleSuspect. ""'U+200B'""
```
"
Class {
	#name : 'SpoofCodeProblem',
	#superclass : 'SpoofProblem',
	#instVars : [
		'code',
		'check'
	],
	#category : 'UnicodeSecurity-Code-Model',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Model'
}

{ #category : 'testing' }
SpoofCodeProblem class >> isVisible: aCharacter [

	^ aCharacter asInteger between: 32 and: 126
]

{ #category : 'converting' }
SpoofCodeProblem class >> visible: aString [
	"Answer the string with the code points of the characters that are not ASCII. The end of a long string is left out."

	(aString size = 1 and: [ (self isVisible: aString first) not ]) ifTrue: [
		^ 'U+' , (aString first asInteger printPaddedWith: $0 to: 4 base: 16) ].
	^ String streamContents: [ :stream |
			  (aString first: (aString size min: 40)) do: [ :each |
					  (self isVisible: each)
						  ifTrue: [ stream nextPut: each ]
						  ifFalse: [
								  stream nextPutAll: '{U+'.
								  each asInteger
									  printOn: stream
									  base: 16
									  length: 4
									  padded: true.
								  stream nextPut: $} ] ].
			  aString size > 40 ifTrue: [ stream nextPutAll: '...' ] ]
]

{ #category : 'accessing' }
SpoofCodeProblem >> check [

	^ check
]

{ #category : 'accessing' }
SpoofCodeProblem >> code [

	^ code
]

{ #category : 'accessing' }
SpoofCodeProblem >> description [

	^ 'line {1}: {2}: {3}' format: {
			  self line.
			  self visibleSuspect.
			  reason }
]

{ #category : 'testing' }
SpoofCodeProblem >> isAtSamePlaceAs: aProblem [

	^ start = aProblem start and: [ stop = aProblem stop ]
]

{ #category : 'accessing' }
SpoofCodeProblem >> line [
	"Answer the number of the line, as Pharo and the editors count them: CR, LF or both together end a line."

	| line |
	line := 1.
	1 to: start - 1 do: [ :index |
			| character |
			character := string at: index.
			(character = Character cr or: [ character = Character lf and: [ index = 1 or: [ (string at: index - 1) ~= Character cr ] ] ])
				ifTrue: [ line := line + 1 ] ].
	^ line
]

{ #category : 'accessing' }
SpoofCodeProblem >> origin [

	^ code origin
]

{ #category : 'printing' }
SpoofCodeProblem >> printOn: aStream [

	self origin ifNotNil: [ :origin |
			aStream
				print: origin;
				nextPutAll: ', ' ].
	aStream nextPutAll: self description
]

{ #category : 'accessing' }
SpoofCodeProblem >> section [
	"Answer the number of the section of UTS #55."

	^ check class section
]

{ #category : 'initialization' }
SpoofCodeProblem >> setCode: aCode check: aCheck [

	code := aCode.
	check := aCheck
]

{ #category : 'accessing' }
SpoofCodeProblem >> visibleSuspect [
	"Answer the suspicious part, written as `SpoofCodeProblem class>>visible:` does."

	^ self class visible: self suspect
]
