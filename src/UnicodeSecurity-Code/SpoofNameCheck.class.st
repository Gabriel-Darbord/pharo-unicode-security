"
I find the names and the signs that look like another name in the scope, or like a word of the syntax: section 5.1.1 of UTS #55.

At least one of the two names has a character that is not ASCII. Pairs such as l1 and ll are for `SpoofAsciiNameCheck`, which is off by default: a font for code shows the difference.

The names in the scope are those in the code, the variables of its class, and those of a `SpoofScope`. I tell also of a name that looks like a part of the number before it: Pharo reads `1e5` with a Cyrillic letter as a message to 1.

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

{ #category : 'testing' }
SpoofNameCheck >> isInNumber: aPart of: aCode [
	"A name that starts with a digit of another script is no number for Pharo."

	^ (aCode numberBefore: aPart) isNotNil or: [
		  (SpoofCharacters current generalCategoryOf: (aCode source at: aPart start) asInteger) == #Nd ]
]

{ #category : 'private' }
SpoofNameCheck >> numberProblemOf: aPart in: aCode [

	^ self
		  problem: #lookAlikeNumber
		  in: aCode
		  from: aPart start
		  to: aPart stop
		  reason: ((aCode numberBefore: aPart)
				   ifNil: [ 'looks like a number, and is none' ]
				   ifNotNil: [ :number |
				   'looks like a part of the number {1}, and is a name after it' format: { (SpoofCodeProblem visible: number string) } ])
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
	"When a name is in two of these, the first one is told."

	^ (self problemsOfUnusualNamesIn: aCode) , (self problemsOfAsciiNamesIn: aCode) , (self problemsOfNumbersIn: aCode)
]

{ #category : 'private' }
SpoofNameCheck >> problemsOfAsciiNamesIn: aCode [
	"A name in ASCII can look like a variable of the class that is not. When the code has both, the variable is told already."

	| others variables |
	others := aCode names collect: [ :each | each string ] as: Set.
	variables := aCode unusualVariables reject: [ :each | others includes: each ].
	variables ifEmpty: [ ^ #(  ) ].
	variables := SpoofNameGroups new
		             addAll: variables;
		             yourself.
	^ Array streamContents: [ :stream |
			  aCode names do: [ :part |
					  (part isAscii and: [ others includes: part string ]) ifTrue: [
							  others remove: part string.
							  (variables lookAlikesOf: part string) ifNotEmpty: [ :found |
								  stream nextPut: (self problemOf: part like: found first in: aCode) ] ] ] ]
]

{ #category : 'private' }
SpoofNameCheck >> problemsOfNumbersIn: aCode [
	"Tell once of a name that a reader takes for a number, or for a part of the number before it. Pharo reads 1 and a Cyrillic letter that looks like e as a message to 1."

	| seen |
	aCode isDefinition ifTrue: [ ^ #(  ) ].
	seen := Set new.
	^ Array streamContents: [ :stream |
			  aCode unusualNames do: [ :each |
					  (each kind == #name and: [ (self isInNumber: each of: aCode) and: [ aCode scope looksAscii: each string ] ]) ifTrue: [
							  (seen includes: each string) ifFalse: [
									  seen add: each string.
									  stream nextPut: (self numberProblemOf: each in: aCode) ] ] ] ]
]

{ #category : 'private' }
SpoofNameCheck >> problemsOfUnusualNamesIn: aCode [
	"Each name is told once, at its first place."

	| suspects own seen |
	suspects := aCode unusualNames.
	suspects ifEmpty: [ ^ #(  ) ].
	seen := Set new.
	own := SpoofScope reservedWords.
	aCode names do: [ :each | each isAscii ifTrue: [ own addName: each string ] ].
	aCode variables do: [ :each | own addName: each ].
	^ Array streamContents: [ :stream |
			  suspects do: [ :part |
					  | name |
					  name := part string.
					  (seen includes: name) ifFalse: [
							  seen add: name.
							  ((own nameLike: name) ifNil: [ aCode scope nameLike: name ]) ifNotNil: [ :other |
								  stream nextPut: (self problemOf: part like: other in: aCode) ].
							  own addName: name ] ] ]
]
