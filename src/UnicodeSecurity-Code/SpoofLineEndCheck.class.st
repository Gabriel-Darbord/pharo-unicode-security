"
I find the characters that end a line for some editors and not for Pharo, such as U+2028. After one of them, the rest of a comment stands on a line of its own and looks like code. Section 1.2.1 of UTS #55 describes this attack.
"
Class {
	#name : 'SpoofLineEndCheck',
	#superclass : 'SpoofCodeCheck',
	#category : 'UnicodeSecurity-Code-Checks',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Checks'
}

{ #category : 'accessing' }
SpoofLineEndCheck class >> rank [

	^ 15
]

{ #category : 'accessing' }
SpoofLineEndCheck class >> section [

	^ '1.2.1'
]

{ #category : 'testing' }
SpoofLineEndCheck >> isLineEnd: aCodePoint [
	"Vertical tab, form feed, next line, line separator and paragraph separator."

	aCodePoint > 12 ifTrue: [ aCodePoint < 133 ifTrue: [ ^ false ] ].
	^ #( 11 12 133 16r2028 16r2029 ) includes: aCodePoint
]

{ #category : 'testing' }
SpoofLineEndCheck >> needsOtherThanAscii [

	^ false
]

{ #category : 'checking' }
SpoofLineEndCheck >> problemsIn: aCode [

	| source |
	source := aCode source.
	(source anySatisfy: [ :each | self isLineEnd: each asInteger ]) ifFalse: [ ^ #(  ) ].
	^ (1 to: source size) select: [ :index | self isLineEnd: (source at: index) asInteger ] thenCollect: [ :index |
			  self
				  problem: #lineEnd
				  in: aCode
				  from: index
				  to: index
				  reason: 'ends the line for some editors, and not for Pharo' ]
]
