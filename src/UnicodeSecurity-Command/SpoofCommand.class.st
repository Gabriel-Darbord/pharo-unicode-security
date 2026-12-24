"
I check Tonel files from the command line, without loading them. I am made for the checks of a project before a merge:

```
pharo Pharo.image check-spoofing src
pharo Pharo.image check-spoofing src --exclude '*-Tests/*' --without SpoofTextCheck
```

I write one line for each problem, with the file and the line. I end with the status 0 when there is no problem, and with 1 when there is one, when a file is not in UTF-8, or when an argument is wrong. I change no file.
"
Class {
	#name : 'SpoofCommand',
	#superclass : 'ClapPharoApplication',
	#category : 'UnicodeSecurity-Command',
	#package : 'UnicodeSecurity-Command'
}

{ #category : 'command line' }
SpoofCommand class >> commandSpecification [

	<commandline>
	| spec |
	spec := (ClapCommandSpec id: #'check-spoofing')
		        description: 'Find look-alike names and hidden characters in Tonel files, without loading them';
		        commandClass: self;
		        yourself.
	spec
		addHelp;
		addFlagWithPositional: #exclude
		description: 'Leave out the files whose path matches a pattern, such as ''*-Tests/*''. Commas separate several patterns';
		addFlagWithPositional: #without
		description: 'Turn off a check, by the name of its class, such as SpoofTextCheck. Commas separate several checks';
		addPositional: #FOLDER spec: [ :positional |
				positional
					description: 'A folder with Tonel files, or one file';
					multiple: true ].
	^ spec
]

{ #category : 'private' }
SpoofCommand >> check: aPath on: aStream [
	"Answer whether the folder is there, has Tonel files and has no problem. A check of no file must not pass: the path or a pattern is then wrong."

	| report |
	aPath asFileReference exists ifFalse: [ ^ self refuse: aPath , ': no such file or folder' on: aStream ].
	report := self reportOn: aPath.
	report files ifEmpty: [ ^ self refuse: aPath , ': no Tonel file to check' on: aStream ].
	report writeOn: aStream.
	^ report isGood
]

{ #category : 'private' }
SpoofCommand >> checkNamed: aString [
	"Answer nil when there is none."

	^ SpoofCodeCheck subclasses detect: [ :each | each name = aString ] ifNone: [ nil ]
]

{ #category : 'private' }
SpoofCommand >> checkOn: aStream [
	"Answer whether the arguments are right and no folder has a problem."

	| isGood |
	self folders ifEmpty: [ ^ self refuse: 'Name a folder with Tonel files.' on: aStream ].
	self unknownChecks ifNotEmpty: [ :names | ^ self refuse: names first , ': no such check' on: aStream ].
	isGood := true.
	self folders do: [ :each | isGood := (self check: each on: aStream) and: [ isGood ] ].
	^ isGood
]

{ #category : 'execution' }
SpoofCommand >> execute [

	| isGood |
	self outputStreamDo: [ :stream |
			isGood := self checkOn: stream.
			stream flush ].
	isGood
		ifTrue: [ self context exitSuccess ]
		ifFalse: [ self context exitFailure ]
]

{ #category : 'accessing' }
SpoofCommand >> folders [

	self positional: #FOLDER ifPresent: [ :found | ^ found ].
	^ #(  )
]

{ #category : 'private' }
SpoofCommand >> refuse: aString on: aStream [

	aStream
		nextPutAll: aString;
		lf.
	^ false
]

{ #category : 'private' }
SpoofCommand >> reportOn: aPath [

	| report |
	report := SpoofReport onDirectory: aPath asFileReference.
	report
		folderPath: (aPath withoutSuffix: '/');
		exclude: (self wordsOf: #exclude).
	(self wordsOf: #without) do: [ :each | report without: (self checkNamed: each) ].
	^ report
]

{ #category : 'accessing' }
SpoofCommand >> unknownChecks [

	^ (self wordsOf: #without) select: [ :each | (self checkNamed: each) isNil ]
]

{ #category : 'private' }
SpoofCommand >> wordsOf: aFlag [

	^ (self hasFlag: aFlag)
		  ifTrue: [ $, split: (self positional: aFlag) ]
		  ifFalse: [ #(  ) ]
]
