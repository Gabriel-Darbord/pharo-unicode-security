"
I run the critique rules on the methods, the definition and the comment of a class that I make for each test.
"
Class {
	#name : 'SpoofRuleTest',
	#superclass : 'SpoofSourceTest',
	#instVars : [
		'factory'
	],
	#category : 'UnicodeSecurity-Tests-Tools',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tools'
}

{ #category : 'asserting' }
SpoofRuleTest >> assert: aString critiques: someAssociations [
	"Compile the source, and compare the rules that find something with the suspicious parts."

	self assert: (self critiquesOf: aString) equals: someAssociations
]

{ #category : 'private' }
SpoofRuleTest >> critiquesOf: aString [

	| method |
	method := self methodOf: aString.
	^ Array streamContents: [ :stream |
			  {
				  SpoofNameRule.
				  SpoofLiteralRule.
				  SpoofLineRule } do: [ :rule |
					  rule new check: method forCritiquesDo: [ :critique |
							  | interval |
							  interval := critique sourceAnchor interval.
							  stream nextPut: rule name -> (SpoofCodeProblem visible: (method sourceCode copyFrom: interval first to: interval last)) ] ] ]
]

{ #category : 'private' }
SpoofRuleTest >> methodOf: aString [

	| class |
	class := factory silentlyNewClass.
	factory silentlyCompile: (self source: aString) in: class.
	^ class methods first
]

{ #category : 'running' }
SpoofRuleTest >> setUp [

	super setUp.
	factory := ClassFactoryForTestCase environment: self class environment
]

{ #category : 'running' }
SpoofRuleTest >> tearDown [

	factory cleanUp.
	super tearDown
]

{ #category : 'tests' }
SpoofRuleTest >> testClassComment [

	| class hints |
	class := factory silentlyNewClass.
	class comment: (self source: 'I pay with p{0430}ypal.{202E}').
	hints := OrderedCollection new.
	SpoofClassRule new check: class forCritiquesDo: [ :critique | hints add: critique tinyHint asString ].
	self denyEmpty: hints.
	hints do: [ :each | self assert: (each beginsWith: 'comment, line 1: ') ]
]

{ #category : 'tests' }
SpoofRuleTest >> testEachCheckHasARule [
	"The rule of pharo-bidi looks for characters that reorder a line."

	| used |
	used := (SpoofRule subclasses copyWithout: SpoofClassRule) flatCollect: [ :each | each checkClasses ].
	self assertCollection: used , { SpoofReorderingCheck } hasSameElements: (SpoofCodeCheck default collect: [ :each | each class ])
]

{ #category : 'tests' }
SpoofRuleTest >> testGoodMethod [

	self
		assert: 'bar
	"{05E9}{05DC}{05D5}{05DD}"
	^ ''hello'''
		critiques: #(  )
]

{ #category : 'tests' }
SpoofRuleTest >> testLineRule [

	self
		assert: 'bar
	"a line{2028}^ 1"
	^ 2'
		critiques: { ('SpoofLineRule' -> 'U+2028') }
]

{ #category : 'tests' }
SpoofRuleTest >> testLiteralRule [

	self
		assert: 'bar
	^ ''ad{200B}min'''
		critiques: { ('SpoofLiteralRule' -> 'U+200B') }
]

{ #category : 'tests' }
SpoofRuleTest >> testNameRule [
	"A name is told once in a method."

	self assert: 'bar
	| s{0435}lf |
	s{0435}lf := 1' critiques: { ('SpoofNameRule' -> 's{U+0435}lf') }
]

{ #category : 'tests' }
SpoofRuleTest >> testRulesAreOnForMethodsOrClasses [

	self assert: SpoofRule isAbstract.
	self deny: SpoofRule checksMethod.
	SpoofRule subclasses do: [ :each |
			self deny: each isAbstract.
			self assert: each checksMethod equals: each checksClass not.
			self denyEmpty: each new ruleName.
			self denyEmpty: each new rationale ]
]
