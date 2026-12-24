"
I find a comment that seems to end too early: it has a character that looks like the closing quote, and code after it. A reader then believes that the code runs. Section 5.1.5 of UTS #55 describes this attack.

The standard says that a comment has no reason to have a look-alike of its end. This is right for the end of a comment in C. It is wrong for the double quote of Pharo: a good text has curved quotation marks, and two apostrophes. So I look at what comes after, up to the next look-alike, and tell of it only when it is code that does something. It is such code when it compiles and has one of these:

- an assignment or a return;
- a message with arguments whose selector the image knows;
- a message to `self`, to `super` or to a class, with an argument or with a period at the end.

A comment that quotes such code between two of these characters is a false alarm.
"
Class {
	#name : 'SpoofCommentEndCheck',
	#superclass : 'SpoofCodeCheck',
	#category : 'UnicodeSecurity-Code-Checks',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Checks'
}

{ #category : 'accessing' }
SpoofCommentEndCheck class >> section [

	^ '5.1.5'
]

{ #category : 'testing' }
SpoofCommentEndCheck >> canHaveQuotes: aCode [
	"This is fast, and leaves out most sources."

	^ aCode isAscii not or: [ aCode source includesSubstring: '''''' ]
]

{ #category : 'private' }
SpoofCommentEndCheck >> formOf: aCharacter [

	aCharacter = $' ifTrue: [ ^ '''' ].
	aCharacter asInteger < 128 ifTrue: [ ^ '' ].
	^ SpoofCharacters current prototypeOf: aCharacter asInteger
]

{ #category : 'private' }
SpoofCommentEndCheck >> isKnownReceiver: aName [

	^ (#( 'self' 'super' 'thisContext' ) includes: aName) or: [ self class environment includesKey: aName asSymbol ]
]

{ #category : 'testing' }
SpoofCommentEndCheck >> isRunningCode: aString [

	| tree |
	aString trimBoth ifEmpty: [ ^ false ].
	tree := [ OCParser parseExpression: aString ]
		        on: Error
		        do: [ ^ false ].
	tree nodesDo: [ :each |
			(each isAssignment or: [ each isReturn ]) ifTrue: [ ^ true ].
			(each isMessage and: [ self isRunningMessage: each in: aString ]) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'private' }
SpoofCommentEndCheck >> isRunningMessage: aNode in: aString [
	"Words with a colon or a period look like a message too. So the receiver must be one that is only in code, or the image must know the selector of a message with arguments."

	| hasKnownReceiver |
	hasKnownReceiver := aNode receiver isVariable and: [ self isKnownReceiver: aNode receiver name ].
	aNode isKeyword ifTrue: [ ^ hasKnownReceiver or: [ Symbol selectorTable includes: aNode selector ] ].
	^ aNode isUnary and: [ hasKnownReceiver and: [ aString trimBoth endsWith: '.' ] ]
]

{ #category : 'testing' }
SpoofCommentEndCheck >> needsOtherThanAscii [
	"Two apostrophes look like a double quote."

	^ false
]

{ #category : 'checking' }
SpoofCommentEndCheck >> problemsIn: aCode [
	"The comment of a class has no code after it."

	(aCode isComment or: [ (self canHaveQuotes: aCode) not ]) ifTrue: [ ^ #(  ) ].
	^ aCode comments flatCollect: [ :part | self problemsOf: part in: aCode ]
]

{ #category : 'private' }
SpoofCommentEndCheck >> problemsOf: aPart in: aCode [

	| string quotes |
	string := aPart string.
	quotes := self quotesIn: string.
	^ Array streamContents: [ :stream |
			  quotes withIndexDo: [ :quote :index |
					  | stop |
					  stop := index = quotes size
						          ifTrue: [ string size ]
						          ifFalse: [ (quotes at: index + 1) first - 1 ].
					  (self isRunningCode: (string copyFrom: quote last + 1 to: stop)) ifTrue: [
							  stream nextPut: (self
									   problem: #commentEnd
									   in: aCode
									   from: aPart start + quote first - 1
									   to: aPart start + quote last - 1
									   reason: 'looks like the end of the comment, and code follows') ] ] ]
]

{ #category : 'private' }
SpoofCommentEndCheck >> quotesIn: aString [
	"Answer the places that look like a double quote: one character, or two that look like an apostrophe."

	| index |
	index := 1.
	^ Array streamContents: [ :stream |
			  [ index <= aString size ] whileTrue: [
					  | size |
					  size := self sizeOfQuoteAt: index in: aString.
					  size > 0 ifTrue: [ stream nextPut: (index to: index + size - 1) ].
					  index := index + (size max: 1) ] ]
]

{ #category : 'private' }
SpoofCommentEndCheck >> sizeOfQuoteAt: index in: aString [

	| form |
	form := self formOf: (aString at: index).
	form = '''''' ifTrue: [ ^ 1 ].
	form = '''' ifFalse: [ ^ 0 ].
	^ (index < aString size and: [ (self formOf: (aString at: index + 1)) = '''' ])
		  ifTrue: [ 2 ]
		  ifFalse: [ 0 ]
]
