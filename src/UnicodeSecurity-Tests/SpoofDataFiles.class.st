"
I find the files that the repository keeps in its `data` directory, for the tests.

```smalltalk
SpoofDataFiles directory / 'security' / 'confusables.txt'
```

I look in the repositories this package was loaded from, on disk or by Iceberg. When the files are elsewhere, say where the directory of the version is:

```smalltalk
SpoofDataFiles directory: 'some/path/data/18.0.0' asFileReference
```

I signal an error when I find nothing: a test without its files must not pass.
"
Class {
	#name : 'SpoofDataFiles',
	#superclass : 'Object',
	#classInstVars : [
		'directory'
	],
	#category : 'UnicodeSecurity-Tests-Support',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Support'
}

{ #category : 'accessing' }
SpoofDataFiles class >> codePointsOf: aField [
	"Answer the interval of a field such as '0041..005A'."

	| ends |
	ends := aField splitOn: '..'.
	^ (Integer readFrom: ends first base: 16) to: (Integer readFrom: ends last base: 16)
]

{ #category : 'accessing' }
SpoofDataFiles class >> directory [
	"Answer the directory of the files for the version of `SpoofData`."

	^ directory ifNil: [ directory := self findDirectory ]
]

{ #category : 'accessing' }
SpoofDataFiles class >> directory: aFileReference [

	directory := aFileReference
]

{ #category : 'private' }
SpoofDataFiles class >> findDirectory [

	| path |
	path := 'data/' , SpoofData unicodeVersion.
	self sourceDirectories do: [ :each |
			{
				each.
				each parent } do: [ :root | (root / path / 'security' / 'confusables.txt') exists ifTrue: [ ^ root / path ] ] ].
	^ self error:
		  ('No repository of this package has the directory {1}. Give it to SpoofDataFiles class>>directory:.' format: { path })
]

{ #category : 'accessing' }
SpoofDataFiles class >> linesOf: path [
	"Answer the fields of each line of data, read here in another way than the generator does."

	^ (self directory / path) contents lines
		  reject: [ :line | line isEmpty or: [ '#@' includes: (line copyWithout: 16rFEFF asCharacter) first ] ]
		  thenCollect: [ :line | ((line copyUpTo: $#) splitOn: $;) collect: [ :field | field trimBoth ] ]
]

{ #category : 'accessing' }
SpoofDataFiles class >> repositoryDirectory [
	"The directory of the version is in `data`, at the root of the repository."

	^ self directory parent parent
]

{ #category : 'private' }
SpoofDataFiles class >> sourceDirectories [
	"Answer the directories this package may have been loaded from: those of its Monticello repositories, then those of Iceberg."

	| repositories |
	repositories := self package mcWorkingCopy repositoryGroup repositories select: [ :each | each isKindOf: MCDirectoryRepository ].
	^ (repositories collect: [ :each | each directory asFileReference ]) , (IceRepository registry
		   select: [ :each | each location isNotNil and: [ each includesPackageNamed: self package name ] ]
		   thenCollect: [ :each | each location asFileReference ])
]

{ #category : 'accessing' }
SpoofDataFiles class >> stringOf: aField [
	"Answer the string of a field such as '0072 006E'."

	^ aField substrings collect: [ :each | (Integer readFrom: each base: 16) asCharacter ] as: String
]

{ #category : 'accessing' }
SpoofDataFiles class >> valuesOf: path default: aValue collect: aBlock [
	"Answer an array with a value for each code point: what the block answers for the other fields of the line that names it, or the default. The block may answer nil, for a line that says nothing."

	| values |
	values := Array new: 16r110000 withAll: aValue.
	(self linesOf: path) do: [ :fields |
			(aBlock value: fields allButFirst) ifNotNil: [ :value |
				(self codePointsOf: fields first) do: [ :each | values at: each + 1 put: value ] ] ].
	^ values
]
