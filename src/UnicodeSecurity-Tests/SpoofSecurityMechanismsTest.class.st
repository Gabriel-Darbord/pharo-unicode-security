"
I check the examples in the text of UTS #39, version 18.0.0. The name of each test says the section.
"
Class {
	#name : 'SpoofSecurityMechanismsTest',
	#superclass : 'SpoofStringTest',
	#category : 'UnicodeSecurity-Tests-Tests',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tests'
}

{ #category : 'asserting' }
SpoofSecurityMechanismsTest >> assert: aString looksLike: anotherString kind: aSymbol [

	| comparison |
	comparison := SpoofComparison of: aString with: anotherString.
	self assert: comparison isConfusable.
	self assert: comparison kind equals: aSymbol
]

{ #category : 'asserting' }
SpoofSecurityMechanismsTest >> assertJoinerOf: someCodePoints isGood: aBoolean [
	"Check the first joiner of the string."

	| string index |
	string := self string: someCodePoints.
	index := string findFirst: [ :each | SpoofJoiners isJoiner: each asInteger ].
	self assert: someCodePoints -> ((SpoofJoiners on: string) isGoodAt: index) equals: someCodePoints -> aBoolean
]

{ #category : 'asserting' }
SpoofSecurityMechanismsTest >> assertLevelOf: someCodePoints equals: aLevel [

	self assert: someCodePoints -> (SpoofName on: (self string: someCodePoints)) restrictionLevel equals: someCodePoints -> aLevel
]

{ #category : 'asserting' }
SpoofSecurityMechanismsTest >> assertScriptsOf: someCodePoints equal: someCodes [

	| resolved |
	resolved := SpoofCharacters current resolvedScriptsOf: (self string: someCodePoints).
	self assert: someCodePoints -> resolved equals: someCodePoints -> (SpoofScripts withCodes: someCodes)
]

{ #category : 'accessing' }
SpoofSecurityMechanismsTest >> defaultTimeLimit [
	"Some tests read every code point, which takes longer than the ten seconds of SUnit on a slow machine."

	^ 2 minutes
]

{ #category : 'tests - section 3' }
SpoofSecurityMechanismsTest >> testSection3_1ACharacterIsAllowedWithItsEquivalents [
	"The letter u with a diaeresis, in its two forms."

	self assert: (SpoofName on: (self string: '00FC')) isSafe.
	self assert: (SpoofName on: (self string: '0075 0308')) isSafe
]

{ #category : 'tests - section 3' }
SpoofSecurityMechanismsTest >> testSection3_1_1_1Figure1Persian [

	self assertJoinerOf: '0646 0627 0645 0647 200C 0627 06CC' isGood: true
]

{ #category : 'tests - section 3' }
SpoofSecurityMechanismsTest >> testSection3_1_1_1Figure2Malayalam [

	self assertJoinerOf: '0D26 0D43 0D15 0D4D 200C 0D38 0D3E 0D15 0D4D 0D37 0D3F' isGood: true
]

{ #category : 'tests - section 3' }
SpoofSecurityMechanismsTest >> testSection3_1_1_1Figure3Sinhala [

	self assertJoinerOf: '0DC1 0DCA 200D 0DBB 0DD3 0020 0DBD 0D82 0D9A 0DCF' isGood: true.
	self assertJoinerOf: '0DC1 0DCA 200D 0DBB 0DD3 0DBD 0D82 0D9A 0DCF' isGood: true
]

{ #category : 'tests - section 3' }
SpoofSecurityMechanismsTest >> testSection3_1_1_1OutsideTheContexts [
	"One counterexample for each part of the three rules."

	self assertJoinerOf: '0061 200C 0062' isGood: false.
	self assertJoinerOf: '0627 200C 0645' isGood: false.
	self assertJoinerOf: '0645 200C 064E 0645' isGood: false.
	self assertJoinerOf: '0645 064E 200C 0645' isGood: true.
	self assertJoinerOf: '0645 200C' isGood: false.
	self assertJoinerOf: '200C 0645' isGood: false.
	self assertJoinerOf: '0D15 200C 0D38' isGood: false.
	self assertJoinerOf: '0D15 0D4D 200C' isGood: false.
	self assertJoinerOf: '0D15 0D4D 200C 0D3E' isGood: false.
	self assertJoinerOf: '0D15 0D4D 200C 0915' isGood: false.
	self assertJoinerOf: '0DC1 0DCA 200D 0DD3' isGood: false.
	self assertJoinerOf: '0DC1 0DCA 200D' isGood: true.
	self assertJoinerOf: '0646 0645 200D 0645' isGood: false
]

{ #category : 'tests - section 4' }
SpoofSecurityMechanismsTest >> testSection4DataFileFormat [

	self assert: (SpoofCharacters current prototypeOf: 16r441) equals: 'c'.
	self assert: (SpoofCharacters current prototypeOf: 16r2CA5) equals: 'c'
]

{ #category : 'tests - section 4' }
SpoofSecurityMechanismsTest >> testSection4LeftToRightConfusable [
	"The strings S1 and S2, and their skeleton."

	| builder skeleton |
	builder := SpoofSkeletonBuilder leftToRight.
	skeleton := '0041 006C 003C 05E9 0307'.
	self assert: (self hex: (builder skeletonOf: (self string: '0041 0031 003C 05E9 05C2'))) equals: skeleton.
	self assert: (self hex: (builder skeletonOf: (self string: '0391 05E9 05BA 003E 0031'))) equals: skeleton
]

{ #category : 'tests - section 4' }
SpoofSecurityMechanismsTest >> testSection4MixedScriptConfusables [

	self assert: 'paypal' looksLike: (self string: '0070 0430 0079 0070 0430 006C') kind: #mixedScript
]

{ #category : 'tests - section 4' }
SpoofSecurityMechanismsTest >> testSection4NotRightToLeftConfusable [

	self deny: (SpoofComparison
			 of: (self string: '0041 0031 003C 05E9 05C2')
			 with: (self string: '0391 05E9 05BA 003E 0031')
			 builder: SpoofSkeletonBuilder rightToLeft) isConfusable
]

{ #category : 'tests - section 4' }
SpoofSecurityMechanismsTest >> testSection4PrototypeOfOE [

	self assert: (SpoofCharacters current prototypeOf: 16r153) equals: 'oe'
]

{ #category : 'tests - section 4' }
SpoofSecurityMechanismsTest >> testSection4SingleScriptConfusables [

	self assert: (self string: '01C9 0065 0074 006F') looksLike: 'ljeto' kind: #singleScript
]

{ #category : 'tests - section 4' }
SpoofSecurityMechanismsTest >> testSection4SkeletonsAreIdempotent [
	"The skeleton of a skeleton is the same skeleton. This holds for each code point."

	| builder |
	builder := SpoofSkeletonBuilder leftToRight.
	0 to: 16r10FFFF do: [ :each |
			| skeleton again |
			skeleton := builder internalSkeletonOf: each asCharacter asString.
			again := builder internalSkeletonOf: skeleton.
			again = skeleton ifFalse: [ self assert: each -> (self hex: again) equals: each -> (self hex: skeleton) ] ]
]

{ #category : 'tests - section 4' }
SpoofSecurityMechanismsTest >> testSection4WholeScriptConfusables [

	self assert: 'scope' looksLike: (self string: '0455 0441 043E 0440 0435') kind: #wholeScript
]

{ #category : 'tests - section 4' }
SpoofSecurityMechanismsTest >> testSection4_1Circle [
	"The Latin word has a look-alike in Cyrillic, and the other way round."

	self assert: ((SpoofLookAlikes of: 'circle') scripts includes: #Cyrl).
	self assert: ((SpoofLookAlikes of: (self string: '0441 0456 0433 0441 04C0 0435')) scripts includes: #Latn).
	self assert: 'circle' looksLike: (self string: '0441 0456 0433 0441 04C0 0435') kind: #wholeScript
]

{ #category : 'tests - section 4' }
SpoofSecurityMechanismsTest >> testSection4_1CyrillicScopeHasAWholeScriptLookAlike [

	self assert: (SpoofLookAlikes of: (self string: '0455 0441 043E 0440 0435')) hasWholeScript
]

{ #category : 'tests - section 5' }
SpoofSecurityMechanismsTest >> testSection5_1Covers [
	"Latin and Cyrillic together cover the third example of the table."

	| sets |
	sets := (SpoofName on: (self string: '0421 0069 0072 0441 006C 0435')) scriptSets.
	self assert: sets size equals: 2.
	sets do: [ :each | self assert: (each intersects: (SpoofScripts withCodes: #( Latn Cyrl ))) ]
]

{ #category : 'tests - section 5' }
SpoofSecurityMechanismsTest >> testSection5_1Table1a [

	self
		assertScriptsOf: '0043 0069 0072 0063 006C 0065' equal: #( Latn Hntl );
		assertScriptsOf: '0421 0456 0433 0441 04C0 0435' equal: #( Cyrl );
		assertScriptsOf: '0421 0069 0072 0441 006C 0435' equal: #(  );
		assertScriptsOf: '0043 0069 0072 0063 0031 0065' equal: #( Latn Hntl );
		assertScriptsOf: '0043 1D5C2 1D5CB 1D5BC 1D5C5 1D5BE' equal: #( Latn Hntl );
		assertScriptsOf: '1D5A2 1D5C2 1D5CB 1D5BC 1D5C5 1D5BE' equal: #( Zyyy );
		assertScriptsOf: '3006 5207' equal: #( Hani Hanb Hntl Jpan Kore );
		assertScriptsOf: '306D 30AC' equal: #( Jpan )
]

{ #category : 'tests - section 5' }
SpoofSecurityMechanismsTest >> testSection5_1Table1aHasAnOlderSetForU3006 [
	"The table gives U+3006 the scripts Hani, Hira and Kana. The file ScriptExtensions.txt of 18.0.0 has no line for it, so its script is Hani alone. The resolved set of the string is the same."

	self assert: (SpoofCharacters current scriptsOf: 16r3006) equals: (SpoofScripts withCodes: #( Hani ))
]

{ #category : 'tests - section 5' }
SpoofSecurityMechanismsTest >> testSection5_2LatinWithBopomofo [
	"The scripts make the level highlyRestrictive. The letters of Bopomofo are not allowed in the profile, so that the level of the name is unrestricted."

	| name |
	name := SpoofName on: (self string: '0061 5207 3105').
	self assert: name scriptLevel equals: #highlyRestrictive.
	self assert: name restrictionLevel equals: #unrestricted
]

{ #category : 'tests - section 5' }
SpoofSecurityMechanismsTest >> testSection5_2Levels [
	"The combinations that the text names for each level."

	self
		assertLevelOf: '0061 0062' equals: #asciiOnly;
		assertLevelOf: '03A9 03BC' equals: #singleScript;
		assertLevelOf: '0061 5207 306D 30AC' equals: #highlyRestrictive;
		assertLevelOf: '0061 5207 D55C' equals: #highlyRestrictive;
		assertLevelOf: '0061 0E01' equals: #moderatelyRestrictive;
		assertLevelOf: '0061 0430' equals: #minimallyRestrictive;
		assertLevelOf: '0061 03B1' equals: #minimallyRestrictive;
		assertLevelOf: '0061 01C3' equals: #unrestricted
]

{ #category : 'tests - section 5' }
SpoofSecurityMechanismsTest >> testSection5_2MinimallyRestrictive [
	"The four mixtures that the text gives: Omega, Tex, Half-life and Toys R Us, with Greek and Cyrillic letters."

	self
		assertLevelOf: '03A9 006D 0065 0067 0061' equals: #minimallyRestrictive;
		assertLevelOf: '0054 0065 03C7' equals: #minimallyRestrictive;
		assertLevelOf: '0048 03BB 004C 0046 002D 004C 0049 0046 0045' equals: #minimallyRestrictive;
		assertLevelOf: '0054 006F 0079 0073 002D 042F 002D 0055 0073' equals: #minimallyRestrictive
]

{ #category : 'tests - section 5' }
SpoofSecurityMechanismsTest >> testSection5_3MixedNumbers [

	self assert: (SpoofName on: (self string: '0660 06F0')) digitSystems size equals: 2.
	self assert: (SpoofName on: (self string: '09EA 0038')) digitSystems size equals: 2.
	self assert: (SpoofName on: (self string: '0660 0669')) digitSystems size equals: 1
]

{ #category : 'tests - section 5' }
SpoofSecurityMechanismsTest >> testSection5_4Marks [
	"The same mark twice, more than four marks, and the dot on the letter i."

	#( '0061 0301 0301' '0061 0301 0302 0303 0304 0306' '0069 0307' )
		with: #( repeatedMark manyMarks hiddenMark )
		do: [ :string :kind |
		self assert: ((SpoofName on: (self string: string)) problems collect: [ :each | each kind ]) equals: { kind } ]
]

{ #category : 'tests - section 5' }
SpoofSecurityMechanismsTest >> testSection5_4Shri [
	"The text gives this pair as one that the data does not have. The file of 18.0.0 has a line for U+0BB6, so the pair is found."

	self assert: (self string: '0BB6 0BCD 0BB0 0BC0') looksLike: (self string: '0BB8 0BCD 0BB0 0BC0') kind: #singleScript
]
