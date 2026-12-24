"
I check how a source is cut into parts, which names are compared, and that good code in many languages stays quiet.
"
Class {
	#name : 'SpoofCodeTest',
	#superclass : 'SpoofSourceTest',
	#category : 'UnicodeSecurity-Tests-Code',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Code'
}

{ #category : 'asserting' }
SpoofCodeTest >> assert: aString parts: someAssociations [

	self
		assert: ((SpoofCode on: (self source: aString)) parts collect: [ :each | each kind -> each string ])
		equals: someAssociations
]

{ #category : 'tests - literals' }
SpoofCodeTest >> testAddressInAString [

	self assert: 'foo ^ ''https://p{0430}ypal.com''' problems: { (#confusingWord -> 'p{U+0430}ypal') }
]

{ #category : 'tests - problems' }
SpoofCodeTest >> testChecksCanBeTurnedOff [

	| code |
	code := SpoofCode on: (self source: 'foo ^ ''p{0430}ypal''').
	self denyEmpty: code problems.
	code without: SpoofTextCheck.
	self assertEmpty: code problems.
	code with: SpoofTextCheck.
	self denyEmpty: code problems
]

{ #category : 'tests - quiet' }
SpoofCodeTest >> testCommentsInManyLanguages [
	"Arabic, Hebrew, Greek, Russian and Japanese."

	self
		assertQuiet: 'foo
	"{0623}{0636}{0641} {0627}{0644}{0639}{0646}{0635}{0631} (OrderedCollection) {0641}{064A} {0627}{0644}{0646}{0647}{0627}{064A}{0629}{060C} 12 {0645}{0631}{0629}."
	^ self add: 3';
		assertQuiet: 'foo
	"{05D4}{05D5}{05E1}{05E3} {05D0}{05EA} {05D4}{05D0}{05D9}{05D1}{05E8} (OrderedCollection) {05D1}{05E1}{05D5}{05E3}, 12 {05E4}{05E2}{05DE}{05D9}{05DD}."
	^ self add: 3 "{05E9}{05DC}{05D5}{05DD}"';
		assertQuiet: 'foo
	"{03A0}{03C1}{03BF}{03C3}{03B8}{03AD}{03C4}{03B5}{03B9} {03C4}{03BF} {03C3}{03C4}{03BF}{03B9}{03C7}{03B5}{03AF}{03BF} {03C3}{03C4}{03BF} {03C4}{03AD}{03BB}{03BF}{03C2}."
	^ self add: 3';
		assertQuiet: 'foo
	"{0414}{043E}{0431}{0430}{0432}{043B}{044F}{0435}{0442} {044D}{043B}{0435}{043C}{0435}{043D}{0442} {0432} {043A}{043E}{043D}{0435}{0446} {0441}{043F}{0438}{0441}{043A}{0430}: {0430} + {0441}."
	^ self add: 3';
		assertQuiet: 'foo
	"{8981}{7D20}{3092}{672B}{5C3E}{306B}{8FFD}{52A0}{3057}{307E}{3059}{3002}{300C}self{300D}{3092}{8FD4}{3059}{3000}{FF08}{30EA}{30B9}{30C8}{FF09}"
	^ self add: 3'
]

{ #category : 'tests - literals' }
SpoofCodeTest >> testControlCharacters [

	self assert: 'foo ^ ''Total{0005}size''' problems: { (#invisibleCharacter -> 'U+0005') }.
	self assert: 'foo {000C}^ 3' problems: { (#lineEnd -> 'U+000C') }.
	self assertQuiet: 'foo ^ ''a' , String tab , String crlf , 'b'''
]

{ #category : 'tests - parts' }
SpoofCodeTest >> testDefinition [
	"The strings in the definition of a class are names."

	| code |
	code := SpoofCode on: 'Object << #Foo slots: { #bar }; package: ''Foo-Core''' origin: nil type: #definition.
	self assert: (code names anySatisfy: [ :each | each string = 'Foo' ]).
	self assertEmpty: code literals.
	self assertEmpty: code problems
]

{ #category : 'tests - problems' }
SpoofCodeTest >> testDigitsOfAnotherSystemInANumber [
	"Pharo takes them. The Bengali digit four looks like 8, and 1 with it is 14."

	self
		assert: 'foo ^ 1{09EA}' problems: { (#mixedDigits -> 'U+09EA') };
		assert: 'foo ^ 10{09EA}0' problems: { (#mixedDigits -> 'U+09EA') };
		assert: 'foo ^ 1{0660}' problems: { (#mixedDigits -> 'U+0660') };
		assert: 'foo ^ {09EA}' problems: { (#lookAlikeNumber -> 'U+09EA') }
]

{ #category : 'tests - problems' }
SpoofCodeTest >> testEachCheckHasASection [

	SpoofCodeCheck subclasses do: [ :each |
			self assert: (each section matchesRegex: '[1-5]\.[0-9.]+').
			self deny: each comment isEmpty ]
]

{ #category : 'tests - literals' }
SpoofCodeTest >> testLiteralsThatLookAlike [

	self assert: 'foo ^ #( $a ${0430} )' problems: { (#lookAlikeLiteral -> 'U+0430') }.
	self assert: 'foo ^ #{0441}ode ~= ''code''' problems: { (#confusingWord -> '{U+0441}ode') }.
	self assertQuiet: 'foo ^ #( $a ${00E1} $l $1 )'
]

{ #category : 'tests - problems' }
SpoofCodeTest >> testNameThatLooksLikeAPartOfANumber [
	"Pharo sends a message to the number."

	self
		assert: 'foo ^ 1{0435}5' problems: { (#lookAlikeNumber -> '{U+0435}5') };
		assert: 'foo ^ 2{0455}3' problems: { (#lookAlikeNumber -> '{U+0455}3') };
		assert: 'foo ^ 9{0445}' problems: { (#lookAlikeNumber -> 'U+0445') };
		assert: 'foo ^ 100{043E}' problems: { (#lookAlikeNumber -> 'U+043E') };
		assert: 'foo ^ {0435}5 + 1{0435}5 + 2{0435}5' problems: { (#lookAlikeNumber -> '{U+0435}5') };
		assertQuiet: 'foo ^ 1 {0435}5';
		assertQuiet: 'foo ^ 5{043C}{0435}{0442}{0440}{043E}{0432}'
]

{ #category : 'tests - quiet' }
SpoofCodeTest >> testNamesInManyLanguages [

	self
		assertQuiet: 'caf{00E9}: gar{00E7}on ^ gar{00E7}on + 1';
		assertQuiet: '{0441}{0443}{043C}{043C}{0430}: {0447}{0438}{0441}{043B}{043E} ^ {0447}{0438}{0441}{043B}{043E} + 1';
		assertQuiet: 'delta ^ {0394}t * {03BB} + {03C0}';
		assertQuiet: '{540D}{524D} ^ ''{30E1}{30BD}{30C3}{30C9}''';
		assertQuiet: 'foo ^ ''{041F}{0440}{0438}{0432}{0435}{0442} World'''
]

{ #category : 'tests - parts' }
SpoofCodeTest >> testNumbersEndWhereTheyEndInPharo [

	self assert: '3factorial 16rFFg 1{0435}5 1{09EA} 2r1 10' parts: {
			(#number -> '3').
			(#name -> 'factorial').
			(#number -> '16rFF').
			(#name -> 'g').
			(#number -> '1').
			(#name -> (self source: '{0435}5')).
			(#number -> (self source: '1{09EA}')).
			(#number -> '2r1').

			(#number -> '10') }
]

{ #category : 'tests - parts' }
SpoofCodeTest >> testNumbersThatAreWrong [
	"The parser of Pharo fails when a number has a radix and an exponent, and no digits between them."

	self assert: '2re3 8re2 3rs1 3rd2 3rq2 1r0 2r 1_' parts: {
			(#number -> '2r').
			(#name -> 'e3').
			(#number -> '8r').
			(#name -> 'e2').
			(#number -> '3r').
			(#name -> 's1').
			(#number -> '3r').
			(#name -> 'd2').
			(#number -> '3r').
			(#name -> 'q2').
			(#number -> '1').
			(#name -> 'r0').
			(#number -> '2r').
			(#number -> '1_') }
]

{ #category : 'tests - parts' }
SpoofCodeTest >> testParts [

	self assert: 'at: i "a ''b''" ^ #x: , ''it''''s'' , $" , 16rFF' parts: {
			(#name -> 'at').
			(#name -> 'i').
			(#comment -> 'a ''b''').
			(#sign -> '^').
			(#sign -> '#').
			(#name -> 'x').
			(#sign -> ',').
			(#string -> 'it''''s').

			(#sign -> ',').
			(#character -> '"').
			(#sign -> ',').
			(#number -> '16rFF') }
]

{ #category : 'tests - parts' }
SpoofCodeTest >> testPartsOfNamesThatPharoRefuses [
	"The parser of Pharo stops at an accent or at an invisible character. A reader sees one name."

	self
		assert: ((SpoofCode on: (self source: 'e{0301}t{200B}')) parts collect: [ :each | each string ])
		equals: { (self source: 'e{0301}t{200B}') }
]

{ #category : 'tests - parts' }
SpoofCodeTest >> testPartsWithoutEnd [

	self assert: 'foo ''abc' parts: {
			(#name -> 'foo').
			(#string -> 'abc') }.
	self assert: '"abc' parts: { (#comment -> 'abc') }.
	self assert: '''' parts: { (#string -> '') }.
	self assert: '' parts: #(  )
]

{ #category : 'tests - problems' }
SpoofCodeTest >> testProblemSaysWhereAndWhy [

	| problem |
	problem := (SpoofCode on: (self source: 'foo' , String cr , '^ {0455}elf') origin: #here type: #code) problems first.
	self assert: problem line equals: 2.
	self assert: problem start equals: 7.
	self assert: problem stop equals: 10.
	self assert: problem section equals: '5.1.1'.
	self assert: problem origin equals: #here.
	self assert: problem description equals: 'line 2: {U+0455}elf: looks like the name self'
]

{ #category : 'tests - scope' }
SpoofCodeTest >> testReservedWords [

	self assert: 'foo ^ {0455}{0435}lf' problems: { (#lookAlikeName -> '{U+0455}{U+0435}lf') }.
	self assert: 'foo ^ 3 {2215} 4' problems: { (#lookAlikeName -> 'U+2215') }
]

{ #category : 'tests - scope' }
SpoofCodeTest >> testScopeOfSeveralSources [
	"Two names that are not ASCII, in two methods."

	| scope code |
	scope := SpoofScope reservedWords.
	scope addNamesOf: (SpoofCode on: (self source: '{0430}{0442} ^ 1')).
	code := SpoofCode on: (self source: '{0430}{03C4} ^ 2').
	code scope: scope.
	self assertCollection: (code problems collect: [ :each | each kind ]) includesAll: #( lookAlikeName )
]

{ #category : 'tests - scope' }
SpoofCodeTest >> testScopeOfTheImage [

	| code |
	code := SpoofCode on: (self source: 'foo ^ {041E}rderedCollection new {0441}ollect: 3').
	code
		checks: { SpoofNameCheck new };
		scope: SpoofScope image.
	self
		assert: (code problems collect: [ :each | each reason ])
		equals: #( 'looks like the name OrderedCollection' 'looks like the name collect' )
]

{ #category : 'tests - parts' }
SpoofCodeTest >> testTextOfAComment [
	"The comment of a class can have quotes."

	| code |
	code := SpoofCode on: 'I am ''a class'' "and more' origin: nil type: #comment.
	self assert: (code parts collect: [ :each | each kind ]) equals: #( comment ).
	self assertEmpty: code problems
]

{ #category : 'tests - parts' }
SpoofCodeTest >> testTextOfACommentWithProblems [

	| code |
	code := SpoofCode on: (self source: 'First.{2028}Then {202E} more') origin: nil type: #comment.
	self assert: (code problems collect: [ :each | each kind ]) equals: #( lineEnd reordering )
]

{ #category : 'tests - problems' }
SpoofCodeTest >> testVariablesOfTheClass [
	"Each of the two names can be the one that is not ASCII."

	| code |
	code := SpoofCode on: (self source: 'steal | s{0441}ope | ^ s{0441}ope').
	code without: SpoofChunkCheck.
	self assertEmpty: code problems.
	code variables: #( 'scope' ).
	self assert: (code problems collect: [ :each | each reason ]) equals: #( 'looks like the name scope' ).
	code := SpoofCode on: 'steal | scope | scope := 1. ^ scope'.
	self assertEmpty: code problems.
	code variables: [ { (self source: 's{0441}ope') } ].
	self assert: (code problems collect: [ :each | each reason ]) equals: #( 'looks like the name s{U+0441}ope' ).
	code := SpoofCode on: (self source: 'get ^ s{0441}ope').
	code
		without: SpoofChunkCheck;
		variables: { (self source: 's{0441}ope') }.
	self assertEmpty: code problems
]
