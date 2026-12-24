"
I find the names and the signs that look like another name in the scope, or like a word of the syntax: section 5.1.1 of UTS #55.

At least one of the two names has a character that is not ASCII. Pairs such as l1 and ll are for `SpoofAsciiNameCheck`, which is off by default: a font for code shows the difference.
"
Class {
	#name : 'SpoofNameCheck',
	#superclass : 'SpoofCodeCheck',
	#category : 'UnicodeSecurity-Code-Checks',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Checks'
}

{ #category : 'accessing' }
SpoofNameCheck class >> rank [

	^ 20
]

{ #category : 'accessing' }
SpoofNameCheck class >> section [

	^ '5.1.1'
]

{ #category : 'private' }
SpoofNameCheck >> problemOf: aPart like: aName in: aCode [

	^ self
		  problem: #lookAlikeName
		  in: aCode
		  from: aPart start
		  to: aPart stop
		  reason: ('looks like the {1} {2}' format: {
					   (aPart kind == #sign
						    ifTrue: [ 'sign' ]
						    ifFalse: [ 'name' ]).
					   (SpoofCodeProblem visible: aName) })
]

{ #category : 'checking' }
SpoofNameCheck >> problemsIn: aCode [
	"Each name is told once, at its first place."

	| suspects own seen |
	suspects := aCode names , aCode signs reject: [ :each | each isAscii ].
	suspects ifEmpty: [ ^ #(  ) ].
	seen := Set new.
	own := SpoofScope reservedWords.
	aCode names do: [ :each | each isAscii ifTrue: [ own addName: each string ] ].
	^ Array streamContents: [ :stream |
			  (suspects sort: [ :a :b | a start <= b start ]) do: [ :part |
					  | name |
					  name := part string.
					  (seen includes: name) ifFalse: [
							  seen add: name.
							  ((own nameLike: name) ifNil: [ aCode scope nameLike: name ]) ifNotNil: [ :other |
								  stream nextPut: (self problemOf: part like: other in: aCode) ].
							  own addName: name ] ] ]
]
