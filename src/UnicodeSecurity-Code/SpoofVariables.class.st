"
I know the variables that the code of a class can use without declaring them: its instance variables and class variables, those of its superclasses, and those of its shared pools.

```smalltalk
(SpoofVariables ofBehavior: Point) includes: 'x'. ""true""
```

For Tonel files, `addDefinition:` takes the definitions of the classes, and `ofClassNamed:` answers the variables. A class that has no definition there, such as a superclass in another project, is looked up in the image. The variables of both sides of a class then come together.

`SpoofNameCheck` compares the names in a method with them.
"
Class {
	#name : 'SpoofVariables',
	#superclass : 'Object',
	#instVars : [
		'definitions'
	],
	#category : 'UnicodeSecurity-Code-Model',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Model'
}

{ #category : 'accessing' }
SpoofVariables class >> ofBehavior: aClass [
	"Answer the names of the variables that a method of the class can use. The class is one of the image, or its class side."

	| found |
	found := aClass allInstVarNames collect: [ :each | each asString ] as: Set.
	aClass instanceSide withAllSuperclassesDo: [ :each |
			found addAll: (each classVarNames collect: [ :variable | variable asString ]).
			each sharedPools do: [ :pool | found addAll: (pool classVarNames collect: [ :variable | variable asString ]) ] ].
	^ found
]

{ #category : 'adding' }
SpoofVariables >> addDefinition: aCode [

	self
		propertiesIn: aCode
		do: [ :properties | (self namesAt: #name in: properties) do: [ :name | definitions at: name asString put: properties ] ]
]

{ #category : 'private' }
SpoofVariables >> addVariablesOf: aString to: names seen: someNames [

	(someNames includes: aString) ifTrue: [ ^ self ].
	someNames add: aString.
	definitions
		at: aString
		ifPresent: [ :properties |
				names addAll: (self variablesIn: properties).
				(self parentsIn: properties) do: [ :each | self addVariablesOf: each to: names seen: someNames ] ]
		ifAbsent: [ names addAll: (self variablesOfImageClassNamed: aString) ]
]

{ #category : 'initialization' }
SpoofVariables >> initialize [

	super initialize.
	definitions := Dictionary new
]

{ #category : 'private' }
SpoofVariables >> namesAt: aKey in: properties [
	"A file can be wrong. A name alone is a list of one, and what is no name is left out."

	| value |
	value := properties at: aKey ifAbsent: [ ^ #(  ) ].
	value isString ifTrue: [ ^ { value } ].
	^ value isArray
		  ifTrue: [ value select: [ :each | each isString ] ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'accessing' }
SpoofVariables >> ofClassNamed: aString [
	"Answer the names of the variables of the class, on both sides, with those of its superclasses, traits and pools."

	| names |
	names := Set new.
	self addVariablesOf: aString to: names seen: Set new.
	^ names
]

{ #category : 'accessing' }
SpoofVariables >> ofCode: aCode [
	"Answer the names for a method or a definition of a Tonel file."

	aCode isDefinition ifFalse: [
		^ self ofClassNamed: (aCode source substrings ifEmpty: [ '' ] ifNotEmpty: [ :words | words first ]) ].
	self
		propertiesIn: aCode
		do: [ :properties | (self namesAt: #name in: properties) do: [ :name | ^ self ofClassNamed: name asString ] ].
	^ #(  )
]

{ #category : 'private' }
SpoofVariables >> parentsIn: properties [
	"The traits are an expression, such as TFirst + TSecond. Its other words name no class."

	| traits |
	traits := (self namesAt: #traits in: properties) flatCollect: [ :each | each substrings: ' +-{}()#' ].
	^ (self namesAt: #superclass in: properties) , traits , (self namesAt: #pools in: properties)
]

{ #category : 'private' }
SpoofVariables >> propertiesIn: aCode do: aBlock [
	"Give the block the properties of a class or a trait. An extension defines no variable, and what is not STON is left out."

	| source |
	source := aCode source.
	(#( 'Class' 'Trait' ) includes: (source copyUpTo: ${) trimBoth) ifFalse: [ ^ self ].
	aBlock value: ([ STON fromString: (source copyFrom: (source indexOf: ${) to: source size) ]
			 on: Error
			 do: [ ^ self ])
]

{ #category : 'private' }
SpoofVariables >> variablesIn: properties [
	"A slot is written as its name, or as an expression such as #title => ObservableSlot."

	^ #( instVars classVars classInstVars ) flatCollect: [ :key |
		  (self namesAt: key in: properties) collect: [ :each | (each withoutPrefix: '#') copyUpTo: Character space ] ]
]

{ #category : 'private' }
SpoofVariables >> variablesOfImageClassNamed: aString [

	^ self class environment
		  at: aString asSymbol
		  ifPresent: [ :class |
				  class isBehavior
					  ifTrue: [ (self class ofBehavior: class) , (self class ofBehavior: class classSide) ]
					  ifFalse: [ #(  ) ] ]
		  ifAbsent: [ #(  ) ]
]
