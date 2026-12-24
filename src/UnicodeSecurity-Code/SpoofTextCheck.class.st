"
I find the words in strings that mix scripts and do not show it, such as the address of a web site with one Cyrillic letter. This is the rule of section 5.1.2.2 of UTS #55, which the standard asks for names only. I do not look at comments.
"
Class {
	#name : 'SpoofTextCheck',
	#superclass : 'SpoofCodeCheck',
	#category : 'UnicodeSecurity-Code-Checks',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Checks'
}

{ #category : 'accessing' }
SpoofTextCheck class >> rank [

	^ 45
]

{ #category : 'accessing' }
SpoofTextCheck class >> section [

	^ '5.1.2'
]

{ #category : 'testing' }
SpoofTextCheck >> isInWord: aCharacter [

	| point characters |
	point := aCharacter asInteger.
	characters := SpoofCharacters current.
	^ (characters isLetter: point) or: [
		  (characters isMark: point) or: [ (characters generalCategoryOf: point) == #Nd or: [ SpoofJoiners isJoiner: point ] ] ]
]

{ #category : 'checking' }
SpoofTextCheck >> problemsIn: aCode [

	^ aCode literals flatCollect: [ :part |
			  (part kind == #string and: [ part isAscii not ])
				  ifTrue: [ self problemsOf: part in: aCode ]
				  ifFalse: [ #(  ) ] ]
]

{ #category : 'private' }
SpoofTextCheck >> problemsOf: aPart in: aCode [

	| string start |
	string := aPart string.
	start := 1.
	^ Array streamContents: [ :stream |
			  [ start <= string size ] whileTrue: [
					  | stop |
					  stop := start.
					  [ stop <= string size and: [ self isInWord: (string at: stop) ] ] whileTrue: [ stop := stop + 1 ].
					  stop > start ifTrue: [
							  stream nextPutAll: (self
									   problemsOfWordFrom: start
									   to: stop - 1
									   of: aPart
									   in: aCode) ].
					  start := stop + 1 ] ]
]

{ #category : 'private' }
SpoofTextCheck >> problemsOfWordFrom: start to: stop of: aPart in: aCode [

	^ (SpoofNameChunks on: (aPart string copyFrom: start to: stop)) confusingIntervals collect: [ :each |
			  self
				  problem: #confusingWord
				  in: aCode
				  from: aPart start + start + each first - 2
				  to: aPart start + start + each last - 2
				  reason: 'mixes scripts, and looks like a word that does not' ]
]
