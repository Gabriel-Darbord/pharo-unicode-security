"
I say whether a name is safe, and when it is not, which character is suspicious, where it is, and why.

```smalltalk
| name |
name := SpoofName on: 'p' , 16r430 asCharacter asString , 'ypal'.
name isSafe. ""false""
name problems first description. ""'U+0430 at 2: Cyrillic in a name that is mostly Latin'""
name restrictionLevel. ""#minimallyRestrictive""
(SpoofName on: 'paypal') isSafe. ""true""
```

`restrictionLevel` answers a level of section 5.2 of UTS #39. `levels` lists them, from the strictest. A name is safe up to `#highlyRestrictive`, where Latin can only be mixed with the scripts of Chinese, Japanese or Korean. `limit:` takes another level.

The kinds of the problems are:

- `#restrictedCharacter`: the profile does not have this character;
- `#joiner`: an invisible joiner that has no effect at this place;
- `#mixedScripts`: characters of a script that the rest of the name does not use;
- `#mixedDigits`: a digit of another number system than the first digit (section 5.3);
- `#repeatedMark`, `#manyMarks` and `#hiddenMark`: marks that cannot be seen, or that cover the letter (section 5.4).

A name can be safe and still look like another one. `SpoofNameGroups` finds that when the other names are known, and `SpoofLookAlikes` when they are not.
"
Class {
	#name : 'SpoofName',
	#superclass : 'Object',
	#instVars : [
		'string',
		'profile',
		'limit'
	],
	#category : 'UnicodeSecurity-Names',
	#package : 'UnicodeSecurity',
	#tag : 'Names'
}

