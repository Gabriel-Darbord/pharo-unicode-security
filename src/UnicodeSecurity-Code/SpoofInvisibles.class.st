"
I find the characters of a string that nobody can see and that the text does not need.

A character is invisible when it is a control character other than a tab or the end of a line, a format character, a character with the property Default_Ignorable_Code_Point, or the empty braille pattern U+2800. The signs that Unicode calls format characters and that are drawn, such as the Arabic number sign, are not invisible.

A text needs an invisible character here:

- a joiner where it changes how a word looks, or between two emoji;
- a variation selector after a sign, a Han character or a Mongolian letter, or in a keycap;
- a direction mark in a string with letters from right to left, if its effect ends in the string and it is no override;
- a zero width space or a word joiner beside a letter of Thai, Lao, Khmer or Burmese, which have no spaces between words;
- the tag characters of a flag.

An example, with a zero width space:

```smalltalk
(SpoofInvisibles on: 'admin' , (String with: (Character value: 16r200B))) intervals. ""{(6 to: 6)}""
```
"
Class {
	#name : 'SpoofInvisibles',
	#superclass : 'Object',
	#instVars : [
		'string',
		'characters',
		'joiners',
		'hasDirection'
	],
	#category : 'UnicodeSecurity-Code-Model',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Model'
}

