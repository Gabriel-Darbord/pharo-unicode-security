"
I compare the search for look-alikes with the definition of UTS #39, which builds all of them. That is possible for very short strings.
"
Class {
	#name : 'SpoofLookAlikesTest',
	#superclass : 'SpoofStringTest',
	#category : 'UnicodeSecurity-Tests-Tests',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
SpoofLookAlikesTest >> allLookAlikesOf: aSkeleton from: sources [
	"Answer all the strings that have the skeleton. This is slow: the skeleton must be short."

	aSkeleton isEmpty ifTrue: [ ^ #( '' ) ].
	^ (1 to: aSkeleton size) flatCollect: [ :size |
			  | rest |
			  rest := self allLookAlikesOf: (aSkeleton allButFirst: size) from: sources.
			  (sources at: (aSkeleton first: size) ifAbsent: [ #(  ) ]) flatCollect: [ :character |
				  rest collect: [ :each | character asString , each ] ] ]
]

{ #category : 'accessing' }
SpoofLookAlikesTest >> defaultTimeLimit [
	"Some tests read every code point, which takes longer than the ten seconds of SUnit on a slow machine."

	^ 2 minutes
]

{ #category : 'accessing' }
SpoofLookAlikesTest >> sourcesByPrototype [
	"All the characters that are drawn and that no decomposition changes, by their prototypes."

	| sources characters |
	characters := SpoofCharacters current.
	sources := Dictionary new.
	0 to: 16r10FFFF do: [ :each |
			((characters isIgnorable: each) or: [ characters hasDecomposition: each ]) ifFalse: [
				(sources at: (characters prototypeOf: each) ifAbsentPut: [ OrderedCollection new ]) add: each asCharacter ] ].
	^ sources
]

{ #category : 'tests' }
SpoofLookAlikesTest >> testExampleWithinScripts [

	| lookAlikes |
	lookAlikes := SpoofLookAlikes safe: (self string: '0421 0442 0440 043E 043A 0061').
	self
		assert: (self hex: (lookAlikes exampleWithin: (SpoofScripts withCodes: #( Cyrl Latn Hntl ))))
		equals: '0421 0442 0440 043E 043A 0430'.
	self assert: (lookAlikes exampleWithin: (SpoofScripts withCodes: #( Latn ))) isNil
]

{ #category : 'tests' }
SpoofLookAlikesTest >> testExamplesLookLikeTheString [
	"The examples are in the order in which they are shown, so the skeleton must not change this order."

	| builder |
	builder := SpoofSkeletonBuilder leftToRight.
	#( 'circle' 'modern' 'a10' ) do: [ :string |
			(SpoofLookAlikes of: string) found keysAndValuesDo: [ :scripts :example |
					self assert: (builder internalSkeletonOf: example) equals: (builder skeletonOf: string).
					self assert: (SpoofCharacters current resolvedScriptsOf: example) equals: scripts ] ]
]

{ #category : 'tests' }
SpoofLookAlikesTest >> testSafeLookAlikes [
	"The letter f has a look-alike in Cyrillic only among the characters that a safe name cannot have."

	self assert: ((SpoofLookAlikes of: 'fly') scripts includes: #Cyrl).
	self deny: ((SpoofLookAlikes safe: 'fly') scripts includes: #Cyrl).
	self assert: ((SpoofLookAlikes safe: 'circle') scripts includes: #Cyrl).
	self assert: ((SpoofLookAlikes safe: 'circle') exampleIn: #Hebr) isNil
]

{ #category : 'tests' }
SpoofLookAlikesTest >> testScriptSetsAreThoseOfAllLookAlikes [

	| sources characters |
	characters := SpoofCharacters current.
	sources := self sourcesByPrototype.
	#( '1' 'rn' 'io' 'w' 'xy' '10' ) do: [ :string |
			| all expected safe |
			all := self allLookAlikesOf: (SpoofSkeletonBuilder leftToRight skeletonOf: string) from: sources.
			self assert: all size > 5.
			expected := (all collect: [ :each | characters resolvedScriptsOf: each ]) asSet.
			self assertCollection: (SpoofLookAlikes of: string) found keys hasSameElements: expected.
			safe := all select: [ :each | each allSatisfy: [ :character | characters isAllowed: character asInteger ] ].
			self
				assertCollection: (SpoofLookAlikes safe: string) found keys
				includesAll: (safe collect: [ :each | characters resolvedScriptsOf: each ]) asSet ]
]
