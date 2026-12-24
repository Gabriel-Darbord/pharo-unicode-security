"
I run the examples of the class comments, of the README and of the pages in `docs`. An example is a block of code marked `smalltalk`. A line that ends with a comment, after its full stop, says what the expression prints:

    3 + 4. ""7""

A block that has no such line is not run, but it must compile.

I also check the text of the pages and of the class comments: it must have no invisible character.
"
Class {
	#name : 'SpoofExamplesTest',
	#superclass : 'TestCase',
	#category : 'UnicodeSecurity-Tests-Tests',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tests'
}

{ #category : 'private' }
SpoofExamplesTest >> examplesIn: aString [
	"Answer the lines of each block marked as smalltalk."

	| blocks lines |
	blocks := OrderedCollection new.
	lines := nil.
	aString lines do: [ :line |
			line = '```smalltalk'
				ifTrue: [ lines := OrderedCollection new ]
				ifFalse: [
						lines ifNotNil: [
								line = '```'
									ifTrue: [
											blocks add: lines.
											lines := nil ]
									ifFalse: [ lines add: line ] ] ] ].
	^ blocks
]

{ #category : 'private' }
SpoofExamplesTest >> resultIn: aLine [
	"Answer what is between the quotes at the end of the line, or nil."

	| start |
	(aLine endsWith: '"') ifFalse: [ ^ nil ].
	start := aLine indexOfSubCollection: '. "'.
	^ start = 0 ifFalse: [ aLine copyFrom: start + 3 to: aLine size - 1 ]
]

{ #category : 'private' }
SpoofExamplesTest >> runExample: lines from: aSource [
	"Each result is that of all the lines before it, as a reader would run them."

	| count code |
	count := 0.
	code := ''.
	lines do: [ :line |
			code := code , line , String cr.
			(self resultIn: line) ifNotNil: [ :result |
					count := count + 1.
					self assert: aSource -> line -> (self class compiler evaluate: code) printString equals: aSource -> line -> result ] ].
	self class compiler compile: 'example' , String cr , code.
	^ count
]

{ #category : 'private' }
SpoofExamplesTest >> runExamplesIn: aString from: aSource [
	"Answer how many results were checked."

	self assertEmpty: (SpoofInvisibles on: aString) intervals.
	^ (self examplesIn: aString) inject: 0 into: [ :count :lines | count + (self runExample: lines from: aSource) ]
]

{ #category : 'tests' }
SpoofExamplesTest >> testClassComments [

	| classes count |
	classes := {
		           SpoofName.
		           SpoofCode.
		           SpoofRule.
		           SpoofCommand.
		           SpoofDataGenerator.
		           self class } flatCollect: [ :each | each package definedClasses asArray ].
	count := classes inject: 0 into: [ :sum :each | sum + (self runExamplesIn: each comment from: each name) ].
	self assert: count > 40
]

{ #category : 'tests' }
SpoofExamplesTest >> testReadmeAndPages [

	| directory files count |
	directory := SpoofDataFiles repositoryDirectory.
	files := { (directory / 'README.md') } , (directory / 'docs') files asArray.
	count := files inject: 0 into: [ :sum :each | sum + (self runExamplesIn: each contents from: each basename) ].
	self assert: count > 20
]
