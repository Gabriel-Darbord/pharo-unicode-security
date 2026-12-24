"
I check packages of the image. `SpoofReport class>>onPackage:` makes me.
"
Class {
	#name : 'SpoofImageReport',
	#superclass : 'SpoofReport',
	#instVars : [
		'packages'
	],
	#category : 'UnicodeSecurity-Code-Reports',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Reports'
}

{ #category : 'private' }
SpoofImageReport >> addNamesTo: aScope [
	"The scope knows the messages of the image that are in ASCII."

	self sourcesDo: [ :source |
		(source isDefinition or: [ source isAscii not ]) ifTrue: [ source declaredNames do: [ :each | aScope addName: each ] ] ]
]

{ #category : 'printing' }
SpoofImageReport >> placeOf: aProblem [

	^ String streamContents: [ :stream |
			  stream
				  print: aProblem origin;
				  nextPutAll: ' line ';
				  print: aProblem line ]
]

{ #category : 'initialization' }
SpoofImageReport >> setPackages: somePackages [

	packages := somePackages asArray sort: [ :a :b | a name <= b name ]
]

{ #category : 'enumerating' }
SpoofImageReport >> sourcesDo: aBlock [

	packages do: [ :package |
			package definedClasses do: [ :each |
					aBlock
						value: (SpoofCode onDefinition: each);
						value: (SpoofCode onCommentOf: each) ].
			package methods do: [ :each | aBlock value: (SpoofCode onMethod: each) ] ]
]
