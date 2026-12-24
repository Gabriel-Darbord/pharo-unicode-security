"
I run the command with arguments, as the command line does, on files in a temporary folder. I check what it writes and the status that it ends with.
"
Class {
	#name : 'SpoofCommandTest',
	#superclass : 'SpoofSourceTest',
	#instVars : [
		'folder'
	],
	#category : 'UnicodeSecurity-Tests-Tools',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tools'
}

{ #category : 'asserting' }
SpoofCommandTest >> assert: someArguments status: aNumber lines: someLines [
	"The path of the folder is left out of the lines. A context does not quit the image unless it is told to."

	| context text |
	context := ClapContext withAll: { SpoofCommand commandSpecification }.
	context
		arguments: #( 'check-spoofing' ) , someArguments;
		execute.
	text := context stdio stdout contents asByteArray utf8Decoded.
	self assert: (text copyReplaceAll: folder pathString with: 'src') lines equals: someLines.
	self assert: context exitStatus equals: aNumber
]

{ #category : 'private' }
SpoofCommandTest >> file: aPath contents: aString [

	| file |
	file := folder / aPath.
	file parent ensureCreateDirectory.
	file binaryWriteStreamDo: [ :stream | stream nextPutAll: (self source: aString) utf8Encoded ]
]

{ #category : 'running' }
SpoofCommandTest >> setUp [

	super setUp.
	folder := FileReference newTempFilePrefix: 'spoof' suffix: ''.
	folder ensureCreateDirectory
]

{ #category : 'running' }
SpoofCommandTest >> tearDown [

	folder ensureDeleteAll.
	super tearDown
]

{ #category : 'tests' }
SpoofCommandTest >> testBadFile [

	self writeBadFile.
	self
		assert: { folder pathString }
		status: 1
		lines: #( 'src/Foo-Tests/Foo.class.st:2: s{U+0435}lf: looks like the name self (lookAlikeName)'
			   '1 problem in 1 source.' )
]

{ #category : 'tests' }
SpoofCommandTest >> testExclude [

	self writeBadFile.
	self file: 'Foo/Foo.class.st' contents: 'Foo >> bar [
	^ self
]'.
	self
		assert: {
				folder pathString.
				'--exclude'.
				'*-Tests/*' }
		status: 0
		lines: #( '0 problems in 1 source.' )
]

{ #category : 'tests' }
SpoofCommandTest >> testFolderWithoutFiles [
	"A wrong path or pattern must not look like a good result."

	self assert: { folder pathString } status: 1 lines: #( 'src: no Tonel file to check' )
]

{ #category : 'tests' }
SpoofCommandTest >> testGoodFile [

	self file: 'Foo/Foo.class.st' contents: 'Foo >> bar [
	^ self
]'.
	self assert: { folder pathString } status: 0 lines: #( '0 problems in 1 source.' )
]

{ #category : 'tests' }
SpoofCommandTest >> testNoFolder [

	self assert: #(  ) status: 1 lines: #( 'Name a folder with Tonel files.' )
]

{ #category : 'tests' }
SpoofCommandTest >> testUnknownCheck [

	self
		assert: {
				folder pathString.
				'--without'.
				'SpoofTextCheck,Foo' }
		status: 1
		lines: #( 'Foo: no such check' )
]

{ #category : 'tests' }
SpoofCommandTest >> testUnknownFolder [

	self assert: { (folder / 'nowhere') pathString } status: 1 lines: #( 'src/nowhere: no such file or folder' )
]

{ #category : 'tests' }
SpoofCommandTest >> testWithout [

	self writeBadFile.
	self
		assert: {
				folder pathString.
				'--without'.
				'SpoofNameCheck,SpoofChunkCheck' }
		status: 0
		lines: #( '0 problems in 1 source.' )
]

{ #category : 'private' }
SpoofCommandTest >> writeBadFile [

	self file: 'Foo-Tests/Foo.class.st' contents: 'Foo >> bar [
	^ s{0435}lf
]'
]
