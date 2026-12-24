"
I test skeletons, comparisons of two strings and groups of names.
"
Class {
	#name : 'SpoofSkeletonBuilderTest',
	#superclass : 'SpoofStringTest',
	#category : 'UnicodeSecurity-Tests-Tests',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
SpoofSkeletonBuilderTest >> defaultTimeLimit [
	"Some tests read every code point, which takes longer than the ten seconds of SUnit on a slow machine."

	^ 2 minutes
]

{ #category : 'accessing' }
SpoofSkeletonBuilderTest >> skeleton: someCodePoints level: aLevel [

	^ self hex: ((SpoofSkeletonBuilder level: aLevel) skeletonOf: (self string: someCodePoints))
]

{ #category : 'tests - groups' }
SpoofSkeletonBuilderTest >> testAHundredThousandNamesInLessThanTenSeconds [
	"docs/speed.md has the measures. Here the limit is far, so that a slow machine passes."

	| names groups time |
	names := SpoofBenchmark new names: 100000.
	self assert: names asSet size equals: 100000.
	groups := SpoofNameGroups new.
	time := [ groups addAll: names ] timeToRun.
	self assert: time < 10 seconds.
	self denyEmpty: groups lookAlikes
]

{ #category : 'tests' }
SpoofSkeletonBuilderTest >> testAMarkAtTheStart [

	self assert: (self skeleton: '05B0 05D0' level: 1) equals: '05D0 05C8'
]

{ #category : 'tests - comparison' }
SpoofSkeletonBuilderTest >> testAStringLooksLikeItself [

	| comparison |
	comparison := SpoofComparison of: 'one' with: 'one'.
	self assert: comparison isSingleScript.
	self assert: comparison isEquivalent
]

{ #category : 'tests - comparison' }
SpoofSkeletonBuilderTest >> testAWholeScriptPairIsMixedToo [
	"Section 4: all whole-script confusables are also mixed-script confusables."

	| comparison |
	comparison := SpoofComparison of: 'scope' with: (self string: '0455 0441 043E 0440 0435').
	self assert: comparison isWholeScript.
	self assert: comparison isMixedScript.
	self deny: comparison isSingleScript
]

{ #category : 'tests' }
SpoofSkeletonBuilderTest >> testAsciiHasLookAlikesToo [

	self assert: (SpoofSkeletonBuilder leftToRight skeletonOf: 'modern 10') equals: 'rnodern lO'
]

{ #category : 'tests' }
SpoofSkeletonBuilderTest >> testBracketsAreMirrored [

	self assert: (self skeleton: '05D0 0028 05D1' level: 0) equals: '05D1 0029 05D0'
]

{ #category : 'tests' }
SpoofSkeletonBuilderTest >> testControlCharactersAreKept [
	"BidiLine>>visualString leaves them out, UTS #39 does not."

	self assert: (self skeleton: '05D0 0001 05D1' level: 0) equals: '05D1 0001 05D0'
]

{ #category : 'tests' }
SpoofSkeletonBuilderTest >> testDirections [

	| text |
	text := '05D0 0020 0061'.
	self assert: (self skeleton: text level: 0) equals: '05D0 0020 0061'.
	self assert: (self skeleton: text level: 1) equals: '0061 0020 05D0'.
	self assert: (self skeleton: text level: nil) equals: '0061 0020 05D0'
]

{ #category : 'tests' }
SpoofSkeletonBuilderTest >> testEachParagraphIsReorderedAlone [

	self assert: (self skeleton: '05D0 05D1 000A 05D2 05D3' level: 0) equals: '05D1 05D0 000A 05D3 05D2'
]

{ #category : 'tests' }
SpoofSkeletonBuilderTest >> testEmptyString [

	#( 0 1 nil ) do: [ :level | self assertEmpty: ((SpoofSkeletonBuilder level: level) skeletonOf: '') ]
]

{ #category : 'tests - groups' }
SpoofSkeletonBuilderTest >> testEquivalentNamesAreOneName [

	| groups |
	groups := SpoofNameGroups new.
	groups addAll: {
			(self string: '00E9').
			(self string: '0065 0301') }.
	self assertEmpty: groups lookAlikes
]

{ #category : 'tests - comparison' }
SpoofSkeletonBuilderTest >> testEquivalentStrings [

	| comparison |
	comparison := SpoofComparison of: (self string: '0061 00E9') with: (self string: '0061 0065 0301').
	self assert: comparison isConfusable.
	self assert: comparison isEquivalent.
	self deny: comparison isIntentional
]

{ #category : 'tests - groups' }
SpoofSkeletonBuilderTest >> testGroups [

	| groups cyrillic |
	cyrillic := self string: '0455 0441 043E 0440 0435'.
	groups := SpoofNameGroups new.
	groups addAll: {
			'scope'.
			'modern'.
			'other'.
			cyrillic.
			'rnodern'.
			'scope' }.
	self assert: groups lookAlikes equals: {
			{
				'scope'.
				cyrillic }.
			{ 'modern'. 'rnodern' } }.
	self assert: (groups lookAlikesOf: 'scope') equals: { cyrillic }.
	self assertEmpty: (groups lookAlikesOf: 'other').
	self assertEmpty: (groups lookAlikesOf: 'unknown')
]

{ #category : 'tests - groups' }
SpoofSkeletonBuilderTest >> testGroupsAreThoseOfAllPairs [
	"Compare each pair of some names, as the definition does."

	| names random groups expected |
	random := Random seed: 39.
	names := ((1 to: 300) collect: [ :each |
		          (1 to: 3) collect: [ :index | 'lI1oO0' , (self string: '0430 0061 043E 05D5') atRandom: random ] as: String ]) asSet
		         asArray.
	groups := SpoofNameGroups new.
	groups addAll: names.
	names do: [ :each |
			expected := names select: [ :other | other ~= each and: [ (SpoofComparison of: each with: other) isConfusable ] ].
			self assertCollection: (groups lookAlikesOf: each) hasSameElements: expected ]
]

{ #category : 'tests' }
SpoofSkeletonBuilderTest >> testIgnorableCharactersAreLeftOut [

	self assert: (self skeleton: '0061 200B 0062 2066 FE0F' level: 0) equals: '0061 0062'
]

{ #category : 'tests - comparison' }
SpoofSkeletonBuilderTest >> testIntentional [

	self assert: (SpoofComparison of: 'paypal' with: (self string: '0070 0430 0079 0070 0430 006C')) isIntentional.
	self deny: (SpoofComparison of: 'modern' with: 'rnodern') isIntentional.
	self deny: (SpoofComparison of: 'O' with: '0') isIntentional
]

{ #category : 'tests' }
SpoofSkeletonBuilderTest >> testMarksStayAfterTheirLetters [
	"The rule L3 of UAX #9. The prototype of U+05B0 is U+05C8 and the one of U+05B4 is U+0323."

	self assert: (self skeleton: '05D0 05B8 200D 05B4 05D1 05B0' level: 0) equals: '05D1 05C8 05D0 05B8 0323'
]

{ #category : 'tests' }
SpoofSkeletonBuilderTest >> testRightToLeftWithoutSuchALetter [
	"A string of ASCII changes too in a text from right to left."

	self assert: (SpoofSkeletonBuilder rightToLeft skeletonOf: 'a+(') equals: ')+a'
]

{ #category : 'tests - comparison' }
SpoofSkeletonBuilderTest >> testStringsThatDiffer [

	| comparison |
	comparison := SpoofComparison of: 'one' with: 'two'.
	self deny: comparison isConfusable.
	self assert: comparison kind isNil.
	self deny: comparison isMixedScript
]
