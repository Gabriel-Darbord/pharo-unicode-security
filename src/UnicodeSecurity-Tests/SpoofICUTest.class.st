"
I compare this library with the class `SpoofChecker` of ICU4J, on pairs of names made with a seed. `scripts/compare/SpoofCheckerCases.java` writes the file with its answers. I read it from the place that the environment variable SPOOF_CASES names, and I am skipped when there is none.

`SpoofICUCase` knows the differences that have a reason. The page `docs/testing.md` tells them. Any other difference is a failure.
"
Class {
	#name : 'SpoofICUTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSecurity-Tests-Comparison',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Comparison'
}

{ #category : 'accessing' }
SpoofICUTest >> cases [

	| name |
	name := OSEnvironment current at: 'SPOOF_CASES' ifAbsent: [ ^ self skip: 'SPOOF_CASES names no file' ].
	^ SpoofICUCase readFrom: name asFileReference
]

{ #category : 'accessing' }
SpoofICUTest >> defaultTimeLimit [

	^ 20 minutes
]

{ #category : 'tests' }
SpoofICUTest >> testLevelWithAScriptThatIsNotRecommended [
	"The digits U+09E6 and U+1040 have only the script Cakm in common. The random pairs seldom have such a name."

	| case |
	case := SpoofICUCase on:
		        '0045 0070 0068 0065 006D 0065 0072 09E6 006E 004C 0061 0079 1040 0075 0074;0045 0070 0068 0065 006D 0065 0072 0430'.
	self assert: (SpoofName on: case first) restrictionLevel equals: #minimallyRestrictive.
	self assert: (case isExplained: #firstLevel -> #( 'moderatelyRestrictive' 'minimallyRestrictive' )).
	self deny: (case isExplained: #secondLevel -> #( 'moderatelyRestrictive' 'minimallyRestrictive' )).
	self deny: (case isExplained: #firstLevel -> #( 'minimallyRestrictive' 'moderatelyRestrictive' ))
]

{ #category : 'tests' }
SpoofICUTest >> testSameAnswersAsICU [
	"All in one test, so that the file is read once. The numbers go to the output, for the log of the run."

	| cases known unknown |
	cases := self cases.
	self denyEmpty: cases.
	known := Bag new.
	unknown := OrderedCollection new.
	cases do: [ :each |
			each differences do: [ :difference |
					(each isExplained: difference)
						ifTrue: [ known add: difference key ]
						ifFalse: [ unknown add: each first -> each second -> difference ] ] ].
	self crTrace: ('{1} pairs. Differences with a reason: {2}. Without: {3}.' format: {
				 cases size.
				 (', ' join: (known asSet asArray sort collect: [ :each | each , ' ' , (known occurrencesOf: each) asString ])).
				 unknown size }).
	self assertEmpty: unknown
]
