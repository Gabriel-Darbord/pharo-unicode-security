"
I know the characters: what each one looks like, its scripts, and whether a safe name may have it. There is one of me, `SpoofCharacters current`, made from `SpoofData` when it is first asked for.

```smalltalk
| characters |
characters := SpoofCharacters current.
characters prototypeOf: 16r430. ""'a'""
characters scriptsOf: 16r430. ""SpoofScripts(Cyrl)""
characters isAllowed: 16r430. ""true""
characters identifierTypesOf: 16r2170. ""#(#Not_NFKC)""
```

All questions take a code point, not a character.

Many code points have the same properties. The properties are kept once, in a record: one place in the collections `scripts`, `typeMasks`, `categories` and so on. The code points are cut into blocks of 64, and equal blocks are kept once: `blockStarts` says where the block of a code point begins in `recordIndices`.
"
Class {
	#name : 'SpoofCharacters',
	#superclass : 'Object',
	#instVars : [
		'blockStarts',
		'recordIndices',
		'scripts',
		'augmentedScripts',
		'typeMasks',
		'categories',
		'combiningClasses',
		'joiningTypes',
		'digits',
		'flags',
		'prototypes',
		'decompositions',
		'compositions',
		'intentionalPairs',
		'pieces'
	],
	#classVars : [
		'CompositionExclusionFlag',
		'DecompositionFlag',
		'DependentVowelFlag',
		'IgnorableFlag',
		'PrototypeFlag',
		'SoftDottedFlag'
	],
	#classInstVars : [
		'current'
	],
	#category : 'UnicodeSecurity-Data',
	#package : 'UnicodeSecurity',
	#tag : 'Data'
}

