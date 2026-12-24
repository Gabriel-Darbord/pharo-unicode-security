"
I find the lines that a program shows in another order than the code has, and the invisible characters outside comments and strings. This is the attack Trojan Source. The class `BidiCode` of pharo-bidi does the work.
"
Class {
	#name : 'SpoofReorderingCheck',
	#superclass : 'SpoofCodeCheck',
	#category : 'UnicodeSecurity-Code-Checks',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Checks'
}

{ #category : 'accessing' }
SpoofReorderingCheck class >> rank [

	^ 10
]

{ #category : 'accessing' }
SpoofReorderingCheck class >> section [

	^ '5.1.6'
]

{ #category : 'private' }
SpoofReorderingCheck >> isInName: aBidiCodeProblem of: aCode [
	"An invisible character inside a name is for `SpoofProfileCheck`, which knows the joiners that a word needs."

	^ aBidiCodeProblem start = aBidiCodeProblem stop and: [
			  (SpoofCharacters current isIgnorable: (aCode source at: aBidiCodeProblem start) asInteger) and: [
				  (aCode partAt: aBidiCodeProblem start) ifNil: [ false ] ifNotNil: [ :part | part kind == #name ] ] ]
]

{ #category : 'private' }
SpoofReorderingCheck >> kindOf: aBidiCodeProblem in: aCode [

	| part |
	aBidiCodeProblem start = aBidiCodeProblem stop ifFalse: [ ^ #reordering ].
	(SpoofCharacters current isIgnorable: (aCode source at: aBidiCodeProblem start) asInteger) ifFalse: [ ^ #reordering ].
	part := aCode partAt: aBidiCodeProblem start.
	^ (part isNotNil and: [ #( comment string ) includes: part kind ])
		  ifTrue: [ #reordering ]
		  ifFalse: [ #invisibleCharacter ]
]

{ #category : 'private' }
SpoofReorderingCheck >> marksWithoutEndIn: aCode [

	^ (BidiMarkFinder on: aCode source) unterminatedMarks collect: [ :each |
			  self
				  problem: #reordering
				  in: aCode
				  from: each index
				  to: each index
				  reason: each name , ' has no end on its line' ]
]

{ #category : 'checking' }
SpoofReorderingCheck >> problemsIn: aCode [

	aCode isComment ifTrue: [ ^ self marksWithoutEndIn: aCode ].
	^ (BidiCode on: aCode source) problems reject: [ :each | self isInName: each of: aCode ] thenCollect: [ :each |
			  self
				  problem: (self kindOf: each in: aCode)
				  in: aCode
				  from: each start
				  to: each stop
				  reason: each description ]
]
