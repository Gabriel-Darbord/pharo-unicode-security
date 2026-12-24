"
I load the packages of UnicodeSecurity.

- `Core`: the tables, skeletons, strings that look alike and safe names. It needs the package Core of pharo-bidi, and adds no method to a class of Pharo;
- `Generator`: Core, and the reader of the files of Unicode that writes the data of Core;
- `Tests`: all of it, and the tests;
- `default`: Core.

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
				package: 'UnicodeSecurity-Generator' with: [ spec requires: #( 'UnicodeSecurity' ) ];
				package: 'UnicodeSecurity-Tests' with: [ spec requires: #( 'UnicodeSecurity-Generator' ) ].
			spec
				group: 'Core' with: #( 'UnicodeSecurity' );
				group: 'Generator' with: #( 'UnicodeSecurity-Generator' );
				group: 'Tests' with: #( 'UnicodeSecurity-Tests' );
				group: 'default' with: #( 'Core' ) ]
]

{ #category : 'baselines' }
BaselineOfUnicodeSecurity >> bidi: spec [
	"Pinned to a commit: the project has no release yet."

	spec baseline: 'Bidi' with: [
			spec
				repository: 'github://Gabriel-Darbord/pharo-bidi:cacb90c99126f4771675c950c250c726b3a38ba5/src';
				loads: #( 'Core' ) ]
]

{ #category : 'actions' }
BaselineOfUnicodeSecurity >> resetCharacters [
	"An image that has used an older version keeps the tables made from its data. Metacello sends this after it loads the package UnicodeSecurity."

	self class environment at: #SpoofCharacters ifPresent: [ :charactersClass | charactersClass reset ]
]