{ #category : 'constants' }
SpoofCharacters class >> blockSize [
	"Blocks of 64 code points make the smallest tables."

	^ 64
]

{ #category : 'constants' }
SpoofCharacters class >> compositionExclusionFlag [

	^ CompositionExclusionFlag
]

{ #category : 'accessing' }
SpoofCharacters class >> current [

	^ current ifNil: [ current := self readFrom: SpoofData unpackedBytes readStream ]
]

{ #category : 'constants' }
SpoofCharacters class >> decompositionFlag [

	^ DecompositionFlag
]

{ #category : 'constants' }
SpoofCharacters class >> dependentVowelFlag [

	^ DependentVowelFlag
]

{ #category : 'constants' }
SpoofCharacters class >> generalCategories [
	"A record holds the place in this list."

	^ #( Cn Cc Cf Co Cs Ll Lm Lo Lt Lu Mc Me Mn Nd Nl No Pc Pd Pe Pf Pi Po Ps Sc Sk Sm So Zl Zp Zs )
]

{ #category : 'constants' }
SpoofCharacters class >> identifierTypes [
	"The types of table 1 of UTS #39. A record holds one bit for each."

	^ #( Recommended Inclusion Uncommon_Use Technical Obsolete Limited_Use Exclusion Not_XID Not_NFKC Default_Ignorable
	     Deprecated Not_Character )
]

{ #category : 'constants' }
SpoofCharacters class >> ignorableFlag [

	^ IgnorableFlag
]

{ #category : 'class initialization' }
SpoofCharacters class >> initialize [

	SoftDottedFlag := 1.
	IgnorableFlag := 2.
	DependentVowelFlag := 4.
	PrototypeFlag := 8.
	DecompositionFlag := 16.
	CompositionExclusionFlag := 32.
	self reset
]

{ #category : 'constants' }
SpoofCharacters class >> joiningTypes [
	"A record holds the place in this list."

	^ #( U C D L R T )
]

{ #category : 'constants' }
SpoofCharacters class >> prototypeFlag [

	^ PrototypeFlag
]

{ #category : 'instance creation' }
SpoofCharacters class >> readFrom: aStream [

	^ self new setFrom: aStream
]

{ #category : 'class initialization' }
SpoofCharacters class >> reset [
	"Free the tables. The next question makes them again from SpoofData."

	current := nil
]

{ #category : 'constants' }
SpoofCharacters class >> softDottedFlag [

	^ SoftDottedFlag
]

{ #category : 'initialization' }
SpoofCharacters >> augmentedFrom: someSets [
	"Records with equal sets share the augmented one."

	| augmented |
	augmented := IdentityDictionary new.
	someSets do: [ :each | augmented at: each put: each augmented ].
	^ scripts collect: [ :each | augmented at: each ]
]

{ #category : 'accessing' }
SpoofCharacters >> augmentedScriptsOf: aCodePoint [
	"Answer the augmented script set of section 5.1 of UTS #39."

	^ augmentedScripts at: (self recordOf: aCodePoint)
]

{ #category : 'accessing' }
SpoofCharacters >> combiningClassOf: aCodePoint [

	^ combiningClasses at: (self recordOf: aCodePoint)
]

{ #category : 'initialization' }
SpoofCharacters >> composeAll [
	"The key of a composition holds its two code points."

	compositions := Dictionary new.
	decompositions keysAndValuesDo: [ :codePoint :parts |
			((self flagsOf: codePoint) anyMask: CompositionExclusionFlag) ifFalse: [
				compositions at: (self keyOf: parts first with: parts second) put: codePoint ] ]
]

{ #category : 'mapping' }
SpoofCharacters >> compositionOf: aCodePoint with: anotherCodePoint [
	"Answer nil when the two do not make one character."

	^ compositions at: (self keyOf: aCodePoint with: anotherCodePoint) ifAbsent: [ nil ]
]

{ #category : 'mapping' }
SpoofCharacters >> decompositionOf: aCodePoint [
	"Answer the canonical decomposition in one step, or nil. The syllables of Hangul have none here: SpoofNormalizer computes them."

	^ (self hasDecomposition: aCodePoint) ifTrue: [ decompositions at: aCodePoint ifAbsent: [ nil ] ]
]

{ #category : 'mapping' }
SpoofCharacters >> decompositionOf: aCodePoint do: aBlock [

	decompositions at: aCodePoint do: aBlock
]

{ #category : 'enumerating' }
SpoofCharacters >> decompositionsDo: aBlock [

	decompositions keysAndValuesDo: aBlock
]

{ #category : 'accessing' }
SpoofCharacters >> digitValueOf: aCodePoint [
	"Answer nil when the character is not a decimal digit."

	| digit |
	digit := digits at: (self recordOf: aCodePoint).
	^ digit = 0 ifFalse: [ digit - 1 ]
]

{ #category : 'private' }
SpoofCharacters >> flagsOf: aCodePoint [

	^ flags at: (self recordOf: aCodePoint)
]

{ #category : 'accessing' }
SpoofCharacters >> generalCategoryOf: aCodePoint [

	^ categories at: (self recordOf: aCodePoint)
]

{ #category : 'testing' }
SpoofCharacters >> hasDecomposition: aCodePoint [

	^ (self flagsOf: aCodePoint) anyMask: DecompositionFlag
]

{ #category : 'testing' }
SpoofCharacters >> hasPrototype: aCodePoint [

	^ (self flagsOf: aCodePoint) anyMask: PrototypeFlag
]

{ #category : 'accessing' }
SpoofCharacters >> identifierTypesOf: aCodePoint [
	"Answer the values that IdentifierType.txt gives."

	| mask |
	mask := typeMasks at: (self recordOf: aCodePoint).
	^ self class identifierTypes withIndexSelect: [ :type :index | (mask bitAt: index) = 1 ]
]

{ #category : 'testing' }
SpoofCharacters >> isAllowed: aCodePoint [
	"Answer what IdentifierStatus.txt gives: whether the character is in the General Security Profile. These are the ones of the types Recommended and Inclusion."

	^ (typeMasks at: (self recordOf: aCodePoint)) anyMask: 3
]

{ #category : 'testing' }
SpoofCharacters >> isDependentVowel: aCodePoint [
	"Answer whether the character is a vowel sign of an Indic script."

	^ (self flagsOf: aCodePoint) anyMask: DependentVowelFlag
]

{ #category : 'testing' }
SpoofCharacters >> isIgnorable: aCodePoint [
	"Answer the property Default_Ignorable_Code_Point: such a character is not drawn."

	^ (self flagsOf: aCodePoint) anyMask: IgnorableFlag
]

{ #category : 'testing' }
SpoofCharacters >> isIntentional: aCodePoint with: anotherCodePoint [
	"Answer whether intentional.txt has the pair, in one order or the other: characters that look the same by design, not by chance."

	^ intentionalPairs anySatisfy: [ :pair |
			  (pair first = aCodePoint and: [ pair second = anotherCodePoint ]) or: [
				  pair first = anotherCodePoint and: [ pair second = aCodePoint ] ] ]
]

{ #category : 'testing' }
SpoofCharacters >> isLetter: aCodePoint [

	^ #( Lu Ll Lt Lm Lo ) includes: (self generalCategoryOf: aCodePoint)
]

{ #category : 'testing' }
SpoofCharacters >> isMark: aCodePoint [
	"Answer whether the character combines with the one before."

	^ #( Mn Mc Me ) includes: (self generalCategoryOf: aCodePoint)
]

{ #category : 'testing' }
SpoofCharacters >> isNonspacingMark: aCodePoint [
	"Answer whether the character is drawn over the one before."

	^ #( Mn Me ) includes: (self generalCategoryOf: aCodePoint)
]

{ #category : 'testing' }
SpoofCharacters >> isSingleScript: aString [

	^ (self resolvedScriptsOf: aString) isNotEmpty
]

{ #category : 'testing' }
SpoofCharacters >> isSoftDotted: aCodePoint [
	"Answer whether the letter has a dot that an accent takes away, such as i."

	^ (self flagsOf: aCodePoint) anyMask: SoftDottedFlag
]

{ #category : 'accessing' }
SpoofCharacters >> joiningTypeOf: aCodePoint [
	"Answer one letter, as DerivedJoiningType.txt does: U for a character that never joins."

	^ joiningTypes at: (self recordOf: aCodePoint)
]

{ #category : 'private' }
SpoofCharacters >> keyOf: aCodePoint with: anotherCodePoint [

	^ (aCodePoint bitShift: 21) + anotherCodePoint
]

{ #category : 'accessing' }
SpoofCharacters >> pieces [
	"They take some memory, so they are made when a search for look-alikes needs them."

	^ pieces ifNil: [ pieces := SpoofPieces on: self ]
]

{ #category : 'mapping' }
SpoofCharacters >> prototypeOf: aCodePoint [
	"Answer the string that confusables.txt gives, which is the character itself when the file does not name it."

	^ ((self hasPrototype: aCodePoint)
		   ifTrue: [ prototypes at: aCodePoint ifAbsent: [ { aCodePoint } ] ]
		   ifFalse: [ { aCodePoint } ]) collect: [ :each | Character value: each ] as: String
]

{ #category : 'mapping' }
SpoofCharacters >> prototypeOf: aCodePoint do: aBlock [
	"Give the block each code point of the prototype."

	(self hasPrototype: aCodePoint)
		ifTrue: [ prototypes at: aCodePoint do: aBlock ]
		ifFalse: [ aBlock value: aCodePoint ]
]

{ #category : 'enumerating' }
SpoofCharacters >> prototypesDo: aBlock [
	"Give the block each code point of confusables.txt and the code points of its prototype."

	prototypes keysAndValuesDo: aBlock
]

{ #category : 'initialization' }
SpoofCharacters >> readBlocksFrom: aStream [

	| lengths records all start |
	lengths := BidiData readIntegersFrom: aStream.
	records := lengths collect: [ :each | BidiData readIntegerFrom: aStream ].
	all := DoubleByteArray new: 16r110000.
	start := 1.
	lengths with: records do: [ :length :record |
			all from: start to: start + length - 1 put: record.
			start := start + length ].
	self setBlocksOf: all
]

{ #category : 'initialization' }
SpoofCharacters >> readRecordsFrom: aStream [

	| sets size column |
	sets := (1 to: (BidiData readIntegerFrom: aStream)) collect: [ :each | self scriptsAt: (BidiData readIntegersFrom: aStream) ].
	size := BidiData readIntegerFrom: aStream.
	column := [ (1 to: size) collect: [ :each | BidiData readIntegerFrom: aStream ] ].
	scripts := column value collect: [ :each | sets at: each ].
	augmentedScripts := self augmentedFrom: sets.
	typeMasks := DoubleByteArray withAll: column value.
	categories := column value collect: [ :each | self class generalCategories at: each ].
	combiningClasses := ByteArray withAll: column value.
	joiningTypes := column value collect: [ :each | self class joiningTypes at: each ].
	digits := ByteArray withAll: column value.
	flags := ByteArray withAll: column value
]

{ #category : 'private' }
SpoofCharacters >> recordOf: aCodePoint [
	"Pharo can make characters after the last one of Unicode. They are like U+10FFFF, which is no character."

	aCodePoint > 16r10FFFF ifTrue: [ ^ self recordOf: 16r10FFFF ].
	^ recordIndices at: (blockStarts at: (aCodePoint bitShift: -6) + 1) + (aCodePoint bitAnd: 63) + 1
]

{ #category : 'accessing' }
SpoofCharacters >> resolvedScriptsOf: aString [
	"Answer the resolved script set of section 5.1 of UTS #39: the scripts that all the characters have in common. It is empty when the string mixes scripts."

	| mask |
	mask := aString inject: -1 into: [ :sum :each | sum bitAnd: (self augmentedScriptsOf: each asInteger) mask ].
	^ SpoofScripts mask: mask
]

{ #category : 'initialization' }
SpoofCharacters >> scriptsAt: somePlaces [
	"No place at all stands for Common and Inherited."

	somePlaces ifEmpty: [ ^ SpoofScripts all ].
	^ SpoofScripts mask: (somePlaces inject: 0 into: [ :mask :place | mask bitOr: (1 bitShift: place - 1) ])
]

{ #category : 'accessing' }
SpoofCharacters >> scriptsOf: aCodePoint [
	"Answer the property Script_Extensions. A character that is in Common or Inherited, with no list of its own, has all scripts."

	^ scripts at: (self recordOf: aCodePoint)
]

{ #category : 'initialization' }
SpoofCharacters >> setBlocksOf: allIndices [
	"Keep equal blocks once. blockStarts holds the place before the block, so that the first code point of a block adds 1."

	| size places kept |
	size := self class blockSize.
	places := Dictionary new.
	kept := OrderedCollection new.
	blockStarts := DoubleByteArray withAll: ((1 to: allIndices size by: size) collect: [ :start |
				                | block |
				                block := allIndices copyFrom: start to: start + size - 1.
				                places at: block ifAbsentPut: [
						                kept add: block.
						                kept size - 1 * size ] ]).
	recordIndices := DoubleByteArray new: kept size * size.
	kept withIndexDo: [ :block :index |
			recordIndices
				replaceFrom: index - 1 * size + 1
				to: index * size
				with: block
				startingAt: 1 ]
]

{ #category : 'initialization' }
SpoofCharacters >> setFrom: aStream [
	"Read what the comment of SpoofData describes, in the same order."

	self
		readBlocksFrom: aStream;
		readRecordsFrom: aStream.
	prototypes := SpoofMappings readFrom: aStream.
	decompositions := SpoofMappings readFrom: aStream.
	intentionalPairs := (1 to: (BidiData readIntegerFrom: aStream)) collect: [ :each |
			                    {
				                    (BidiData readIntegerFrom: aStream).
				                    (BidiData readIntegerFrom: aStream) } ].
	self composeAll
]
