"
I check what `SpoofName` finds, with the place of each problem. The examples of the standard are in `SpoofSecurityMechanismsTest`.
"
Class {
	#name : 'SpoofNameTest',
	#superclass : 'SpoofStringTest',
	#category : 'UnicodeSecurity-Tests-Tests',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tests'
}

{ #category : 'asserting' }
SpoofNameTest >> assert: someCodePoints kinds: someKinds [

	self
		assert: someCodePoints -> ((self name: someCodePoints) problems collect: [ :each | each kind ])
		equals: someCodePoints -> someKinds
]

{ #category : 'asserting' }
SpoofNameTest >> assert: someCodePoints problems: someDescriptions [

	self
		assert: someCodePoints -> ((self name: someCodePoints) problems collect: [ :each | each description ])
		equals: someCodePoints -> someDescriptions
]

{ #category : 'accessing' }
SpoofNameTest >> name: someCodePoints [

	^ SpoofName on: (self string: someCodePoints)
]

{ #category : 'tests - scripts' }
SpoofNameTest >> testAProblemIsFoundWheneverTheLevelIsAboveTheLimit [
	"The level and the problems are computed in two ways. They must agree on each string of three characters of these scripts."

	| characters |
	characters := self string: '0061 0031 0436 03B1 5207 306D 30AC D55C 3105 0E01 0905 0661'.
	characters do: [ :a |
			characters do: [ :b |
					characters do: [ :c |
							#( singleScript highlyRestrictive moderatelyRestrictive minimallyRestrictive ) do: [ :limit |
									| name |
									name := SpoofName on: (String with: a with: b with: c).
									name limit: limit.
									self
										assert: name -> limit -> name mixedScripts isEmpty
										equals: name -> limit -> (name isStricter: limit than: name scriptLevel) not ] ] ] ]
]

{ #category : 'tests - characters' }
SpoofNameTest >> testAllow [

	| profile |
	profile := SpoofProfile generalSecurity.
	self deny: (SpoofName on: 'a$b' profile: profile) isSafe.
	profile allow: '$'.
	self assert: (SpoofName on: 'a$b' profile: profile) isSafe
]

{ #category : 'tests - digits' }
SpoofNameTest >> testDigits [

	| name |
	name := self name: '0661 06F2 0663'.
	self assert: name digitSystems equals: {
			16r660 asCharacter.
			16r6F0 asCharacter }.
	self assert: (name mixedDigits collect: [ :each | each start ] as: Array) equals: #( 2 ).
	self assert: (SpoofName on: 'a1b2') digitSystems equals: { $0 }
]

{ #category : 'tests' }
SpoofNameTest >> testEmptyName [

	self assert: (SpoofName on: '') isSafe.
	self assert: (SpoofName on: '') restrictionLevel equals: #asciiOnly
]

{ #category : 'tests - marks' }
SpoofNameTest >> testHiddenDots [
	"The dot above hides on i and j, and on a letter without its dot, which gets it back."

	self assert: '0069 0307' kinds: #( hiddenMark ).
	self assert: '006A 0307' kinds: #( hiddenMark ).
	self assert: '0131 0307' kinds: #( hiddenMark ).
	self assert: '0069 0323 0307' kinds: #( hiddenMark ).
	self assert: '0065 0307' problems: #(  ).
	self assert: '0130' problems: #(  )
]

{ #category : 'tests - characters' }
SpoofNameTest >> testJoiners [
	"The General Security Profile has no joiner. The profile for source code has them where they are useful."

	| good bad |
	good := self string: '0646 0627 0645 0647 200C 0627 06CC'.
	bad := self string: '0056 200C 0065'.
	self assert: ((SpoofName on: good) problems collect: [ :each | each kind ]) equals: #( restrictedCharacter ).
	self assert: (SpoofName on: good profile: SpoofProfile sourceCode) isSafe.
	self
		assert: ((SpoofName on: bad profile: SpoofProfile sourceCode) problems collect: [ :each | each description ])
		equals: #( 'U+200C at 2: an invisible joiner that changes nothing here' )
]

{ #category : 'tests - scripts' }
SpoofNameTest >> testLimit [

	| name |
	name := self name: '0061 0E01'.
	self deny: name isSafe.
	self assert: (name isWithin: #moderatelyRestrictive).
	self deny: (name isWithin: #highlyRestrictive).
	name limit: #moderatelyRestrictive.
	self assert: name isSafe.
	name := self name: '0061 306D'.
	self assert: name isSafe.
	name limit: #singleScript.
	self assert: name problems size equals: 1
]

{ #category : 'tests - scripts' }
SpoofNameTest >> testLimitMustBeALevel [

	self should: [ (SpoofName on: 'a') limit: #highly ] raise: NotFound.
	self should: [ (SpoofName on: 'a') limit: #asciiOnly ] raise: NotFound
]

{ #category : 'tests - marks' }
SpoofNameTest >> testMarks [

	self assert: '0061 0301 0302 0303 0304' problems: #(  ).
	self assert: '0061 0301 0302 0303 0304 0306' kinds: #( manyMarks ).
	self assert: '0062 0061 0301 0301' problems: #( 'U+0061 U+0301 U+0301 at 2: the same mark twice, which looks like one' ).
	self assert: '00E1 0301' kinds: #( repeatedMark ).
	self assert: '0061 0301 0062 0301' problems: #(  )
]

{ #category : 'tests' }
SpoofNameTest >> testProblemsAreInTheOrderOfTheName [

	self assert: '0069 0307 200B 0436' kinds: #( hiddenMark restrictedCharacter mixedScripts )
]

{ #category : 'tests - characters' }
SpoofNameTest >> testRestrictedCharacters [

	self assert: '0061 200B 0062' problems: #( 'U+200B at 2: not for names, of the type Default_Ignorable' ).
	self assert: '01C3 0061' problems: #( 'U+01C3 at 1: not for names, of the type Technical' ).
	self assert: '0061 0020 0062' kinds: #( restrictedCharacter ).
	self assert: '0061 202E 0062' kinds: #( restrictedCharacter ).
	self assert: (self name: '0061 200B 0062') restrictionLevel equals: #unrestricted
]

{ #category : 'tests' }
SpoofNameTest >> testSafeNames [
	"Words of many languages."

	#( 'printOn:' 'at:put:' 'x_1' ) do: [ :each | self assert: (SpoofName on: each) isSafe ].
	self assert: '00E9 0074 00E9' problems: #(  ).
	self assert: '0065 0301 0074 0065 0301' problems: #(  ).
	self assert: '041F 0440 0438 0432 0435 0442' problems: #(  ).
	self assert: '0645 0631 062D 0628 0627' problems: #(  ).
	self assert: '05E9 05DC 05D5 05DD' problems: #(  ).
	self assert: '65E5 672C 8A9E 306E 540D 524D' problems: #(  ).
	self assert: 'D55C AE00' problems: #(  )
]

{ #category : 'tests - scripts' }
SpoofNameTest >> testScriptsLetLatinGoWithJapanese [
	"Only the Cyrillic letter is wrong, whichever of the two others has more letters."

	self assert: '0061 5207 306D 30AC' problems: #(  ).
	self assert: '0061 5207 306D 30AC 0436' problems: #( 'U+0436 at 5: Cyrillic in a name that is mostly Han' ).
	self assert: '0061 0062 0063 306D 0436' problems: #( 'U+0436 at 5: Cyrillic in a name that is mostly Hiragana' )
]

{ #category : 'tests - scripts' }
SpoofNameTest >> testScriptsNameTheSmallerPart [

	self
		assert: '0070 0430 0079 0070 0430 006C'
		problems: #( 'U+0430 at 2: Cyrillic in a name that is mostly Latin' 'U+0430 at 5: Cyrillic in a name that is mostly Latin' ).
	self assert: '0421 0442 0440 043E 043A 0061' problems: #( 'U+0061 at 6: Latin in a name that is mostly Cyrillic' ).
	self assert: '0061 0062 0063 0436 0436' problems: #( 'U+0436 U+0436 at 4: Cyrillic in a name that is mostly Latin' )
]

{ #category : 'tests - scripts' }
SpoofNameTest >> testScriptsThatGoTwoByTwoOnly [
	"Han goes with Hiragana and with Hangul, but the three together are no writing system."

	self assert: '5207 306D D55C' problems: #( 'U+D55C at 3: Hangul in a name that is mostly Han' )
]
