"
I load the packages of UnicodeSecurity. A group has what it needs from the other groups.

- `Core`: the tables, skeletons, strings that look alike and safe names. It needs the package Core of pharo-bidi, and adds no method to a class of Pharo;
- `Code`: the checks of source code, and the reports. It needs the package Code of pharo-bidi;
- `Critiques`: the rules that show the problems in the browser;
- `Command`: the command `check-spoofing`, for the checks of a project before a merge;
- `Inspector`: the pane that shows the hidden characters of a string. It adds two methods to `String`;
- `default`: all of these;
- `Generator`: the reader of the files of Unicode that writes the data of Core;
- `Tests`: all of it, and the tests. The tests run an example with pharo-whatwg-url, so they load its package Core.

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
			self
				bidi: spec;
				whatwgUrl: spec.
			spec
				package: 'UnicodeSecurity' with: [
						spec
							requires: #( 'Bidi' );
							postLoadDoIt: #resetCharacters ];
				package: 'UnicodeSecurity-Code' with: [ spec requires: #( 'UnicodeSecurity' 'BidiCode' ) ];
				package: 'UnicodeSecurity-Critiques' with: [ spec requires: #( 'UnicodeSecurity-Code' ) ];
				package: 'UnicodeSecurity-Command' with: [ spec requires: #( 'UnicodeSecurity-Code' ) ];
				package: 'UnicodeSecurity-Inspector' with: [ spec requires: #( 'UnicodeSecurity-Code' ) ];
				package: 'UnicodeSecurity-Generator' with: [ spec requires: #( 'UnicodeSecurity' ) ];
				package: 'UnicodeSecurity-Tests' with: [
					spec requires:
						#( 'UnicodeSecurity-Generator' 'UnicodeSecurity-Critiques' 'UnicodeSecurity-Command' 'UnicodeSecurity-Inspector'
						   'WhatwgUrl' ) ].
			spec
				group: 'Core' with: #( 'UnicodeSecurity' );
				group: 'Code' with: #( 'UnicodeSecurity-Code' );
				group: 'Critiques' with: #( 'UnicodeSecurity-Critiques' );
				group: 'Command' with: #( 'UnicodeSecurity-Command' );
				group: 'Inspector' with: #( 'UnicodeSecurity-Inspector' );
				group: 'Generator' with: #( 'UnicodeSecurity-Generator' );
				group: 'Tests' with: #( 'UnicodeSecurity-Tests' );
				group: 'default' with: #( 'Core' 'Code' 'Critiques' 'Command' 'Inspector' ) ]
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

{ #category : 'baselines' }
BaselineOfUnicodeSecurity >> whatwgUrl: spec [
	"Only the tests need it: they run the example for web addresses in the documentation."

	spec baseline: 'WhatwgUrl' with: [
			spec
				repository: 'github://Gabriel-Darbord/pharo-whatwg-url:b22b59e779d974577918eb93209ddfa1d35f3584/src';
				loads: #( 'Core' ) ]
]