{ #category : 'instance creation' }
SpoofInvisibles class >> on: aString [

	^ self new setString: aString
]

{ #category : 'private' }
SpoofInvisibles >> hasDirection [
	"Answer whether the string has letters from right to left, and no direction mark acts after its end."

	^ hasDirection ifNil: [
			  hasDirection := (string anySatisfy: [ :each | self isRightToLeftLetter: each asInteger ]) and: [
				                  (BidiMarkFinder on: string) unterminatedMarks isEmpty ] ]
]

{ #category : 'testing' }
SpoofInvisibles >> hasInvisibles [
	"Answer whether the string has an invisible character, needed or not."

	^ string anySatisfy: [ :each | self isInvisible: each asInteger ]
]

{ #category : 'private' }
SpoofInvisibles >> hasVariantAt: index [

	| point |
	point := self pointAt: index - 1.
	^ point < 128
		  ifTrue: [ (self pointAt: index + 1) = 16r20E3 ]
		  ifFalse: [
				  (#( So Sm Sk Po ) includes: (characters generalCategoryOf: point)) or: [
					  (characters isLetter: point) and: [ self is: point in: #( Hani Mong Phag Mymr ) ] ] ]
]

{ #category : 'accessing' }
SpoofInvisibles >> indexes [
	"Answer the places of all invisible characters, also of those that the text needs."

	^ (1 to: string size) select: [ :each | self isInvisible: (self pointAt: each) ]
]

{ #category : 'accessing' }
SpoofInvisibles >> intervals [
	"Answer the runs of invisible characters that the text does not need."

	| index |
	self hasInvisibles ifFalse: [ ^ #(  ) ].
	index := 1.
	^ Array streamContents: [ :stream |
			  [ index <= string size ] whileTrue: [
					  | start |
					  start := index.
					  [ index <= string size and: [ self isSuspiciousAt: index ] ] whileTrue: [ index := index + 1 ].
					  index > start
						  ifTrue: [ stream nextPut: (start to: index - 1) ]
						  ifFalse: [ index := index + 1 ] ] ]
]

{ #category : 'private' }
SpoofInvisibles >> is: aCodePoint in: someCodes [
	"A character of all scripts is in none of these."

	| scripts |
	scripts := characters scriptsOf: aCodePoint.
	^ scripts isAll not and: [ someCodes anySatisfy: [ :each | scripts includes: each ] ]
]

{ #category : 'testing' }
SpoofInvisibles >> isDirectionMark: aCodePoint [
	"An override is not in the list: no text needs one."

	^ (aCodePoint between: 16r2066 and: 16r2069) or: [ #( 16r61C 16r200E 16r200F 16r202A 16r202B 16r202C ) includes: aCodePoint ]
]

{ #category : 'testing' }
SpoofInvisibles >> isDrawnFormat: aCodePoint [
	"Arabic, Syriac and Kaithi signs that are drawn around or before a number, and the signs that arrange Egyptian hieroglyphs."

	^ (aCodePoint between: 16r600 and: 16r605) or: [
		  (aCodePoint between: 16r13430 and: 16r1343F) or: [
			  #( 16r6DD 16r70F 16r890 16r891 16r8E2 16r110BD 16r110CD ) includes: aCodePoint ] ]
]

{ #category : 'private' }
SpoofInvisibles >> isInFlagAt: index [
	"A flag of a region is a black flag, then tags, then the tag that ends it."

	| start stop |
	start := index.
	[ self isTag: (self pointAt: start - 1) ] whileTrue: [ start := start - 1 ].
	stop := index.
	[ self isTag: (self pointAt: stop + 1) ] whileTrue: [ stop := stop + 1 ].
	^ (self pointAt: start - 1) = 16r1F3F4 and: [ (self pointAt: stop) = 16rE007F and: [ stop - start between: 3 and: 6 ] ]
]

{ #category : 'private' }
SpoofInvisibles >> isInTextWithoutSpacesAt: index [

	^ {
		  (index - 1).
		  (index + 1) } anySatisfy: [ :each | self is: (self pointAt: each) in: #( Thai Laoo Khmr Mymr ) ]
]

{ #category : 'testing' }
SpoofInvisibles >> isInvisible: aCodePoint [

	aCodePoint < 32 ifTrue: [ ^ (#( 9 10 13 ) includes: aCodePoint) not ].
	aCodePoint < 127 ifTrue: [ ^ false ].
	aCodePoint < 160 ifTrue: [ ^ true ].
	(characters isIgnorable: aCodePoint) ifTrue: [ ^ true ].
	aCodePoint = 16r2800 ifTrue: [ ^ true ].
	^ (characters generalCategoryOf: aCodePoint) == #Cf and: [ (self isDrawnFormat: aCodePoint) not ]
]

{ #category : 'testing' }
SpoofInvisibles >> isNeededAt: index [

	| point |
	point := self pointAt: index.
	(SpoofJoiners isJoiner: point) ifTrue: [ ^ (self joiners isGoodAt: index) or: [ self joinsEmojiAt: index ] ].
	(self isVariationSelector: point) ifTrue: [ ^ self hasVariantAt: index ].
	(self isDirectionMark: point) ifTrue: [ ^ self hasDirection ].
	(#( 16r200B 16r2060 ) includes: point) ifTrue: [ ^ self isInTextWithoutSpacesAt: index ].
	^ (self isTag: point) and: [ self isInFlagAt: index ]
]

{ #category : 'testing' }
SpoofInvisibles >> isRightToLeftLetter: aCodePoint [
	"A direction mark has the type of a letter, and is none."

	aCodePoint < 16r590 ifTrue: [ ^ false ].
	^ (#( 'R' 'AL' ) includes: (BidiCharacters current typeNameOf: aCodePoint) asString) and: [
		  (characters isIgnorable: aCodePoint) not ]
]

{ #category : 'testing' }
SpoofInvisibles >> isSignAt: index [
	"Emoji are among the signs. The colour of a skin is a sign too."

	^ #( So Sm Sk ) includes: (characters generalCategoryOf: (self pointAt: index))
]

{ #category : 'testing' }
SpoofInvisibles >> isSuspiciousAt: index [

	^ (self isInvisible: (self pointAt: index)) and: [ (self isNeededAt: index) not ]
]

{ #category : 'testing' }
SpoofInvisibles >> isTag: aCodePoint [

	^ aCodePoint between: 16rE0020 and: 16rE007F
]

{ #category : 'testing' }
SpoofInvisibles >> isVariationSelector: aCodePoint [

	^ (aCodePoint between: 16rFE00 and: 16rFE0F) or: [
		  (aCodePoint between: 16rE0100 and: 16rE01EF) or: [ (aCodePoint between: 16r180B and: 16r180D) or: [ aCodePoint = 16r180F ] ] ]
]

{ #category : 'private' }
SpoofInvisibles >> joiners [

	^ joiners ifNil: [ joiners := SpoofJoiners on: string ]
]

{ #category : 'private' }
SpoofInvisibles >> joinsEmojiAt: index [

	| before |
	before := index - ((self isVariationSelector: (self pointAt: index - 1))
		           ifTrue: [ 2 ]
		           ifFalse: [ 1 ]).
	^ (self pointAt: index) = 16r200D and: [ (self isSignAt: before) and: [ self isSignAt: index + 1 ] ]
]

{ #category : 'accessing' }
SpoofInvisibles >> nameAt: index [
	"Answer a short name of Unicode, such as RLO or ZWSP, or the code point when there is none."

	| point |
	point := self pointAt: index.
	^ (BidiMark index: index codePoint: point type: (BidiCharacters current typeOf: point)) name asString
]

{ #category : 'private' }
SpoofInvisibles >> pointAt: index [
	"Outside the string is a space."

	^ (index between: 1 and: string size)
		  ifTrue: [ (string at: index) asInteger ]
		  ifFalse: [ 32 ]
]

{ #category : 'initialization' }
SpoofInvisibles >> setString: aString [

	string := aString.
	characters := SpoofCharacters current
]
