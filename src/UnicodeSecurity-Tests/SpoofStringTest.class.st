"
I give my subclasses strings written as code points, so that a reader sees which characters a test uses.

```smalltalk
(SpoofStringTest new string: '0061 0430') size. ""2""
```
"
Class {
	#name : 'SpoofStringTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSecurity-Tests-Tests',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tests'
}

{ #category : 'testing' }
SpoofStringTest class >> isAbstract [

	^ self == SpoofStringTest
]

{ #category : 'accessing' }
SpoofStringTest >> hex: aString [
	"Answer the code points of the string, written as `string:` reads them."

	^ ' ' join: (aString asArray collect: [ :each | each asInteger printPaddedWith: $0 to: 4 base: 16 ])
]

{ #category : 'accessing' }
SpoofStringTest >> string: someCodePoints [
	"Answer the string of code points written as in '0061 0430'."

	^ SpoofDataFiles stringOf: someCodePoints
]
