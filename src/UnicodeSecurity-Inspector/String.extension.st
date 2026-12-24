Extension { #name : 'String' }

{ #category : '*UnicodeSecurity-Inspector' }
String >> inspectionHiddenCharacters: aBuilder [
	"Show each character that nobody can see, with its place, and whether the text needs it."

	<inspectorPresentationOrder: 5 title: 'Hidden characters'>
	| invisibles |
	invisibles := SpoofInvisibles on: self.
	^ aBuilder newTable
		  addColumn: (SpStringTableColumn title: 'Place' evaluated: [ :each | each asString ]);
		  addColumn:
			  (SpStringTableColumn title: 'Character' evaluated: [ :each | SpoofCodeProblem visible: (self copyFrom: each to: each) ]);
		  addColumn: (SpStringTableColumn title: 'Name' evaluated: [ :each | invisibles nameAt: each ]);
		  addColumn: (SpStringTableColumn title: 'Needed' evaluated: [ :each |
						   (invisibles isNeededAt: each)
							   ifTrue: [ 'yes' ]
							   ifFalse: [ 'no' ] ]);
		  items: invisibles indexes;
		  yourself
]

{ #category : '*UnicodeSecurity-Inspector' }
String >> inspectionHiddenCharactersContext: aContext [

	aContext active: (SpoofInvisibles on: self) hasInvisibles
]
