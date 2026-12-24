"
I read a file of Unicode, whose lines have fields between semicolons and comments after a number sign.

```smalltalk
(SpoofDataFile on: 'data/18.0.0/security/IdentifierStatus.txt' asFileReference)
	rangesDo: [ :codePoints :fields | codePoints ]
```
"
Class {
	#name : 'SpoofDataFile',
	#superclass : 'Object',
	#instVars : [
		'file'
	],
	#category : 'UnicodeSecurity-Generator',
	#package : 'UnicodeSecurity-Generator'
}

{ #category : 'instance creation' }
SpoofDataFile class >> on: aFileReference [

	^ self new setFile: aFileReference
]

{ #category : 'reading' }
SpoofDataFile >> codePointsIn: aString [
	"Answer the code points of a field such as '0072 006E'."

	^ aString substrings collect: [ :each | Integer readFrom: each base: 16 ]
]

{ #category : 'enumerating' }
SpoofDataFile >> fieldsDo: aBlock [
	"Give the block the fields of each line of data."

	self lines do: [ :line |
		(line copyUpTo: $#) trimBoth ifNotEmpty: [ :data | aBlock value: ((data splitOn: $;) collect: [ :each | each trimBoth ]) ] ]
]

{ #category : 'accessing' }
SpoofDataFile >> lines [
	"Some of the files begin with a byte order mark, which the decoder may leave."

	| contents |
	contents := file readStreamDo: [ :stream | stream contents ].
	^ (contents copyWithout: (Character value: 16rFEFF)) lines
]

{ #category : 'enumerating' }
SpoofDataFile >> mappingsDo: aBlock [
	"Give the block the code point of the first field and the code points of the second."

	self fieldsDo: [ :fields | aBlock value: (self rangeIn: fields first) first value: (self codePointsIn: fields second) ]
]

{ #category : 'reading' }
SpoofDataFile >> rangeIn: aString [

	| ends |
	ends := (aString splitOn: '..') collect: [ :each | Integer readFrom: each trimBoth base: 16 ].
	^ ends first to: ends last
]

{ #category : 'enumerating' }
SpoofDataFile >> rangesDo: aBlock [
	"Give the block the code points of each line, which its first field names as in '0041..005A', and the other fields."

	self fieldsDo: [ :fields | aBlock value: (self rangeIn: fields first) value: fields allButFirst ]
]

{ #category : 'initialization' }
SpoofDataFile >> setFile: aFileReference [

	file := aFileReference
]

{ #category : 'accessing' }
SpoofDataFile >> version [
	"Answer the version in the first line of a file such as '# Scripts-18.0.0.txt', or in a line such as '# Version: 18.0.0'."

	| lines |
	lines := self lines.
	lines do: [ :line | (line beginsWith: '# Version: ') ifTrue: [ ^ (line allButFirst: 11) trimBoth ] ].
	^ (lines first copyAfter: $-) copyUpToLast: $.
]
