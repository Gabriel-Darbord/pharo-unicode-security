"
I load the packages of UnicodeSecurity.

- `Core`: the tables, skeletons, strings that look alike and safe names. It needs the package Core of pharo-bidi, and adds no method to a class of Pharo;
- `Code`: Core, and the checks of source code. It needs the package Code of pharo-bidi;
- `Generator`: Core, and the reader of the files of Unicode that writes the data of Core;
- `Tests`: all of it, and the tests;
- `default`: Core and Code.

```smalltalk
Metacello new
	baseline: 'UnicodeSecurity';
	repository: 'github://Gabriel-Darbord/pharo-unicode-security:main/src';
	load
```
"
Class {
	#name : 'BaselineOfUnicodeSecurity',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfUnicodeSecurity',
	#package : 'BaselineOfUnicodeSecurity'
}

{ #category : 'baselines' }
BaselineOfUnicodeSecurity >> baseline: spec [

	<baseline>
	spec for: #common do: [
			self bidi: spec.
			spec
				package: 'UnicodeSecurity' with: [
						spec
							requires: #( 'Bidi' );
							postLoadDoIt: #resetCharacters ];
				package: 'UnicodeSecurity-Code' with: [ spec requires: #( 'UnicodeSecurity' 'BidiCode' ) ];
				package: 'UnicodeSecurity-Generator' with: [ spec requires: #( 'UnicodeSecurity' ) ];
				package: 'UnicodeSecurity-Tests' with: [ spec requires: #( 'UnicodeSecurity-Generator' 'UnicodeSecurity-Code' ) ].
			spec
				group: 'Core' with: #( 'UnicodeSecurity' );
				group: 'Code' with: #( 'UnicodeSecurity-Code' );
				group: 'Generator' with: #( 'UnicodeSecurity-Generator' );
				group: 'Tests' with: #( 'UnicodeSecurity-Tests' );
				group: 'default' with: #( 'Core' 'Code' ) ]
]

{ #category : 'baselines' }
BaselineOfUnicodeSecurity >> bidi: spec [
	"Pinned to a commit: the project has no release yet. The core needs only the algorithm, and the packages about code need the reader of code too."

	spec
		baseline: 'Bidi' with: [
				spec
					repository: 'github://Gabriel-Darbord/pharo-bidi:cacb90c99126f4771675c950c250c726b3a38ba5/src';
					loads: #( 'Core' ) ];
		project: 'BidiCode' copyFrom: 'Bidi' with: [ spec loads: #( 'Code' ) ]
]

{ #category : 'actions' }
BaselineOfUnicodeSecurity >> resetCharacters [
	"An image that has used an older version keeps the tables made from its data. Metacello sends this after it loads the package UnicodeSecurity."

	self class environment at: #SpoofCharacters ifPresent: [ :charactersClass | charactersClass reset ]
]
