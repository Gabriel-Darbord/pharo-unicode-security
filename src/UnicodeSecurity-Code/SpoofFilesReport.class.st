"
I check Tonel files, without loading them. `SpoofReport class>>onDirectory:` makes me. I read the files whose name ends with `.st`, in the folder and in the folders inside it.

A file that is not in UTF-8 cannot be checked, and is in `unreadFiles`.
"
Class {
	#name : 'SpoofFilesReport',
	#superclass : 'SpoofReport',
	#instVars : [
		'folder',
		'unreadFiles',
		'sources',
		'patterns',
		'folderPath'
	],
	#category : 'UnicodeSecurity-Code-Reports',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Reports'
}

{ #category : 'accessing' }
SpoofFilesReport >> exclude: somePatterns [
	"Leave out the files whose path inside the folder matches one of the patterns, such as '*-Tests/*'. Small and capital letters are the same."

	patterns := somePatterns.
	sources := problems := scope := nil
]

{ #category : 'accessing' }
SpoofFilesReport >> files [

	| all |
	all := folder isFile
		       ifTrue: [ { folder } ]
		       ifFalse: [ folder allFiles select: [ :each | each basename endsWith: '.st' ] ].
	^ (all reject: [ :each | self isExcluded: each ]) asArray sort: [ :a :b | a fullName <= b fullName ]
]

{ #category : 'accessing' }
SpoofFilesReport >> folderPath: aString [
	"Take the path to write for the folder, such as a relative one."

	folderPath := aString.
	sources := problems := nil
]

{ #category : 'private' }
SpoofFilesReport >> giveVariables [
	"The variables of a class can be in another file than its methods."

	| variables |
	variables := SpoofVariables new.
	sources do: [ :each | each isDefinition ifTrue: [ variables addDefinition: each ] ].
	sources do: [ :each | each isComment ifFalse: [ each variables: [ variables ofCode: each ] ] ]
]

{ #category : 'testing' }
SpoofFilesReport >> isExcluded: aFileReference [

	| path |
	path := (aFileReference fullName allButFirst: folder fullName size) withoutPrefix: '/'.
	^ patterns anySatisfy: [ :each | each match: path ]
]

{ #category : 'testing' }
SpoofFilesReport >> isGood [

	^ super isGood and: [ self unreadFiles isEmpty ]
]

{ #category : 'private' }
SpoofFilesReport >> pathOf: aFileReference [

	^ folderPath , (aFileReference fullName allButFirst: folder fullName size)
]

{ #category : 'printing' }
SpoofFilesReport >> placeOf: aProblem [
	"Answer the path and the line, as compilers write them."

	| origin |
	origin := aProblem origin.
	^ (SpoofFilePlace path: origin path line: origin line + aProblem line - 1) printString
]

{ #category : 'initialization' }
SpoofFilesReport >> setFolder: aFileReference [

	folder := aFileReference.
	folderPath := aFileReference pathString.
	patterns := #(  )
]

{ #category : 'private' }
SpoofFilesReport >> sources [

	^ sources ifNil: [
			  unreadFiles := OrderedCollection new.
			  sources := self files flatCollect: [ :each | self sourcesOf: each ].
			  self giveVariables.
			  sources ]
]

{ #category : 'enumerating' }
SpoofFilesReport >> sourcesDo: aBlock [

	self sources do: aBlock
]

{ #category : 'private' }
SpoofFilesReport >> sourcesOf: aFileReference [

	| path contents |
	path := self pathOf: aFileReference.
	contents := [ ZnUTF8Encoder new decodeBytes: (aFileReference binaryReadStreamDo: [ :stream | stream upToEnd ]) ]
		            on: ZnCharacterEncodingError
		            do: [
				            unreadFiles add: path.
				            ^ #(  ) ].
	^ (SpoofTonelFile path: path contents: contents) sources
]

{ #category : 'accessing' }
SpoofFilesReport >> unreadFiles [
	"Answer the paths of the files that are not in UTF-8."

	self sources.
	^ unreadFiles
]

{ #category : 'printing' }
SpoofFilesReport >> writeOn: aStream [

	self unreadFiles do: [ :each |
			aStream
				nextPutAll: each;
				nextPutAll: ': not in UTF-8, so it is not checked';
				nextPutAll: self lineEnding ].
	super writeOn: aStream
]
