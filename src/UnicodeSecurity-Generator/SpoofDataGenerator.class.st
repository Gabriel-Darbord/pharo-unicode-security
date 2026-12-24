"
I read the files of Unicode and write the methods of `SpoofData` and the two lists of `SpoofScripts`.

`directory` holds the files of one Unicode version, at the paths they have on unicode.org. The directory `data` of the repository has one for the version in use. This writes the methods again:

```smalltalk
(SpoofDataGenerator on: 'data/18.0.0' asFileReference) generate
```

`scripts/fetch-unicode-data.sh` downloads the files of another version.

I keep one collection for each property, with one element for each code point, so I need some memory while I work.
"
Class {
	#name : 'SpoofDataGenerator',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'scriptCodes',
		'scriptSets',
		'typeMasks',
		'categories',
		'combiningClasses',
		'joiningTypes',
		'digits',
		'flags',
		'prototypes',
		'decompositions',
		'intentionalPairs'
	],
	#category : 'UnicodeSecurity-Generator',
	#package : 'UnicodeSecurity-Generator'
}

{ #category : 'instance creation' }
SpoofDataGenerator class >> on: aFileReference [

	^ self new setDirectory: aFileReference
]

{ #category : 'accessing' }
SpoofDataGenerator >> bytes [
	"Answer the data before it is compressed. It depends only on the files. The comment of SpoofData says what is in it."

	self
		readScripts;
		readIdentifierTypes;
		readUnicodeData;
		readJoiningTypes;
		readMappings;
		readFlags.
	^ ByteArray streamContents: [ :stream |
			  self
				  writeRecordsOn: stream;
				  writeMappings: prototypes on: stream;
				  writeMappings: decompositions on: stream;
				  writeInteger: intentionalPairs size on: stream.
			  intentionalPairs do: [ :pair | pair do: [ :each | self writeInteger: each on: stream ] ] ]
]

{ #category : 'generating' }
SpoofDataGenerator >> compile: selector value: anObject in: aClass [

	aClass class
		compile: (String streamContents: [ :stream |
					 stream
						 nextPutAll: selector;
						 cr;
						 tab;
						 nextPutAll: '"SpoofDataGenerator writes this method."';
						 cr;
						 cr;
						 tab;
						 nextPutAll: '^ ';
						 print: anObject ])
		classified: 'generated data'
]

{ #category : 'reading' }
SpoofDataGenerator >> file: path [

	^ SpoofDataFile on: directory / path
]

{ #category : 'reading' }
SpoofDataGenerator >> fill: aCollection at: codePoints with: aValue [

	aCollection from: codePoints first + 1 to: codePoints last + 1 put: aValue
]

{ #category : 'reading' }
SpoofDataGenerator >> flag: aCodePoint with: aFlag [

	flags at: aCodePoint + 1 put: ((flags at: aCodePoint + 1) bitOr: aFlag)
]

{ #category : 'reading' }
SpoofDataGenerator >> flagAll: aProperty in: path with: aFlag [

	(self file: path) rangesDo: [ :codePoints :fields |
		(fields size = 1 and: [ fields first = aProperty ]) ifTrue: [ codePoints do: [ :each | self flag: each with: aFlag ] ] ]
]

{ #category : 'reading' }
SpoofDataGenerator >> flagCompositionExclusions [
	"What UAX #15 calls Full_Composition_Exclusion: the characters of the file, those that decompose to one character, and those that begin with a mark."

	(self file: 'ucd/CompositionExclusions.txt') rangesDo: [ :codePoints :fields |
		codePoints do: [ :each | self flag: each with: SpoofCharacters compositionExclusionFlag ] ].
	decompositions do: [ :each |
			(each value size = 1 or: [ (combiningClasses at: each key + 1) ~= 0 or: [ (combiningClasses at: each value first + 1) ~= 0 ] ])
				ifTrue: [ self flag: each key with: SpoofCharacters compositionExclusionFlag ] ]
]

{ #category : 'generating' }
SpoofDataGenerator >> generate [
	"Write the data into the image, and have the next question read it. The scripts come first, because the data names them by their places."

	| names |
	names := self readScriptNames.
	self
		compile: #codes value: scriptCodes in: SpoofScripts;
		compile: #longNames value: (scriptCodes collect: [ :each | names keyAtValue: each ]) in: SpoofScripts;
		compile: #packed value: self packed in: SpoofData;
		compile: #unicodeVersion value: self unicodeVersion in: SpoofData.
	SpoofCharacters reset
]

{ #category : 'accessing' }
SpoofDataGenerator >> packed [
	"The gzip of another version of Pharo may write the same bytes in another way."

	^ (ByteArray streamContents: [ :stream |
			   (GZipWriteStream on: stream)
				   nextPutAll: self bytes;
				   close ]) base64Encoded
]

{ #category : 'reading' }
SpoofDataGenerator >> placesOf: someCodes [
	"The files give Common and Inherited alone, and never with other scripts."

	^ ((someCodes difference: #( Zyyy Zinh )) collect: [ :each | scriptCodes indexOf: each ] as: Array) sort
]

{ #category : 'reading' }
SpoofDataGenerator >> readDecomposition: aString of: aCodePoint [
	"A decomposition that begins with a tag such as <font> is not canonical."

	(aString isEmpty or: [ aString first = $< ]) ifTrue: [ ^ self ].
	decompositions add: aCodePoint -> (aString substrings collect: [ :each | Integer readFrom: each base: 16 ])
]

{ #category : 'reading' }
SpoofDataGenerator >> readFlags [

	flags := Array new: 16r110000 withAll: 0.
	self
		flagAll: 'Soft_Dotted' in: 'ucd/PropList.txt' with: SpoofCharacters softDottedFlag;
		flagAll: 'Default_Ignorable_Code_Point' in: 'ucd/DerivedCoreProperties.txt' with: SpoofCharacters ignorableFlag;
		flagAll: 'Vowel_Dependent' in: 'ucd/IndicSyllabicCategory.txt' with: SpoofCharacters dependentVowelFlag.
	prototypes do: [ :each | self flag: each key with: SpoofCharacters prototypeFlag ].
	decompositions do: [ :each | self flag: each key with: SpoofCharacters decompositionFlag ].
	self flagCompositionExclusions
]

{ #category : 'reading' }
SpoofDataGenerator >> readIdentifierTypes [

	typeMasks := Array new: 16r110000 withAll: (self typeMaskOf: 'Not_Character').
	(self file: 'security/IdentifierType.txt') rangesDo: [ :codePoints :fields |
		self fill: typeMasks at: codePoints with: (self typeMaskOf: fields first) ]
]

{ #category : 'reading' }
SpoofDataGenerator >> readJoiningTypes [

	joiningTypes := Array new: 16r110000 withAll: (SpoofCharacters joiningTypes indexOf: #U).
	(self file: 'ucd/extracted/DerivedJoiningType.txt') rangesDo: [ :codePoints :fields |
		self fill: joiningTypes at: codePoints with: (SpoofCharacters joiningTypes indexOf: fields first asSymbol) ]
]

{ #category : 'reading' }
SpoofDataGenerator >> readMappings [

	prototypes := OrderedCollection new.
	(self file: 'security/confusables.txt') mappingsDo: [ :source :target | prototypes add: source -> target ].
	prototypes sort: [ :a :b | a key <= b key ].
	intentionalPairs := OrderedCollection new.
	(self file: 'security/intentional.txt') mappingsDo: [ :source :target |
			intentionalPairs add: {
					source.
					target first } ]
]

{ #category : 'reading' }
SpoofDataGenerator >> readScriptNames [
	"Answer the code of each long name, and set the order of the codes. The scripts that most texts use come first, so that most sets are small integers."

	| names first |
	names := Dictionary new.
	(self file: 'ucd/PropertyValueAliases.txt') fieldsDo: [ :fields |
		fields first = 'sc' ifTrue: [ names at: fields third put: fields second asSymbol ] ].
	#( Hanb Hntl Jpan Kore ) do: [ :each | names at: each asString ifAbsentPut: [ each ] ].
	first := SpoofScripts recommendedCodes , SpoofScripts mixedCodes.
	scriptCodes := first , ((names values difference: first , #( Zyyy Zinh )) asArray sort: [ :a :b | a <= b ]).
	^ names
]

{ #category : 'reading' }
SpoofDataGenerator >> readScripts [
	"Script_Extensions says more than Script where it has a line."

	| names |
	names := self readScriptNames.
	scriptSets := Array new: 16r110000 withAll: (self placesOf: #( Zzzz )).
	(self file: 'ucd/Scripts.txt') rangesDo: [ :codePoints :fields |
		self fill: scriptSets at: codePoints with: (self placesOf: { (names at: fields first) }) ].
	(self file: 'ucd/ScriptExtensions.txt') rangesDo: [ :codePoints :fields |
		self fill: scriptSets at: codePoints with: (self placesOf: (fields first substrings collect: [ :each | each asSymbol ])) ]
]

{ #category : 'reading' }
SpoofDataGenerator >> readUnicodeData [
	"Two lines give the first and the last character of a large range, such as the ideographs of Chinese."

	| first |
	categories := Array new: 16r110000 withAll: (SpoofCharacters generalCategories indexOf: #Cn).
	combiningClasses := Array new: 16r110000 withAll: 0.
	digits := Array new: 16r110000 withAll: 0.
	decompositions := OrderedCollection new.
	(self file: 'ucd/UnicodeData.txt') fieldsDo: [ :fields |
			| codePoint range |
			codePoint := Integer readFrom: fields first base: 16.
			range := ((fields second endsWith: 'Last>')
				          ifTrue: [ first ]
				          ifFalse: [ first := codePoint ]) to: codePoint.
			self fill: categories at: range with: (SpoofCharacters generalCategories indexOf: fields third asSymbol).
			self fill: combiningClasses at: range with: fields fourth asInteger.
			(fields at: 7) ifNotEmpty: [ :digit | digits at: codePoint + 1 put: digit asInteger + 1 ].
			self readDecomposition: (fields at: 6) of: codePoint ]
]

{ #category : 'writing' }
SpoofDataGenerator >> recordAt: anIndex [
	"What the files say of one code point, in the order of the columns."

	^ {
		  (scriptSets at: anIndex).
		  (typeMasks at: anIndex).
		  (categories at: anIndex).
		  (combiningClasses at: anIndex).
		  (joiningTypes at: anIndex).
		  (digits at: anIndex).
		  (flags at: anIndex) }
]

{ #category : 'initialization' }
SpoofDataGenerator >> setDirectory: aFileReference [

	directory := aFileReference
]

{ #category : 'reading' }
SpoofDataGenerator >> typeMaskOf: aString [

	^ aString substrings
		  inject: 0
		  into: [ :mask :each | mask bitOr: (1 bitShift: (SpoofCharacters identifierTypes indexOf: each asSymbol) - 1) ]
]

{ #category : 'accessing' }
SpoofDataGenerator >> unicodeVersion [

	^ (self file: 'ucd/Scripts.txt') version
]

{ #category : 'writing' }
SpoofDataGenerator >> writeInteger: anInteger on: aStream [

	| rest |
	rest := anInteger.
	[ rest > 127 ] whileTrue: [
			aStream nextPut: (rest bitAnd: 127) + 128.
			rest := rest bitShift: -7 ].
	aStream nextPut: rest
]

{ #category : 'writing' }
SpoofDataGenerator >> writeList: someIntegers on: aStream [

	self writeInteger: someIntegers size on: aStream.
	someIntegers do: [ :each | self writeInteger: each on: aStream ]
]

{ #category : 'writing' }
SpoofDataGenerator >> writeMappings: someAssociations on: aStream [

	self writeInteger: someAssociations size on: aStream.
	someAssociations inject: 0 into: [ :previous :each |
			self
				writeInteger: each key - previous on: aStream;
				writeList: each value on: aStream.
			each key ]
]

{ #category : 'writing' }
SpoofDataGenerator >> writeRecordsOn: aStream [
	"All the lengths, then all the records, and one column after the other: this compresses better."

	| sets setPlaces records recordPlaces lengths runs previous start |
	sets := OrderedCollection new.
	setPlaces := Dictionary new.
	records := OrderedCollection new.
	recordPlaces := Dictionary new.
	lengths := OrderedCollection new.
	runs := OrderedCollection new.
	start := 1.
	1 to: 16r110000 do: [ :index |
			| record |
			record := self recordAt: index.
			record = previous ifFalse: [
					previous ifNotNil: [ lengths add: index - start ].
					start := index.
					previous := record.
					runs add: (recordPlaces at: record ifAbsentPut: [
								 records add: { (setPlaces at: record first ifAbsentPut: [
											  sets add: record first.
											  sets size ]) } , record allButFirst.
								 records size ]) ] ].
	lengths add: 16r110001 - start.
	self writeList: lengths on: aStream.
	runs do: [ :each | self writeInteger: each on: aStream ].
	self writeInteger: sets size on: aStream.
	sets do: [ :each | self writeList: each on: aStream ].
	self writeInteger: records size on: aStream.
	1 to: records first size do: [ :column | records do: [ :each | self writeInteger: (each at: column) on: aStream ] ]
]
