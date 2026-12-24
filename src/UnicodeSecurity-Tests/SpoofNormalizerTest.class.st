"
I run `NormalizationTest.txt`, the test that Unicode gives with UAX #15.
"
Class {
	#name : 'SpoofNormalizerTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSecurity-Tests-Tests',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
SpoofNormalizerTest >> defaultTimeLimit [
	"Some tests read every code point, which takes longer than the ten seconds of SUnit on a slow machine."

	^ 2 minutes
]

{ #category : 'tests' }
SpoofNormalizerTest >> testAsciiAnswersTheReceiver [

	| string |
	string := 'name'.
	self assert: (SpoofNormalizer new nfd: string) identicalTo: string.
	self assert: (SpoofNormalizer new nfc: string) identicalTo: string
]

{ #category : 'tests' }
SpoofNormalizerTest >> testLinesOfTheFile [
	"In each line, the first three strings are equivalent. The second is their form C and the third their form D. The fifth is the form D of the fourth, which is in the form C. The part 1 of the file names all the characters that change."

	| normalizer lines |
	normalizer := SpoofNormalizer new.
	lines := SpoofDataFiles linesOf: 'ucd/NormalizationTest.txt'.
	self assert: lines size > 20000.
	lines do: [ :fields |
			| strings |
			strings := (fields first: 5) collect: [ :each | SpoofDataFiles stringOf: each ].
			(strings first: 3) do: [ :each |
					self assert: (normalizer nfc: each) equals: strings second.
					self assert: (normalizer nfd: each) equals: strings third ].
			(strings last: 2) do: [ :each |
					self assert: (normalizer nfc: each) equals: strings fourth.
					self assert: (normalizer nfd: each) equals: strings fifth ] ]
]

{ #category : 'tests' }
SpoofNormalizerTest >> testOtherCharactersDoNotChange [
	"The file asks this for each code point that no line of its part 1 begins with."

	| normalizer named part |
	normalizer := SpoofNormalizer new.
	named := Set new.
	part := ''.
	(SpoofDataFiles directory / 'ucd' / 'NormalizationTest.txt') contents linesDo: [ :line |
			(line beginsWith: '@Part') ifTrue: [ part := line allButFirst: 5 ].
			((part beginsWith: '1') and: [ line includes: $; ]) ifTrue: [ named add: (Integer readFrom: (line copyUpTo: $;) base: 16) ] ].
	self assert: named size > 16000.
	(0 to: 16r10FFFF) reject: [ :each | named includes: each ] thenDo: [ :each |
			| string |
			string := each asCharacter asString.
			((normalizer nfc: string) = string and: [ (normalizer nfd: string) = string ]) ifFalse: [
				self fail: ('U+{1} changes' format: { (each printStringBase: 16) }) ] ]
]
