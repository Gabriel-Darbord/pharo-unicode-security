"
I find the strings and the characters of one piece of code that look alike, such as $a and the same letter in Cyrillic. At least one of the two is not ASCII.

UTS #55 asks this for names only. In Pharo a literal is often a key or a name, so I use section 5.1.1 for literals too. Two literals that are the same text, with an accent written in two ways, look alike as well: Pharo says that they are different.
"
Class {
	#name : 'SpoofLiteralCheck',
	#superclass : 'SpoofCodeCheck',
	#category : 'UnicodeSecurity-Code-Checks',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Checks'
}

{ #category : 'accessing' }
SpoofLiteralCheck class >> rank [

	^ 40
]

{ #category : 'accessing' }
SpoofLiteralCheck class >> section [

	^ '5.1.1'
]

{ #category : 'private' }
SpoofLiteralCheck >> problemOf: aPart like: aString in: aCode [

	^ self
		  problem: #lookAlikeLiteral
		  in: aCode
		  from: aPart start
		  to: aPart stop
		  reason: ('looks like the {1} {2}' format: {
					   aPart kind.
					   (SpoofCodeProblem visible: aString) })
]

{ #category : 'checking' }
SpoofLiteralCheck >> problemsIn: aCode [

	| builder same |
	builder := SpoofSkeletonBuilder leftToRight.
	same := Dictionary new.
	^ Array streamContents: [ :stream |
			  aCode literals do: [ :part |
					  | string others |
					  string := part string.
					  others := same at: (builder skeletonOf: string) ifAbsentPut: [ OrderedCollection new: 1 ].
					  (others includes: string) ifFalse: [
							  others
								  detect: [ :each | (each isAsciiString and: [ string isAsciiString ]) not ]
								  ifFound: [ :other | stream nextPut: (self problemOf: part like: other in: aCode) ].
							  others add: string ] ] ]
]
