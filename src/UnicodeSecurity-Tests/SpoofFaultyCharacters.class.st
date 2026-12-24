"
I am the tables with a fault planted on purpose. `SpoofPlantedFaultTest` checks that the other tests find it.

A fault is one wrong answer for one code point, or the augmented script sets of section 5.1 of UTS #39 left out.
"
Class {
	#name : 'SpoofFaultyCharacters',
	#superclass : 'SpoofCharacters',
	#instVars : [
		'wrongPrototype',
		'wrongScript',
		'forgetsAugmentedScripts'
	],
	#category : 'UnicodeSecurity-Tests-Faults',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Faults'
}

{ #category : 'instance creation' }
SpoofFaultyCharacters class >> withoutFault [
	"Answer new tables, ready for a fault."

	^ self readFrom: SpoofData unpackedBytes readStream
]

{ #category : 'accessing' }
SpoofFaultyCharacters >> augmentedScriptsOf: aCodePoint [

	^ (forgetsAugmentedScripts or: [ aCodePoint = wrongScript ])
		  ifTrue: [ self scriptsOf: aCodePoint ]
		  ifFalse: [ super augmentedScriptsOf: aCodePoint ]
]

{ #category : 'faults' }
SpoofFaultyCharacters >> forgetAugmentedScripts [

	forgetsAugmentedScripts := true
]

{ #category : 'faults' }
SpoofFaultyCharacters >> forgetPrototypeOf: aCodePoint [
	"As if confusables.txt had no line for it."

	wrongPrototype := aCodePoint
]

{ #category : 'testing' }
SpoofFaultyCharacters >> hasPrototype: aCodePoint [

	^ aCodePoint ~= wrongPrototype and: [ super hasPrototype: aCodePoint ]
]

{ #category : 'initialization' }
SpoofFaultyCharacters >> initialize [

	super initialize.
	forgetsAugmentedScripts := false
]

{ #category : 'faults' }
SpoofFaultyCharacters >> makeLatin: aCodePoint [

	wrongScript := aCodePoint
]

{ #category : 'accessing' }
SpoofFaultyCharacters >> scriptsOf: aCodePoint [

	^ aCodePoint = wrongScript
		  ifTrue: [ SpoofScripts withCodes: #( Latn ) ]
		  ifFalse: [ super scriptsOf: aCodePoint ]
]
