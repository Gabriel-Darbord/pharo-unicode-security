"
I check the pane that shows the hidden characters in the inspector of a string.
"
Class {
	#name : 'SpoofInspectionTest',
	#superclass : 'SpoofStringTest',
	#category : 'UnicodeSecurity-Tests-Tools',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tools'
}

{ #category : 'private' }
SpoofInspectionTest >> isActiveFor: someCodePoints [

	| context |
	context := StInspectionContext new.
	(self string: someCodePoints) inspectionHiddenCharactersContext: context.
	^ context isActive
]

{ #category : 'private' }
SpoofInspectionTest >> rowsOf: someCodePoints [

	| table |
	table := (self string: someCodePoints) inspectionHiddenCharacters: SpPresenter new.
	^ table items asArray collect: [ :each | table columns collect: [ :column | column evaluation value: each ] as: Array ]
]

{ #category : 'tests' }
SpoofInspectionTest >> testPaneIsHiddenWithoutHiddenCharacters [

	self deny: (self isActiveFor: '0061 0009 000D 0430').
	self assert: (self isActiveFor: '0061 200B')
]

{ #category : 'tests' }
SpoofInspectionTest >> testRows [
	"The mark after the Hebrew letter is needed, and the override is not."

	self assert: (self rowsOf: '0061 200B 0062 0005') equals: #( #( '2' 'U+200B' 'ZWSP' 'no' ) #( '4' 'U+0005' 'U+0005' 'no' ) ).
	self assert: (self rowsOf: '05D0 200F 0021') equals: #( #( '2' 'U+200F' 'RLM' 'yes' ) ).
	self assert: (self rowsOf: '05D0 202E 0021') equals: #( #( '2' 'U+202E' 'RLO' 'no' ) )
]
