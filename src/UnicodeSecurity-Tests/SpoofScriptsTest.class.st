"
I test sets of scripts.
"
Class {
	#name : 'SpoofScriptsTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSecurity-Tests-Tests',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
SpoofScriptsTest >> scripts: someCodes [

	^ SpoofScripts withCodes: someCodes
]

{ #category : 'tests' }
SpoofScriptsTest >> testAllIsTheNeutralElementOfIntersection [

	self assert: SpoofScripts all & (self scripts: #( Latn )) equals: (self scripts: #( Latn )).
	self assert: (self scripts: #( Latn )) & SpoofScripts all equals: (self scripts: #( Latn )).
	self assert: SpoofScripts all | (self scripts: #( Latn )) equals: SpoofScripts all.
	self assert: SpoofScripts all isAll.
	self deny: SpoofScripts recommended isAll
]

{ #category : 'tests' }
SpoofScriptsTest >> testAugmentedSetsOfSection5_1 [
	"UTS #39, section 5.1, the list of the additions."

	self assert: (self scripts: #( Hani )) augmented equals: (self scripts: #( Hani Hanb Hntl Jpan Kore )).
	self assert: (self scripts: #( Hira )) augmented equals: (self scripts: #( Hira Jpan )).
	self assert: (self scripts: #( Kana )) augmented equals: (self scripts: #( Kana Jpan )).
	self assert: (self scripts: #( Hang )) augmented equals: (self scripts: #( Hang Kore )).
	self assert: (self scripts: #( Bopo )) augmented equals: (self scripts: #( Bopo Hanb )).
	self assert: (self scripts: #( Latn )) augmented equals: (self scripts: #( Latn Hntl )).
	self assert: (self scripts: #( Cyrl Grek )) augmented equals: (self scripts: #( Cyrl Grek )).
	self assert: (self scripts: #( Zyyy )) augmented equals: SpoofScripts all
]

{ #category : 'tests' }
SpoofScriptsTest >> testCommonAndInheritedAreAllScripts [

	self assert: (self scripts: #( Zyyy )) equals: SpoofScripts all.
	self assert: (self scripts: #( Zinh Latn )) equals: SpoofScripts all
]

{ #category : 'tests' }
SpoofScriptsTest >> testEmptyAndIncluding [

	| both |
	both := self scripts: #( Latn Cyrl ).
	self assert: SpoofScripts none isEmpty.
	self assert: (self scripts: #( Latn )) & (self scripts: #( Cyrl )) equals: SpoofScripts none.
	self assert: (both includes: #Latn).
	self deny: (both includes: #Grek).
	self assert: (both includesAll: (self scripts: #( Cyrl ))).
	self deny: (both includesAll: (self scripts: #( Cyrl Grek ))).
	self assert: (both intersects: (self scripts: #( Cyrl Grek ))).
	self deny: (both intersects: (self scripts: #( Hebr )))
]

{ #category : 'tests' }
SpoofScriptsTest >> testMostSetsAreSmallIntegers [
	"The order of the codes puts the scripts of most texts first."

	self assert: (SpoofScripts recommended | (self scripts: SpoofScripts mixedCodes)) mask class equals: SmallInteger
]

{ #category : 'tests' }
SpoofScriptsTest >> testNames [

	self assert: (self scripts: #( Cyrl Latn )) codes equals: #( Cyrl Latn ).
	self assert: (self scripts: #( Cyrl Latn )) longNames equals: #( 'Cyrillic' 'Latin' ).
	self assert: (self scripts: #( Cyrl Latn )) printString equals: 'SpoofScripts(Cyrl Latn)'.
	self assert: SpoofScripts all longNames equals: #( 'Common' )
]

{ #category : 'tests' }
SpoofScriptsTest >> testRecommendedScriptsHaveRecommendedCharacters [
	"IdentifierType.txt gives the type Recommended only to characters of the recommended scripts, of Common and of Inherited. Each of these scripts has at least one."

	| characters found |
	characters := SpoofCharacters current.
	found := SpoofScripts none.
	0 to: 16r10FFFF do: [ :each |
			((characters identifierTypesOf: each) includes: #Recommended) ifTrue: [
					| scripts |
					scripts := characters scriptsOf: each.
					scripts isAll ifFalse: [
							self assert: (scripts intersects: SpoofScripts recommended).
							found := found | scripts ] ] ].
	self assert: (found includesAll: SpoofScripts recommended)
]

{ #category : 'tests' }
SpoofScriptsTest >> testUnknownCode [

	self should: [ self scripts: #( Abcd ) ] raise: NotFound
]
