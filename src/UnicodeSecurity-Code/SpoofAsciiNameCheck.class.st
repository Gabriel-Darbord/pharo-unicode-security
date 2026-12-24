"
I find the names in one piece of code that are pure ASCII and look alike, such as l1 and ll, or modern and rnodern. I am off by default, as section 5.1.1 of UTS #55 allows: a font for code shows the difference between I, l and 1.
"
Class {
	#name : 'SpoofAsciiNameCheck',
	#superclass : 'SpoofCodeCheck',
	#category : 'UnicodeSecurity-Code-Checks',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Checks'
}

{ #category : 'testing' }
SpoofAsciiNameCheck class >> isActiveByDefault [

	^ false
]

{ #category : 'accessing' }
SpoofAsciiNameCheck class >> rank [

	^ 22
]

{ #category : 'accessing' }
SpoofAsciiNameCheck class >> section [

	^ '5.1.1'
]

{ #category : 'testing' }
SpoofAsciiNameCheck >> needsOtherThanAscii [

	^ false
]

{ #category : 'checking' }
SpoofAsciiNameCheck >> problemsIn: aCode [
	"Each name is told once, at its first place, with a name that comes before it."

	| own |
	own := SpoofScope reservedWords.
	^ Array streamContents: [ :stream |
			  aCode names do: [ :part |
					  part isAscii ifTrue: [
							  | name |
							  name := part string.
							  (own hasName: name) ifFalse: [
									  (own nameLike: name) ifNotNil: [ :other |
											  stream nextPut: (self
													   problem: #asciiLookAlike
													   in: aCode
													   from: part start
													   to: part stop
													   reason: 'looks like the name ' , other) ].
									  own addName: name ] ] ] ]
]
