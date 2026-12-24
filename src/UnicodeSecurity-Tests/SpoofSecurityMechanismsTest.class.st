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
SpoofSecurityMechanismsTest >> assertScriptsOf: someCodePoints equal: someCodes [

	| resolved |
	resolved := SpoofCharacters current resolvedScriptsOf: (self string: someCodePoints).
	self assert: someCodePoints -> resolved equals: someCodePoints -> (SpoofScripts withCodes: someCodes)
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