{ #category : 'accessing' }
SpoofName class >> levels [
	"Answer the restriction levels of section 5.2 of UTS #39, the strictest first."

	^ #( asciiOnly singleScript highlyRestrictive moderatelyRestrictive minimallyRestrictive unrestricted )
]

{ #category : 'instance creation' }
SpoofName class >> on: aString [
	"The name must keep to the General Security Profile."

	^ self on: aString profile: SpoofProfile generalSecurity
]

{ #category : 'instance creation' }
SpoofName class >> on: aString profile: aProfile [

	^ self new setString: aString profile: aProfile
]

{ #category : 'accessing' }
SpoofName >> characters [

	^ profile characters
]

{ #category : 'private' }
SpoofName >> commonOf: someSets [

	^ someSets inject: SpoofScripts all into: [ :sum :each | sum & each ]
]

{ #category : 'accessing' }
SpoofName >> digitSystems [
	"Answer the digit zero of each number system in the name, in the order in which they come."

	| zeros |
	zeros := OrderedCollection new.
	self digitsDo: [ :index :zero | (zeros includes: zero) ifFalse: [ zeros add: zero ] ].
	^ zeros asArray
]

{ #category : 'private' }
SpoofName >> digitsDo: aBlock [
	"Give the block the place of each decimal digit and the zero of its number system. Unicode writes the ten digits of a system one after the other."

	string withIndexDo: [ :each :index |
			(self characters digitValueOf: each asInteger) ifNotNil: [ :value |
				aBlock value: index value: (each asInteger - value) asCharacter ] ]
]

{ #category : 'private' }
SpoofName >> hidesADot: somePoints [
	"Answer whether U+0307, a dot above, is on a letter that is drawn with a dot, or on one that looks like such a letter without its dot. Marks at other places than above the letter do not come between the two."

	| hasDot |
	hasDot := false.
	somePoints do: [ :each |
			(hasDot and: [ each = 16r307 ]) ifTrue: [ ^ true ].
			(#( 0 230 ) includes: (self characters combiningClassOf: each)) ifTrue: [ hasDot := self isDotted: each ] ].
	^ false
]

{ #category : 'initialization' }
SpoofName >> initialize [

	super initialize.
	limit := #highlyRestrictive
]

{ #category : 'private' }
SpoofName >> isDotted: aCodePoint [

	^ (self characters isSoftDotted: aCodePoint) or: [
		  self characters isSoftDotted: (self characters prototypeOf: aCodePoint) last asInteger ]
]

{ #category : 'testing' }
SpoofName >> isSafe [

	^ self problems isEmpty
]

{ #category : 'private' }
SpoofName >> isStricter: aLevel than: anotherLevel [

	^ (self class levels indexOf: aLevel) < (self class levels indexOf: anotherLevel)
]

{ #category : 'testing' }
SpoofName >> isWithin: aLevel [
	"Answer whether the name keeps to this level or to a stricter one."

	^ (self isStricter: aLevel than: self restrictionLevel) not
]

{ #category : 'accessing' }
SpoofName >> limit: aLevel [
	"Take one of `levels`: up to it, a mix of scripts is no problem. Whether a name is ASCII is no question of a mix, so `asciiOnly` is refused; ask `isAsciiString` of the string."

	(self class levels allButFirst includes: aLevel) ifFalse: [ NotFound signalFor: aLevel in: self class levels allButFirst ].
	limit := aLevel
]

{ #category : 'private' }
SpoofName >> mainScriptIn: someSets [
	"Answer the code of the script that goes with most of the characters. When two are equal, take the one that comes first."

	| best most |
	most := 0.
	self scriptSets do: [ :set |
			set codes do: [ :each |
					| allowed count |
					allowed := self scriptsWith: each.
					count := someSets count: [ :other | other intersects: allowed ].
					count > most ifTrue: [
							most := count.
							best := each ] ] ].
	^ best
]

{ #category : 'private' }
SpoofName >> markProblemsFrom: start to: stop [
	"The place of the problem is the one of the letter with its marks."

	| points marks problems |
	points := (SpoofNormalizer on: self characters) decomposed:
		          ((string copyFrom: start to: stop) asArray collect: [ :each | each asInteger ]).
	marks := points select: [ :each | self characters isNonspacingMark: each ].
	problems := OrderedCollection new.
	marks asSet size < marks size ifTrue: [
			problems add: (self
					 problem: #repeatedMark
					 from: start
					 to: stop
					 reason: 'the same mark twice, which looks like one') ].
	marks size > 4 ifTrue: [
			problems add: (self
					 problem: #manyMarks
					 from: start
					 to: stop
					 reason: 'more than four marks on one letter') ].
	(self hidesADot: points) ifTrue: [
			problems add: (self
					 problem: #hiddenMark
					 from: start
					 to: stop
					 reason: 'a dot on a letter that has a dot already') ].
	^ problems
]

{ #category : 'problems' }
SpoofName >> misplacedJoiners [

	^ (profile misplacedJoinersIn: string) collect: [ :index |
			  self
				  problem: #joiner
				  from: index
				  to: index
				  reason: 'an invisible joiner that changes nothing here' ]
]

{ #category : 'problems' }
SpoofName >> mixedDigits [

	| first problems |
	problems := OrderedCollection new.
	self digitsDo: [ :index :zero |
			first ifNil: [ first := zero ].
			zero = first ifFalse: [
					problems add: (self
							 problem: #mixedDigits
							 from: index
							 to: index
							 reason: 'a digit of another number system than the first digit') ] ].
	^ problems
]

{ #category : 'problems' }
SpoofName >> mixedScripts [
	"Name the characters that do not go with the main script. The main script is the one that goes with most characters."

	| sets main allowed problems start |
	(self isStricter: limit than: self scriptLevel) ifFalse: [ ^ #(  ) ].
	sets := string asArray collect: [ :each | self characters augmentedScriptsOf: each asInteger ].
	main := self mainScriptIn: sets.
	allowed := self scriptsWith: main.
	problems := OrderedCollection new.
	start := 0.
	sets withIndexDo: [ :each :index |
			(each intersects: allowed)
				ifTrue: [ start := 0 ]
				ifFalse: [
						(start > 0 and: [ (sets at: start) = each ])
							ifTrue: [ problems removeLast ]
							ifFalse: [ start := index ].
						problems add: (self scriptProblemFrom: start to: index main: main) ] ].
	^ problems
]

{ #category : 'printing' }
SpoofName >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	string printOn: aStream.
	aStream nextPut: $)
]

{ #category : 'private' }
SpoofName >> problem: aKind from: start to: stop reason: aString [

	^ SpoofProblem
		  kind: aKind
		  in: string
		  from: start
		  to: stop
		  reason: aString
]

{ #category : 'accessing' }
SpoofName >> problems [
	"Answer the problems in the order of the string."

	^ (self restrictedCharacters , self misplacedJoiners , self mixedScripts , self mixedDigits , self suspiciousMarks) asArray
		  sort: [ :a :b | a start <= b start ]
]

{ #category : 'problems' }
SpoofName >> restrictedCharacters [

	^ (profile restrictedIndicesIn: string) collect: [ :index |
			  self
				  problem: #restrictedCharacter
				  from: index
				  to: index
				  reason:
				  ('not for names, of the type {1}' format: { (', ' join: (self characters identifierTypesOf: (string at: index) asInteger)) }) ]
]

{ #category : 'accessing' }
SpoofName >> restrictionLevel [
	"Answer one of `levels`, by the steps of section 5.2 of UTS #39."

	^ ((profile restrictedIndicesIn: string) isEmpty and: [ (profile misplacedJoinersIn: string) isEmpty ])
		  ifTrue: [ self scriptLevel ]
		  ifFalse: [ #unrestricted ]
]

{ #category : 'accessing' }
SpoofName >> scriptLevel [
	"Answer the level that the scripts give, for a name with any characters."

	| sets common |
	string isAsciiString ifTrue: [ ^ #asciiOnly ].
	sets := self scriptSets.
	(self commonOf: sets) isEmpty ifFalse: [ ^ #singleScript ].
	common := self commonOf: (sets reject: [ :each | each includes: #Latn ]).
	(common intersects: (SpoofScripts withCodes: #( Hanb Jpan Kore ))) ifTrue: [ ^ #highlyRestrictive ].
	^ (common intersects: (SpoofScripts withCodes: (SpoofScripts recommendedCodes copyWithoutAll: #( Cyrl Grek ))))
		  ifTrue: [ #moderatelyRestrictive ]
		  ifFalse: [ #minimallyRestrictive ]
]

{ #category : 'private' }
SpoofName >> scriptNamesOf: aCharacter [

	^ ' or ' join: (self characters scriptsOf: aCharacter asInteger) longNames
]

{ #category : 'private' }
SpoofName >> scriptProblemFrom: start to: stop main: aCode [

	| main |
	main := string detect: [ :each |
			        | scripts |
			        scripts := self characters augmentedScriptsOf: each asInteger.
			        scripts isAll not and: [ scripts includes: aCode ] ].
	^ self
		  problem: #mixedScripts
		  from: start
		  to: stop
		  reason: ('{1} in a name that is mostly {2}' format: {
					   (self scriptNamesOf: (string at: start)).
					   (self scriptNamesOf: main) })
]

{ #category : 'accessing' }
SpoofName >> scriptSets [
	"Answer the different augmented script sets of the characters, without the set of all scripts. UTS #39 calls them the SOSS."

	| sets |
	sets := string asArray collect: [ :each | self characters augmentedScriptsOf: each asInteger ] as: OrderedCollection.
	sets removeAllSuchThat: [ :each | each isAll ].
	sets removeDuplicates.
	^ sets
]

{ #category : 'accessing' }
SpoofName >> scripts [
	"Answer the resolved script set: the scripts that all the characters have in common."

	^ self characters resolvedScriptsOf: string
]

{ #category : 'private' }
SpoofName >> scriptsWith: aCode [
	"Answer the scripts that go with this one. Latin letters go with Chinese, Japanese and Korean at the level highlyRestrictive."

	| isWithLatin |
	isWithLatin := (#( Hanb Jpan Kore ) includes: aCode) and: [ (self isStricter: limit than: #highlyRestrictive) not ].
	^ SpoofScripts withCodes: (isWithLatin
			   ifTrue: [
					   {
						   aCode.
						   #Latn } ]
			   ifFalse: [ { aCode } ])
]

{ #category : 'initialization' }
SpoofName >> setString: aString profile: aProfile [

	string := aString.
	profile := aProfile
]

{ #category : 'problems' }
SpoofName >> suspiciousMarks [
	"The marks are looked at in the form D, one letter with its marks after the other."

	| start stop problems |
	string isAsciiString ifTrue: [ ^ #(  ) ].
	problems := OrderedCollection new.
	start := 1.
	[ start <= string size ] whileTrue: [
			stop := start.
			[ stop < string size and: [ self characters isNonspacingMark: (string at: stop + 1) asInteger ] ] whileTrue: [
				stop := stop + 1 ].
			problems addAll: (self markProblemsFrom: start to: stop).
			start := stop + 1 ].
	^ problems
]
