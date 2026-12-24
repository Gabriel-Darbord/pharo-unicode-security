"
I check many sources: the packages of the image, or the Tonel files in a folder. I check the definitions and the comments of the classes, and all methods. I only read, and I change no code.

A name is compared with the names in the image, and with the classes, variables and messages of all my sources.

```smalltalk
(SpoofReport onPackage: 'Collections-Sequenceable') problems. ""#()""
(SpoofReport onImage) asText.
(SpoofReport onDirectory: 'src' asFileReference) asText.
```

A check can be turned off:

```smalltalk
(SpoofReport onPackage: 'Collections-Sequenceable')
	without: SpoofTextCheck;
	problems. ""#()""
```
"
Class {
	#name : 'SpoofReport',
	#superclass : 'Object',
	#instVars : [
		'checks',
		'scope',
		'problems',
		'numberOfSources'
	],
	#category : 'UnicodeSecurity-Code-Reports',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Reports'
}

{ #category : 'instance creation' }
SpoofReport class >> onDirectory: aFileReference [
	"Take a folder with Tonel files, or one file."

	^ SpoofFilesReport new setFolder: aFileReference
]

{ #category : 'instance creation' }
SpoofReport class >> onImage [
	"This takes some time: an image has many methods."

	^ SpoofImageReport new setPackages: PackageOrganizer default packages
]

{ #category : 'instance creation' }
SpoofReport class >> onPackage: aString [

	^ self onPackages: { aString }
]

{ #category : 'instance creation' }
SpoofReport class >> onPackages: someStrings [
	"Take the names of packages. The extensions that a package has for classes of other packages are in it."

	^ SpoofImageReport new setPackages: (someStrings collect: [ :each | PackageOrganizer default packageNamed: each ])
]

{ #category : 'private' }
SpoofReport >> addNamesTo: aScope [

	self sourcesDo: [ :source | source declaredNames do: [ :each | aScope addName: each ] ]
]

{ #category : 'printing' }
SpoofReport >> asText [
	"Answer one line for each problem, and one with the numbers."

	^ String streamContents: [ :stream | self writeOn: stream ]
]

{ #category : 'private' }
SpoofReport >> check [

	| found |
	found := OrderedCollection new.
	numberOfSources := 0.
	self sourcesDo: [ :each |
			numberOfSources := numberOfSources + 1.
			found addAll: (each
					 checks: checks;
					 scope: self scope;
					 problems) ].
	problems := found asArray
]

{ #category : 'private' }
SpoofReport >> hasUnusualNames [

	self sourcesDo: [ :each | each unusualNames ifNotEmpty: [ ^ true ] ].
	^ false
]

{ #category : 'initialization' }
SpoofReport >> initialize [

	super initialize.
	checks := SpoofCodeCheck default
]

{ #category : 'testing' }
SpoofReport >> isGood [
	"Answer whether everything is checked, and has no problem."

	^ self problems isEmpty
]

{ #category : 'printing' }
SpoofReport >> lineEnding [

	^ OSPlatform current lineEnding
]

{ #category : 'accessing' }
SpoofReport >> numberOfSources [

	problems ifNil: [ self check ].
	^ numberOfSources
]

{ #category : 'printing' }
SpoofReport >> placeOf: aProblem [
	"Answer a string that says where the problem is."

	self subclassResponsibility
]

{ #category : 'accessing' }
SpoofReport >> problems [

	problems ifNil: [ self check ].
	^ problems
]

{ #category : 'accessing' }
SpoofReport >> scope [
	"Answer the names of the image and those that my sources declare. The names in my sources are needed only when one of them is not ASCII."

	^ scope ifNil: [
			  scope := SpoofScope image.
			  self hasUnusualNames ifTrue: [ self addNamesTo: scope ].
			  scope ]
]

{ #category : 'enumerating' }
SpoofReport >> sourcesDo: aBlock [

	self subclassResponsibility
]

{ #category : 'accessing' }
SpoofReport >> with: aCheckClass [

	self without: aCheckClass.
	checks := checks copyWith: aCheckClass new
]

{ #category : 'accessing' }
SpoofReport >> without: aCheckClass [

	problems := nil.
	checks := checks reject: [ :each | each class == aCheckClass ]
]

{ #category : 'printing' }
SpoofReport >> writeNumbersOn: aStream [

	aStream
		print: self problems size;
		space;
		nextPutAll: ('problem' asPluralBasedOn: self problems size);
		nextPutAll: ' in ';
		print: self numberOfSources;
		space;
		nextPutAll: ('source' asPluralBasedOn: self numberOfSources);
		nextPut: $.;
		nextPutAll: self lineEnding
]

{ #category : 'printing' }
SpoofReport >> writeOn: aStream [

	self problems do: [ :each |
			aStream
				nextPutAll: (self placeOf: each);
				nextPutAll: ': ';
				nextPutAll: each visibleSuspect;
				nextPutAll: ': ';
				nextPutAll: each reason;
				nextPutAll: ' (';
				nextPutAll: each kind;
				nextPut: $);
				nextPutAll: self lineEnding ].
	self writeNumbersOn: aStream
]
