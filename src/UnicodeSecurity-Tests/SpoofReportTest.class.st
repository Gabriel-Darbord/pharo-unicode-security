"
I check the reports on Tonel files and on packages. The files are in memory.
"
Class {
	#name : 'SpoofReportTest',
	#superclass : 'SpoofSourceTest',
	#instVars : [
		'folder'
	],
	#category : 'UnicodeSecurity-Tests-Tools',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tools'
}

{ #category : 'private' }
SpoofReportTest >> file: aPath contents: aString [

	| file |
	file := folder / aPath.
	file parent ensureCreateDirectory.
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: (self source: aString) utf8Encoded ]
]

{ #category : 'private' }
SpoofReportTest >> linesOf: aReport [

	^ aReport asText lines
]

{ #category : 'private' }
SpoofReportTest >> report [

	^ (SpoofReport onDirectory: folder)
		  folderPath: 'src';
		  yourself
]

{ #category : 'running' }
SpoofReportTest >> setUp [

	super setUp.
	folder := (FileSystem memory root / 'src') ensureCreateDirectory
]

{ #category : 'tests' }
SpoofReportTest >> testChecksCanBeTurnedOff [

	| report |
	self file: 'Foo/Foo.class.st' contents: 'Foo >> bar [
	^ ''p{0430}ypal''
]'.
	report := self report.
	self deny: report isGood.
	report without: SpoofTextCheck.
	self assert: report isGood.
	report with: SpoofTextCheck.
	self deny: report isGood
]

{ #category : 'tests' }
SpoofReportTest >> testExcludedFiles [

	| report |
	self
		file: 'Foo/Foo.class.st' contents: 'Foo >> bar [
	^ 1
]';
		file: 'Foo-Tests/FooTest.class.st' contents: 'FooTest >> testBar [
	^ ''p{0430}ypal''
]'.
	report := self report.
	self deny: report isGood.
	report exclude: #( '*-Tests/*' ).
	self assert: report isGood.
	self assert: report numberOfSources equals: 1
]

{ #category : 'tests' }
SpoofReportTest >> testFileNotInUTF8 [

	| report |
	folder / 'Bad.class.st' binaryWriteStreamDo: [ :stream | stream nextPutAll: #[ 70 111 111 233 32 ] ].
	report := self report.
	self assert: report unreadFiles asArray equals: #( 'src/Bad.class.st' ).
	self deny: report isGood.
	self
		assert: (self linesOf: report)
		equals: #( 'src/Bad.class.st: not in UTF-8, so it is not checked' '0 problems in 0 sources.' )
]

{ #category : 'tests' }
SpoofReportTest >> testGoodFiles [

	| report |
	self file: 'Foo/Foo.class.st' contents: 'Foo >> bar [
	^ 1
]'.
	report := self report.
	self assert: report isGood.
	self assert: (self linesOf: report) equals: #( '0 problems in 1 source.' )
]

{ #category : 'tests' }
SpoofReportTest >> testNamesOfTwoFilesThatLookAlike [
	"No name of the image looks like them, so only the other file tells."

	| report |
	self
		file: 'Foo/Foo.class.st' contents: 'Foo >> zqxscope [
	^ 1
]';
		file: 'Foo/Bar.class.st' contents: 'Bar >> zqx{0455}{0441}{043E}{0440}{0435} [
	^ 2
]'.
	report := self report.
	self assert: (report problems collect: [ :each | each kind ]) equals: #( lookAlikeName ).
	self
		assert: (self linesOf: report) first
		equals: 'src/Foo/Bar.class.st:1: zqx{U+0455}{U+0441}{U+043E}{U+0440}{U+0435}: looks like the name zqxscope (lookAlikeName)'
]

{ #category : 'tests' }
SpoofReportTest >> testNumberWithALetterOfAnotherAlphabet [

	self
		file: 'Foo/Integer.extension.st' contents: 'Extension { #name : ''Integer'' }

{ #category : ''*Foo'' }
Integer >> {0435}5 [
	^ self * 7
]';
		file: 'Foo/Foo.class.st' contents: 'Foo >> bar [
	^ 1{0435}5
]'.
	self
		assert: (self linesOf: self report)
		equals: #( 'src/Foo/Foo.class.st:2: {U+0435}5: looks like a part of the number 1, and is a name after it (lookAlikeNumber)'
			   '1 problem in 4 sources.' )
]

{ #category : 'tests' }
SpoofReportTest >> testOneFile [

	self
		file: 'Foo.class.st' contents: 'Foo >> bar [
	^ ''p{0430}ypal''
]';
		file: 'Bar.class.st' contents: 'Bar >> bar [
	^ ''p{0430}ypal''
]'.
	self assert: (SpoofReport onDirectory: folder / 'Foo.class.st') problems size equals: 1
]

{ #category : 'tests' }
SpoofReportTest >> testPackage [

	| report |
	report := SpoofReport onPackage: 'UnicodeSecurity'.
	self assertEmpty: report problems.
	self assert: report numberOfSources > report class package methods size
]

{ #category : 'tests' }
SpoofReportTest >> testPlaceInAFile [

	self file: 'Foo/Foo.class.st' contents: '"
I am good.
"
Class {
	#name : ''Foo'',
	#superclass : ''Object'',
	#package : ''Foo''
}

{ #category : ''accessing'' }
Foo >> bar [

	^ ''p{0430}ypal''
]'.
	self assert: ((self linesOf: self report) first beginsWith: 'src/Foo/Foo.class.st:13: p{U+0430}ypal: ')
]

{ #category : 'tests' }
SpoofReportTest >> testPlaceInTheImage [

	| factory class report |
	factory := ClassFactoryForTestCase environment: self class environment.
	[
		class := factory silentlyNewClass.
		factory
			silentlyCompile: (self source: 'bar
	^ ''p{0430}ypal''')
			in: class.
		report := SpoofReport onPackage: class package name.
		self assert: ((self linesOf: report) first beginsWith: class name , '>>#bar line 2: p{U+0430}ypal: ') ] ensure: [
		factory cleanUp ]
]

{ #category : 'tests' }
SpoofReportTest >> testVariableOfASuperclassInTheImage [
	"The variable of Point is not in the files."

	self file: 'Foo/Foo.class.st' contents: 'Class {
	#name : ''Foo'',
	#superclass : ''SpoofScope'',
	#package : ''Foo''
}

{ #category : ''accessing'' }
Foo >> bar [
	| {0430}sciiPrototypes |
	^ {0430}sciiPrototypes
]'.
	self
		assert: (self linesOf: self report) first
		equals: 'src/Foo/Foo.class.st:9: {U+0430}sciiPrototypes: looks like the name asciiPrototypes (lookAlikeName)'
]

{ #category : 'tests' }
SpoofReportTest >> testVariableOfAnotherAlphabetInAnotherFile [
	"The method is in ASCII, and the variable of the superclass is not."

	self
		file: 'Foo/Foo.class.st' contents: ('Class {
	#name : ''Foo'',
	#superclass : ''Object'',
	#instVars : [
		''@''
	],
	#package : ''Foo''
}' copyReplaceAll: '@' with: (self source: '{0441}{043E}{0440}{0435}'));
		file: 'Foo/Bar.class.st' contents: 'Class {
	#name : ''Bar'',
	#superclass : ''Foo'',
	#package : ''Foo''
}

{ #category : ''accessing'' }
Bar >> bar [
	| cope |
	^ cope
]';
		file: 'Foo/Baz.class.st' contents: 'Class {
	#name : ''Baz'',
	#superclass : ''Object'',
	#package : ''Foo''
}

{ #category : ''accessing'' }
Baz >> bar [
	| cope |
	^ cope
]'.
	self
		assert: ((self linesOf: self report) select: [ :each | each beginsWith: 'src/Foo/Ba' ])
		equals: #( 'src/Foo/Bar.class.st:9: cope: looks like the name {U+0441}{U+043E}{U+0440}{U+0435} (lookAlikeName)' )
]

{ #category : 'tests' }
SpoofReportTest >> testWrongFilesDoNotHideTheOthers [
	"The first file has a number that is wrong, and the second a value that is no list."

	self
		file: 'Foo/A.class.st' contents: 'A >> bar [
	"caf{00E9}"
	^ 2re3
]';
		file: 'Foo/B.class.st' contents: 'Class {
	#name : ''B'',
	#superclass : ''Object'',
	#instVars : 5,
	#pools : nil
}';
		file: 'Foo/Foo.class.st' contents: 'Foo >> bar [
	^ s{0435}lf
]'.
	self
		assert: ((self linesOf: self report) select: [ :each | each beginsWith: 'src/Foo' ])
		equals: #( 'src/Foo/Foo.class.st:2: s{U+0435}lf: looks like the name self (lookAlikeName)' )
]
