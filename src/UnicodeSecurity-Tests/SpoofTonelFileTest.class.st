"
I check how a Tonel file is cut into sources, and the line of each one.
"
Class {
	#name : 'SpoofTonelFileTest',
	#superclass : 'SpoofSourceTest',
	#category : 'UnicodeSecurity-Tests-Tools',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Tools'
}

{ #category : 'asserting' }
SpoofTonelFileTest >> assert: aString lines: someNumbers [
	"The number of each line where a source starts."

	self assert: ((self sourcesOf: aString) collect: [ :each | each origin line ]) equals: someNumbers
]

{ #category : 'private' }
SpoofTonelFileTest >> sourcesOf: aString [

	^ (SpoofTonelFile path: 'Foo.class.st' contents: (self source: aString)) sources
]

{ #category : 'tests' }
SpoofTonelFileTest >> testBodyWithoutEnd [
	"The rest of a file that is not Tonel is checked too."

	| sources |
	sources := self sourcesOf: 'Foo >> bar [
	^ s{0435}lf
'.
	self assert: sources size equals: 1.
	self assert: (sources first problems collect: [ :each | each visibleSuspect ]) equals: #( 's{U+0435}lf' )
]

{ #category : 'tests' }
SpoofTonelFileTest >> testBracketsInTheBody [

	| sources |
	sources := self sourcesOf: 'Foo >> bar [
	"a ] bracket"
	^ { $]. '']'' }
]

Foo >> scope [

	^ 1
]'.
	self assert: (sources collect: [ :each | each source lines first ]) equals: #( 'Foo >> bar [' 'Foo >> scope [' ).
	self assert: (sources collect: [ :each | each origin line ]) equals: #( 1 6 )
]

{ #category : 'tests' }
SpoofTonelFileTest >> testClassFile [

	self
		assert: '"
I say ""hello"".
"
Class {
	#name : ''Foo'',
	#superclass : ''Object'',
	#package : ''Foo''
}

{ #category : ''accessing'' }
Foo >> bar [

	^ 3
]'
		lines: #( 1 4 10 11 )
]

{ #category : 'tests' }
SpoofTonelFileTest >> testEmptyFile [

	self assertEmpty: (self sourcesOf: '').
	self assertEmpty: (self sourcesOf: '

')
]

{ #category : 'tests' }
SpoofTonelFileTest >> testLineEnds [
	"CR, LF and both together end a line."

	{
		(String with: Character cr).
		(String with: Character lf).
		String crlf } do: [ :end |
		self assert: ('Foo >> bar [|^ 1|]||Foo >> scope [|^ 2|]' copyReplaceAll: '|' with: end) lines: #( 1 5 ) ]
]

{ #category : 'tests' }
SpoofTonelFileTest >> testQuotesInAComment [
	"Two double quotes stand for one, and do not end the comment."

	| sources |
	sources := self sourcesOf: '"
I say ""hello"".
"
Class { #name : ''Foo'' }'.
	self assert: sources size equals: 2.
	self assert: sources first comments size equals: 1
]
