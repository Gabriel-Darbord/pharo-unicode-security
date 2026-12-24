"
I am the superclass of the tests that check source code. In the sources of my tests, a character that a reader cannot see, or takes for another, is written as its code point between braces:

```smalltalk
SpoofSourceTest new source: 'isAdmin{200B} ^ true'
```
"
Class {
	#name : 'SpoofSourceTest',
	#superclass : 'SpoofStringTest',
	#category : 'UnicodeSecurity-Tests-Code',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Code'
}

{ #category : 'asserting' }
SpoofSourceTest >> assert: aString problems: someAssociations [

	self assert: (self problemsIn: aString) equals: someAssociations
]

{ #category : 'asserting' }
SpoofSourceTest >> assertQuiet: aString [

	self assert: aString -> (self problemsIn: aString) equals: aString -> #(  )
]

{ #category : 'private' }
SpoofSourceTest >> problemsIn: aString [
	"Answer the kind of each problem with the suspicious part."

	^ (SpoofCode on: (self source: aString)) problems collect: [ :each | each kind -> each visibleSuspect ]
]

{ #category : 'private' }
SpoofSourceTest >> source: aString [
	"Put the characters in the place of the code points between braces."

	^ String streamContents: [ :stream |
			  | in |
			  in := aString readStream.
			  [ in atEnd ] whileFalse: [
					  stream nextPutAll: (in upTo: ${).
					  in atEnd ifFalse: [
							  | code |
							  code := in upTo: $}.
							  ((code size between: 4 and: 6) and: [ code allSatisfy: [ :each | each digitValue between: 0 and: 15 ] ])
								  ifTrue: [ stream nextPut: (Integer readFrom: code base: 16) asCharacter ]
								  ifFalse: [
										  stream
											  nextPut: ${;
											  nextPutAll: code;
											  nextPut: $} ] ] ] ]
]
