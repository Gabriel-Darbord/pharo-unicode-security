"
I compare what `SpoofCharacters` answers with the files of Unicode: every line of each file, and the default value for every code point that a file does not name. I also check that the generated methods come from the files in the repository.
"
Class {
	#name : 'SpoofDataTest',
	#superclass : 'TestCase',
	#instVars : [
		'characters'
	],
	#category : 'UnicodeSecurity-Tests-Tests',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tests'
}

{ #category : 'asserting' }
SpoofDataTest >> assertAll: someValues equal: aBlock [
	"The values have one element for each code point. The block takes a code point."

	self assert: someValues size equals: 16r110000.
	someValues withIndexDo: [ :value :index |
			| answer |
			answer := aBlock value: index - 1.
			answer = value ifFalse: [ self assert: index - 1 -> answer equals: index - 1 -> value ] ]
]

{ #category : 'asserting' }
SpoofDataTest >> assertFlag: aProperty in: path equals: aBlock [
	"A line with more fields gives the value of another kind of property."

	| expected |
	expected := SpoofDataFiles
		            valuesOf: path
		            default: false
		            collect: [ :fields | (fields size = 1 and: [ fields first = aProperty ]) ifTrue: [ true ] ].
	self assert: (expected includes: true).
	self assertAll: expected equal: aBlock
]

{ #category : 'accessing' }
SpoofDataTest >> characters [

	^ characters ifNil: [ SpoofCharacters current ]
]

{ #category : 'accessing' }
SpoofDataTest >> characters: someCharacters [
	"Check other tables, such as the ones with a planted fault."

	characters := someCharacters
]

{ #category : 'accessing' }
SpoofDataTest >> defaultTimeLimit [
	"Some tests read every code point, which takes longer than the ten seconds of SUnit on a slow machine."

	^ 2 minutes
]

{ #category : 'accessing' }
SpoofDataTest >> longScriptCodes [
	"The code of each long name."

	| codes |
	codes := Dictionary new.
	(SpoofDataFiles linesOf: 'ucd/PropertyValueAliases.txt') do: [ :fields |
		fields first = 'sc' ifTrue: [ codes at: fields third put: fields second ] ].
	^ codes
]

{ #category : 'tests' }
SpoofDataTest >> testCodePointsBeyondUnicode [
	"Pharo can make such a character."

	self assert: (self characters generalCategoryOf: 16r110000) equals: #Cn.
	self assert: (self characters scriptsOf: 16r110000) equals: (SpoofScripts withCodes: #( Zzzz )).
	self deny: (self characters isAllowed: 16r110000).
	self assert: (self characters prototypeOf: 16r110000) equals: 16r110000 asCharacter asString
]

{ #category : 'tests' }
SpoofDataTest >> testFlagsAreThoseOfTheFiles [

	self
		assertFlag: 'Soft_Dotted' in: 'ucd/PropList.txt' equals: [ :each | self characters isSoftDotted: each ];
		assertFlag: 'Default_Ignorable_Code_Point'
		in: 'ucd/DerivedCoreProperties.txt'
		equals: [ :each | self characters isIgnorable: each ];
		assertFlag: 'Vowel_Dependent' in: 'ucd/IndicSyllabicCategory.txt' equals: [ :each | self characters isDependentVowel: each ]
]

{ #category : 'tests' }
SpoofDataTest >> testGeneratedMethodsAreCurrent [
	"The bytes are compared before they are compressed: the gzip of another version of Pharo may write them in another way."

	| generator names |
	generator := SpoofDataGenerator on: SpoofDataFiles directory.
	self assert: SpoofData unpackedBytes equals: generator bytes.
	self assert: SpoofData unicodeVersion equals: generator unicodeVersion.
	names := self longScriptCodes.
	self assert: SpoofScripts codes size equals: SpoofScripts longNames size.
	SpoofScripts codes
		with: SpoofScripts longNames
		do: [ :code :name | self assert: (names at: name ifAbsent: [ name ]) -> name equals: code asString -> name ]
]

{ #category : 'tests' }
SpoofDataTest >> testIdentifierStatusIsThatOfTheFile [

	self
		assertAll:
		(SpoofDataFiles valuesOf: 'security/IdentifierStatus.txt' default: false collect: [ :fields | fields first = 'Allowed' ])
		equal: [ :each | self characters isAllowed: each ]
]

{ #category : 'tests' }
SpoofDataTest >> testIdentifierTypesAreThoseOfTheFile [

	self
		assertAll: (SpoofDataFiles
				 valuesOf: 'security/IdentifierType.txt'
				 default: #( 'Not_Character' )
				 collect: [ :fields | fields first substrings asArray sort ])
		equal: [ :each | ((self characters identifierTypesOf: each) collect: [ :type | type asString ] as: Array) sort ]
]

{ #category : 'tests' }
SpoofDataTest >> testIntentionalPairsAreThoseOfTheFile [

	| lines |
	lines := SpoofDataFiles linesOf: 'security/intentional.txt'.
	self assert: lines size equals: 95.
	lines do: [ :fields |
			| one other |
			one := Integer readFrom: fields first base: 16.
			other := Integer readFrom: fields second base: 16.
			self assert: (self characters isIntentional: one with: other).
			self assert: (self characters isIntentional: other with: one) ]
]

{ #category : 'tests' }
SpoofDataTest >> testJoiningTypesAreThoseOfTheFile [

	self
		assertAll:
		(SpoofDataFiles valuesOf: 'ucd/extracted/DerivedJoiningType.txt' default: #U collect: [ :fields | fields first asSymbol ])
		equal: [ :each | self characters joiningTypeOf: each ]
]

{ #category : 'tests' }
SpoofDataTest >> testOtherPairsAreNotIntentional [
	"All the pairs of code points are too many. These are the pairs of the characters in the file, and each code point with the letter a."

	| pairs points |
	pairs := (SpoofDataFiles linesOf: 'security/intentional.txt') collect: [ :fields |
			         {
				         (Integer readFrom: fields first base: 16).
				         (Integer readFrom: fields second base: 16) } ].
	points := pairs flattened asSet.
	points do: [ :one |
			points do: [ :other |
					self assert: (self characters isIntentional: one with: other) equals: ((pairs includes: {
								  one.
								  other }) or: [
								 pairs includes: {
										 other.
										 one } ]) ] ].
	self
		assertCollection: ((0 to: 16r10FFFF) select: [ :each | self characters isIntentional: each with: 16r61 ])
		hasSameElements: ((pairs select: [ :pair | pair includes: 16r61 ]) flattened asSet copyWithout: 16r61)
]

{ #category : 'tests' }
SpoofDataTest >> testPrototypesAreThoseOfTheFile [
	"Every line of confusables.txt, and the character itself for the code points that it does not name."

	| lines named |
	lines := SpoofDataFiles linesOf: 'security/confusables.txt'.
	self assert: lines size equals: 6712.
	named := Dictionary new.
	lines do: [ :fields | named at: (Integer readFrom: fields first base: 16) put: (SpoofDataFiles stringOf: fields second) ].
	self assert: named size equals: 6712.
	0 to: 16r10FFFF do: [ :each |
			| expected |
			expected := named at: each ifAbsent: [ each asCharacter asString ].
			(self characters prototypeOf: each) = expected ifFalse: [
				self assert: each -> (self characters prototypeOf: each) equals: each -> expected ] ]
]

{ #category : 'tests' }
SpoofDataTest >> testScriptsAreThoseOfTheFiles [
	"ScriptExtensions.txt says more than Scripts.txt where it has a line. Common and Inherited stand for all the scripts."

	| codes sets expected |
	codes := self longScriptCodes.
	expected := SpoofDataFiles valuesOf: 'ucd/Scripts.txt' default: #( 'Zzzz' ) collect: [ :fields | { (codes at: fields first) } ].
	(SpoofDataFiles valuesOf: 'ucd/ScriptExtensions.txt' default: nil collect: [ :fields | fields first substrings ]) withIndexDo: [
		:extensions
		:index | extensions ifNotNil: [ expected at: index put: extensions ] ].
	sets := Dictionary new.
	self
		assertAll: (expected collect: [ :each |
					 sets at: each ifAbsentPut: [
							 (each includesAny: #( 'Zyyy' 'Zinh' ))
								 ifTrue: [ SpoofScripts all ]
								 ifFalse: [ SpoofScripts withCodes: (each collect: [ :code | code asSymbol ]) ] ] ])
		equal: [ :each | self characters scriptsOf: each ]
]

{ #category : 'tests' }
SpoofDataTest >> testTheFilesHaveOneVersion [

	#( 'security/confusables.txt' 'security/intentional.txt' 'security/IdentifierStatus.txt' 'security/IdentifierType.txt'
	   'ucd/Scripts.txt' 'ucd/ScriptExtensions.txt' 'ucd/PropertyValueAliases.txt' 'ucd/PropList.txt' 'ucd/DerivedCoreProperties.txt'
	   'ucd/IndicSyllabicCategory.txt' 'ucd/CompositionExclusions.txt' 'ucd/extracted/DerivedJoiningType.txt' ) do: [ :path |
		self assert: path -> (SpoofDataFile on: SpoofDataFiles directory / path) version equals: path -> SpoofData unicodeVersion ]
]

{ #category : 'tests' }
SpoofDataTest >> testUnicodeDataIsThatOfTheFile [
	"The general category, the combining class, the decimal digits and the decompositions."

	| first categories classes digits decompositions |
	categories := Array new: 16r110000 withAll: #Cn.
	classes := Array new: 16r110000 withAll: 0.
	digits := Array new: 16r110000.
	decompositions := Array new: 16r110000.
	(SpoofDataFiles linesOf: 'ucd/UnicodeData.txt') do: [ :fields |
			| codePoint |
			codePoint := Integer readFrom: fields first base: 16.
			(fields second endsWith: 'Last>') ifFalse: [ first := codePoint ].
			first to: codePoint do: [ :each |
					categories at: each + 1 put: fields third asSymbol.
					classes at: each + 1 put: fields fourth asInteger ].
			(fields at: 7) ifNotEmpty: [ :digit | digits at: codePoint + 1 put: digit asInteger ].
			((fields at: 6) isEmpty or: [ (fields at: 6) includes: $< ]) ifFalse: [
				decompositions at: codePoint + 1 put: ((fields at: 6) substrings collect: [ :each | Integer readFrom: each base: 16 ]) ] ].
	self
		assertAll: categories equal: [ :each | self characters generalCategoryOf: each ];
		assertAll: classes equal: [ :each | self characters combiningClassOf: each ];
		assertAll: digits equal: [ :each | self characters digitValueOf: each ];
		assertAll: decompositions equal: [ :each | self characters decompositionOf: each ]
]
