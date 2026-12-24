"
I plant a fault in the tables, in the mix of scripts and in the order of the characters, and check that the other tests find it. A test that cannot fail says nothing.
"
Class {
	#name : 'SpoofPlantedFaultTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSecurity-Tests-Faults',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Faults'
}

{ #category : 'asserting' }
SpoofPlantedFaultTest >> assert: aSelector finds: someCharacters [

	| test |
	test := SpoofDataTest selector: aSelector.
	test characters: someCharacters.
	self should: [ test perform: aSelector ] raise: TestFailure
]

{ #category : 'accessing' }
SpoofPlantedFaultTest >> characters [

	^ SpoofFaultyCharacters withoutFault
]

{ #category : 'accessing' }
SpoofPlantedFaultTest >> cyrillicCase [
	"The lines come from the file that ICU4J 79.1 wrote. Here are x1 and its look-alike in Cyrillic."

	^ SpoofICUCase on:
		  '0078 0031;0445 0406;0078 006C;0078 006C;0078 006C;0078 006C;wholeScript;wholeScript;asciiOnly;singleScript;1;0'
]

{ #category : 'accessing' }
SpoofPlantedFaultTest >> defaultTimeLimit [
	"Some tests read every code point, which takes longer than the ten seconds of SUnit on a slow machine."

	^ 2 minutes
]

{ #category : 'accessing' }
SpoofPlantedFaultTest >> hebrewCase [

	^ SpoofICUCase on:
		  '05D2 05D5 05D3 05DC;05D2 006C 05D3 05DC;05DC 05D3 006C 05D2;05D2 006C 05DC 05D3;05DC 05D3 006C 05D2;05DC 05D3 006C 05D2;;mixedScript;singleScript;moderatelyRestrictive;0;0'
]

{ #category : 'tests' }
SpoofPlantedFaultTest >> testAPrototypeIsMissing [
	"One line of the 6,712 is enough."

	| faulty |
	faulty := self characters
		          forgetPrototypeOf: 16r445;
		          yourself.
	self assert: #testPrototypesAreThoseOfTheFile finds: faulty.
	self denyEmpty: (self cyrillicCase
			 characters: faulty;
			 differences)
]

{ #category : 'tests' }
SpoofPlantedFaultTest >> testAScriptIsWrong [
	"One Cyrillic letter is taken for a Latin one."

	| faulty |
	faulty := self characters
		          makeLatin: 16r445;
		          yourself.
	self assert: #testScriptsAreThoseOfTheFiles finds: faulty.
	self denyEmpty: (self cyrillicCase
			 characters: faulty;
			 differences)
]

{ #category : 'tests' }
SpoofPlantedFaultTest >> testTheAugmentedScriptsAreMissing [
	"Han with Hiragana is then a mix of two scripts, and no longer Japanese."

	| faulty name |
	faulty := self characters
		          forgetAugmentedScripts;
		          yourself.
	name := SpoofDataFiles stringOf: '5207 306D'.
	self assert: (SpoofName on: name) restrictionLevel equals: #singleScript.
	self
		assert: (SpoofName on: name profile: (SpoofProfile characters: faulty allowsJoiners: false)) restrictionLevel
		equals: #minimallyRestrictive
]

{ #category : 'tests' }
SpoofPlantedFaultTest >> testTheCasesPassWithoutAFault [

	self assertEmpty: self cyrillicCase differences.
	self assertEmpty: self hebrewCase differences.
	self assertEmpty: (self cyrillicCase
			 characters: self characters;
			 differences)
]

{ #category : 'tests' }
SpoofPlantedFaultTest >> testTheOrderIsMissing [

	| differences |
	differences := self hebrewCase
		               builderClass: SpoofFaultySkeletonBuilder;
		               differences.
	self denyEmpty: differences.
	self deny: (self hebrewCase isExplained: differences first)
]
