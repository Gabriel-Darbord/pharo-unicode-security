"
I am a pair of names with the answers of the class `SpoofChecker` of ICU4J: one line of the file that `scripts/compare/SpoofCheckerCases.java` writes. That program says what each field is.

I know which questions this library answers in another way.
"
Class {
	#name : 'SpoofICUCase',
	#superclass : 'Object',
	#instVars : [
		'fields',
		'characters',
		'builderClass'
	],
	#category : 'UnicodeSecurity-Tests-Comparison',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Comparison'
}

{ #category : 'instance creation' }
SpoofICUCase class >> on: aLine [

	^ self new setFields: ($; split: aLine)
]

{ #category : 'accessing' }
SpoofICUCase class >> questions [
	"Answer the names of the fields that follow the two strings."

	^ #( firstSkeletonToRight secondSkeletonToRight firstSkeletonToLeft secondSkeletonToLeft kindToRight kindToLeft firstLevel
	     secondLevel firstDigits secondDigits )
]

{ #category : 'instance creation' }
SpoofICUCase class >> readFrom: aFile [
	"Answer the cases of the file. A line that begins with # is a comment."

	^ aFile contents lines reject: [ :each | each isEmpty or: [ each first = $# ] ] thenCollect: [ :each | self on: each ]
]

{ #category : 'accessing' }
SpoofICUCase >> answers [
	"Answer the ones of this library, written as in the file."

	| first second firstName secondName toRight toLeft |
	first := self first.
	second := self second.
	toRight := builderClass level: 0 characters: characters.
	toLeft := builderClass level: 1 characters: characters.
	firstName := self nameOf: first.
	secondName := self nameOf: second.
	^ {
		  (self hex: (toRight skeletonOf: first)).
		  (self hex: (toRight skeletonOf: second)).
		  (self hex: (toLeft skeletonOf: first)).
		  (self hex: (toLeft skeletonOf: second)).
		  (self kindBy: toRight).
		  (self kindBy: toLeft).
		  firstName restrictionLevel asString.
		  secondName restrictionLevel asString.
		  firstName digitSystems size asString.
		  secondName digitSystems size asString }
]

{ #category : 'accessing' }
SpoofICUCase >> builderClass: aClass [

	builderClass := aClass
]

{ #category : 'accessing' }
SpoofICUCase >> characters: someCharacters [

	characters := someCharacters
]

{ #category : 'accessing' }
SpoofICUCase >> differences [
	"Answer for each question with another answer an association: its name to the answers of ICU and of this library."

	| ours |
	ours := self answers.
	^ (1 to: self class questions size) select: [ :index | (ours at: index) ~= (fields at: index + 2) ] thenCollect: [ :index |
			  (self class questions at: index) -> {
				  (fields at: index + 2).
				  (ours at: index) } ]
]

{ #category : 'accessing' }
SpoofICUCase >> first [

	^ SpoofDataFiles stringOf: (fields at: 1)
]

{ #category : 'testing' }
SpoofICUCase >> hasControl: aString [

	^ aString asArray anySatisfy: [ :each | (characters generalCategoryOf: each asInteger) == #Cc ]
]

{ #category : 'testing' }
SpoofICUCase >> hasExplainedSkeleton [
	"When a skeleton is another one, the kind can be another one too."

	^ self differences anySatisfy: [ :each | (each key includesSubstring: 'Skeleton') and: [ self isExplained: each ] ]
]

{ #category : 'testing' }
SpoofICUCase >> hasMarkAfterInvisible: aString [

	^ (2 to: aString size) anySatisfy: [ :index |
		  (characters isMark: (aString at: index) asInteger) and: [ characters isIgnorable: (aString at: index - 1) asInteger ] ]
]

{ #category : 'private' }
SpoofICUCase >> hex: aString [

	^ ' ' join: (aString asArray collect: [ :each | each asInteger printPaddedWith: $0 to: 4 base: 16 ])
]

{ #category : 'initialization' }
SpoofICUCase >> initialize [

	super initialize.
	characters := SpoofCharacters current.
	builderClass := SpoofSkeletonBuilder
]

{ #category : 'testing' }
SpoofICUCase >> isAllowedInAnotherForm: aString [
	"ICU looks at each character as it is. Section 3.1 of UTS #39 allows a character when an equivalent form is allowed."

	^ (self nameOf: aString) restrictedCharacters isEmpty and: [
		  aString asArray anySatisfy: [ :each | (characters isAllowed: each asInteger) not ] ]
]

{ #category : 'testing' }
SpoofICUCase >> isExplained: aDifference [
	"The page docs/testing.md tells each of these reasons."

	| question string icu ours |
	question := aDifference key asString.
	string := (question beginsWith: 'second')
		          ifTrue: [ self second ]
		          ifFalse: [ self first ].
	icu := aDifference value first.
	ours := aDifference value last.
	(question includesSubstring: 'Skeleton') ifTrue: [ ^ self isSkeleton: icu likeSkeleton: ours of: string ].
	(question beginsWith: 'kind') ifTrue: [ ^ (self isKind: icu likeKind: ours) or: [ self hasExplainedSkeleton ] ].
	^ (question endsWith: 'Level') and: [ self isLevel: icu likeLevel: ours of: string ]
]

{ #category : 'testing' }
SpoofICUCase >> isKind: icu likeKind: ours [
	"ICU4J 79 does not have the script Hntl, Han with Latin, which UTS #39 has since its version 18.0.0. A Latin word and a word in Latin and Han have a script in common here, and none in ICU."

	^ ours = 'singleScript' and: [
			  icu isNotEmpty and: [
				  ((characters resolvedScriptsOf: self first) & (characters resolvedScriptsOf: self second)) codes asArray = #( Hntl ) ] ]
]

{ #category : 'testing' }
SpoofICUCase >> isLevel: icu likeLevel: ours of: aString [

	(icu = 'highlyRestrictive' and: [ ours = 'singleScript' ]) ifTrue: [
		^ (characters resolvedScriptsOf: aString) codes asArray = #( Hntl ) ].
	icu = 'unrestricted' ifTrue: [ ^ self isAllowedInAnotherForm: aString ].
	^ icu = 'moderatelyRestrictive' and: [ ours = 'minimallyRestrictive' and: [ self mixesLatinWithUnusualScript: aString ] ]
]

{ #category : 'testing' }
SpoofICUCase >> isSkeleton: icu likeSkeleton: ours of: aString [
	"The two have the same characters, in another order. The standard leaves two orders open:
	- A mark that follows an invisible character. The rule L3 of the bidirectional algorithm puts the mark after its base. For ICU the base is the invisible character; here it is the visible one.
	- A control character such as U+001B. The rule X9 takes it out of the text, so that the algorithm gives it no place."

	^ icu substrings sort = ours substrings sort and: [ (self hasMarkAfterInvisible: aString) or: [ self hasControl: aString ] ]
]

{ #category : 'private' }
SpoofICUCase >> kindBy: aSkeletonBuilder [

	^ (SpoofComparison of: self first with: self second builder: aSkeletonBuilder) kind
		  ifNil: [ '' ]
		  ifNotNil: [ :kind | kind asString ]
]

{ #category : 'testing' }
SpoofICUCase >> mixesLatinWithUnusualScript: aString [
	"Section 5.2 of UTS #39 asks for Latin and one other Recommended script in the level Moderately Restrictive. ICU takes any other script than Cyrillic, Greek and Cherokee. Such a name has digits that several scripts use, and a script that is not Recommended is the only one that has them all."

	| scripts |
	scripts := characters resolvedScriptsOf:
		           (aString reject: [ :each | (characters augmentedScriptsOf: each asInteger) includes: #Latn ]).
	^ (scripts isEmpty or: [ scripts intersects: SpoofScripts recommended ]) not
]

{ #category : 'private' }
SpoofICUCase >> nameOf: aString [

	^ SpoofName on: aString profile: (SpoofProfile characters: characters allowsJoiners: false)
]

{ #category : 'accessing' }
SpoofICUCase >> second [

	^ SpoofDataFiles stringOf: (fields at: 2)
]

{ #category : 'initialization' }
SpoofICUCase >> setFields: someStrings [

	fields := someStrings asArray
]
