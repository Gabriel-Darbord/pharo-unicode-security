"
I check which invisible characters a text needs. The strings are written as code points.
"
Class {
	#name : 'SpoofInvisiblesTest',
	#superclass : 'SpoofStringTest',
	#category : 'UnicodeSecurity-Tests-Code',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Code'
}

{ #category : 'asserting' }
SpoofInvisiblesTest >> assert: someCodePoints intervals: someIntervals [

	self assert: (SpoofInvisibles on: (self string: someCodePoints)) intervals equals: someIntervals
]

{ #category : 'asserting' }
SpoofInvisiblesTest >> assertNeeded: someCodePoints [

	self assert: someCodePoints -> (SpoofInvisibles on: (self string: someCodePoints)) intervals equals: someCodePoints -> #(  )
]

{ #category : 'tests' }
SpoofInvisiblesTest >> testCharactersThatNoTextNeeds [

	#( '0000' '0005' '007F' '009F' '00AD' '115F' '2063' '2800' '3164' 'FEFF' 'FFA0' ) do: [ :each |
		self assert: '0061 ' , each intervals: { (2 to: 2) } ]
]

{ #category : 'tests' }
SpoofInvisiblesTest >> testDirectionMarks [

	self
		assertNeeded: '05D0 200E 0021';
		assertNeeded: '2067 05D0 2069 0061'.
	self assert: '200F' intervals: { (1 to: 1) }.
	self assert: '2067 05D0' intervals: { (1 to: 1) }.
	self assert: '202E 05D0 202C' intervals: { (1 to: 1) }
]

{ #category : 'tests' }
SpoofInvisiblesTest >> testEmoji [
	"A family, a woman with a laptop and a colour of skin, a red heart, a keycap, and the flag of Scotland."

	self
		assertNeeded: '1F468 200D 1F469 200D 1F467';
		assertNeeded: '1F469 1F3FD 200D 1F4BB';
		assertNeeded: '2764 FE0F';
		assertNeeded: '2764 FE0F 200D 1F525';
		assertNeeded: '0031 FE0F 20E3';
		assertNeeded: '1F3F4 E0067 E0062 E0073 E0063 E0074 E007F'
]

{ #category : 'tests' }
SpoofInvisiblesTest >> testJoiners [

	self assertNeeded: '0628 0647 200C 0631 0648 0632'.
	self assert: '0061 200D 0062' intervals: { (2 to: 2) }
]

{ #category : 'tests' }
SpoofInvisiblesTest >> testTagsWithoutAFlag [
	"Tag characters can carry a hidden text in ASCII."

	self assert: '0061 E0068 E0069 E007F' intervals: { (2 to: 4) }.
	self assert: '1F3F4 E0067 E0062' intervals: { (2 to: 3) }
]

{ #category : 'tests' }
SpoofInvisiblesTest >> testTextWithoutSpaces [

	self assertNeeded: '0E01 0E02 200B 0E03'.
	self assert: '0061 200B 0062' intervals: { (2 to: 2) }
]

{ #category : 'tests' }
SpoofInvisiblesTest >> testVariationSelectors [

	self
		assertNeeded: '845B E0100';
		assertNeeded: '1820 180B'.
	self assert: '0061 FE0F' intervals: { (2 to: 2) }.
	self assert: '1F600 E0100 E0101 E0102' intervals: { (3 to: 4) }
]

{ #category : 'tests' }
SpoofInvisiblesTest >> testVisibleFormatCharacters [

	self
		assertNeeded: '0600 0661 0662';
		assertNeeded: '06DD 0661';
		assertNeeded: '0061 0009 000D 000A 0062'
]
