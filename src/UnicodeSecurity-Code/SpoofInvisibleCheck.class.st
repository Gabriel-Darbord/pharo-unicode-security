"
I find the invisible characters in strings, symbols and characters: two strings that look the same are then different, or a string that looks empty is not. Section 1.2.3 of UTS #55 has such a string. An invisible character that a text needs is no problem: `SpoofInvisibles` says when.

I do not look at comments. There an invisible character changes nothing, unless it acts outside: `SpoofReorderingCheck` finds that.
"
Class {
	#name : 'SpoofInvisibleCheck',
	#superclass : 'SpoofCodeCheck',
	#category : 'UnicodeSecurity-Code-Checks',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Checks'
}

{ #category : 'accessing' }
SpoofInvisibleCheck class >> rank [

	^ 35
]

{ #category : 'accessing' }
SpoofInvisibleCheck class >> section [

	^ '1.2.3'
]

{ #category : 'testing' }
SpoofInvisibleCheck >> isControl: aCodePoint [

	^ aCodePoint < 32
		  ifTrue: [ (#( 9 10 13 ) includes: aCodePoint) not ]
		  ifFalse: [ aCodePoint = 127 ]
]

{ #category : 'testing' }
SpoofInvisibleCheck >> needsOtherThanAscii [

	^ false
]

{ #category : 'checking' }
SpoofInvisibleCheck >> problemsIn: aCode [

	(aCode isAscii and: [ aCode source noneSatisfy: [ :each | self isControl: each asInteger ] ]) ifTrue: [ ^ #(  ) ].
	^ aCode literals flatCollect: [ :part |
			  (SpoofInvisibles on: part string) intervals collect: [ :each |
					  self
						  problem: #invisibleCharacter
						  in: aCode
						  from: part start + each first - 1
						  to: part start + each last - 1
						  reason: 'is invisible in a ' , part kind ] ]
]
