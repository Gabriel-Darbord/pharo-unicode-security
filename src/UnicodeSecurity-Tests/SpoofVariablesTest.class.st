"
I check which variables the code of a class can use, for the classes of the image and for the definitions in Tonel files.
"
Class {
	#name : 'SpoofVariablesTest',
	#superclass : 'SpoofSourceTest',
	#category : 'UnicodeSecurity-Tests-Code',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Code'
}

{ #category : 'asserting' }
SpoofVariablesTest >> assert: someNames include: otherNames butNot: aName [

	self assertCollection: someNames includesAll: otherNames.
	self deny: (someNames includes: aName)
]

{ #category : 'tests' }
SpoofVariablesTest >> testClassOfTheImage [

	self assert: (SpoofVariables ofBehavior: SpoofFilesReport) include: #( 'folder' 'scope' ) butNot: 'superclass'.
	self assert: (SpoofVariables ofBehavior: SpoofFilesReport class) include: #( 'superclass' ) butNot: 'folder'.
	self assert: (SpoofVariables ofBehavior: DateAndTime) include: #( 'DayNames' ) butNot: 'folder'
]

{ #category : 'tests' }
SpoofVariablesTest >> testDefinitions [
	"The instance variables, the slots, the class variables, and those of the superclass, the traits and the pools."

	| variables |
	variables := self variablesFrom: #( 'Class {
	#name : ''Foo'',
	#superclass : ''Bar'',
	#traits : ''TFoo + (TBar - {#x})'',
	#instVars : [ ''first'', ''#second => ObservableSlot'' ],
	#classVars : [ ''Third'' ],
	#pools : [ ''FooPool'' ],
	#classInstVars : [ ''fourth'' ]
}' 'Class { #name : #Bar, #superclass : #SpoofScope, #instVars : [ ''fifth'' ] }'
		                'Trait { #name : ''TBar'', #instVars : [ ''sixth'' ] }' 'Class { #name : ''FooPool'', #superclass : ''SharedPool'', #classVars : [ ''Seventh'' ] }'
		                'Class { #name : ''Other'', #superclass : ''Object'', #instVars : [ ''eighth'' ] }' ).
	self
		assert: (variables ofClassNamed: 'Foo')
		include: #( 'first' 'second' 'Third' 'fourth' 'fifth' 'sixth' 'Seventh' 'asciiPrototypes' )
		butNot: 'eighth'
]

{ #category : 'tests' }
SpoofVariablesTest >> testDefinitionsThatAreNoClass [
	"An extension must not hide the class of the image. A file can be wrong."

	| variables |
	variables := self variablesFrom:
		             #( 'Extension { #name : ''SpoofScope'' }' 'Class { #name : ' 'Class' '{ #category : ''accessing'' }' ).
	self assertCollection: (variables ofClassNamed: 'SpoofScope') includesAll: #( 'asciiPrototypes' ).
	self assertEmpty: (variables ofClassNamed: 'ZqxNowhere').
	self assertEmpty: (variables ofCode: (SpoofCode on: '{ #category : ''accessing'' }' origin: nil type: #definition))
]

{ #category : 'tests' }
SpoofVariablesTest >> testDefinitionsWithWrongNames [

	#( 'nil' '5' '{ #a : 1 }' '[ @2 ]' ) do: [ :name |
			| code |
			code := SpoofCode
				        on: ('Class { #name : <1s>, #instVars : [ ''first'' ] }' expandMacrosWith: name)
				        origin: nil
				        type: #definition.
			self assertEmpty: (SpoofVariables new
					 addDefinition: code;
					 ofCode: code) ]
]

{ #category : 'tests' }
SpoofVariablesTest >> testDefinitionsWithWrongValues [
	"A name alone is a list of one. The last list has itself inside."

	#( '''first''' #( 'first' ) 'nil' #(  ) '5' #(  ) '{ #a : 1 }' #(  ) '[ nil, 5, ''first'', [ ''second'' ] ]'
	   #( 'first' ) '[ ''first'', @2 ]' #( 'first' ) ) pairsDo: [ :value :names |
			#( instVars classVars classInstVars superclass traits pools ) do: [ :key |
					| variables |
					variables := self variablesFrom: {
							             ('Class { #name : ''ZqxFoo'', #<1s> : <2s> }' expandMacrosWith: key with: value).
							             'Class { #name : ''first'', #classVars : [ ''first'' ] }' }.
					self assertCollection: (variables ofClassNamed: 'ZqxFoo') hasSameElements: names ] ]
]

{ #category : 'tests' }
SpoofVariablesTest >> testSuperclassThatIsItself [
	"Two wrong files must not make an endless loop."

	| variables |
	variables := self variablesFrom: #( 'Class { #name : ''ZqxA'', #superclass : ''ZqxB'', #instVars : [ ''a'' ] }'
		                'Class { #name : ''ZqxB'', #superclass : ''ZqxA'', #instVars : [ ''b'' ] }' ).
	self assertCollection: (variables ofClassNamed: 'ZqxA') hasSameElements: #( 'a' 'b' )
]

{ #category : 'private' }
SpoofVariablesTest >> variablesFrom: someDefinitions [

	| variables |
	variables := SpoofVariables new.
	someDefinitions do: [ :each | variables addDefinition: (SpoofCode on: each origin: nil type: #definition) ].
	^ variables
]
