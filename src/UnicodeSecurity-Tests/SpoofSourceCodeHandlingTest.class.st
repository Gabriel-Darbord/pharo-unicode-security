"
I check the examples in the text of UTS #55, revision 5. The name of each test says the section. The examples of the standard are in C, Ada, Rust and other languages; here they are written in Pharo. A test says so where Pharo has another answer.
"
Class {
	#name : 'SpoofSourceCodeHandlingTest',
	#superclass : 'SpoofSourceTest',
	#category : 'UnicodeSecurity-Tests-Code',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Code'
}

{ #category : 'asserting' }
SpoofSourceCodeHandlingTest >> assert: aString chunks: someStrings [

	self assert: (SpoofNameChunks on: (self source: aString)) chunks equals: (someStrings collect: [ :each | self source: each ])
]

{ #category : 'asserting' }
SpoofSourceCodeHandlingTest >> assertConfusing: aString is: aBoolean [

	self assert: aString -> (SpoofNameChunks on: (self source: aString)) confusingIntervals isNotEmpty equals: aString -> aBoolean
]

{ #category : 'tests - section 1' }
SpoofSourceCodeHandlingTest >> testSection1_2_1LineSeparator [
	"Pharo takes the whole line for a comment, and some editors show the second half on a line of its own."

	self assert: 'foo: arg "Check preconditions.{2028}arg ifNil: [ ^ -1 ]."' problems: { (#lineEnd -> 'U+2028') }
]

{ #category : 'tests - section 1' }
SpoofSourceCodeHandlingTest >> testSection1_2_1NextLine [

	self assert: 'foo "Here we must not yet{0085}^ nil. we need to close the file first."' problems: { (#lineEnd -> 'U+0085') }
]

{ #category : 'tests - section 1' }
SpoofSourceCodeHandlingTest >> testSection1_2_2LettersOfThreeScripts [

	self assert: 'foo {0410} := A. ^ {0391}' problems: {
			(#lookAlikeName -> 'U+0410').
			(#lookAlikeName -> 'U+0391') }
]

{ #category : 'tests - section 1' }
SpoofSourceCodeHandlingTest >> testSection1_2_2Loop [
	"The program zeros a diagonal, and seems to zero the matrix."

	self
		assert: 'zero: matrix rows: rows columns: columns
	1 to: rows do: [ :i |
		1 to: columns do: [ :{0456} | (matrix at: i) at: i put: 0 ] ]'
		problems: { (#lookAlikeName -> 'U+0456') }
]

{ #category : 'tests - section 1' }
SpoofSourceCodeHandlingTest >> testSection1_2_3EmptyString [

	self
		assert:
		'foo Transcript show: ''encountered ''; show: (errors = 0 ifTrue: [ ''{200F}'' ] ifFalse: [ '' 0 {200F}'' ]); show: ''errors'''
		problems: {
				(#invisibleCharacter -> 'U+200F').
				(#invisibleCharacter -> 'U+200F') }
]

{ #category : 'tests - section 1' }
SpoofSourceCodeHandlingTest >> testSection1_2_3RangeOfLetters [
	"The range in Ada has only signs between the letters. In Pharo the word to: is between them, and keeps them in order. In an array they change places."

	self assertQuiet: 'foo ${05EA} to: ${05D0} do: [ :letter | self show: letter ]'.
	self assert: 'foo ^ #( ${05EA} ${05D0} )' problems: { (#reordering -> '${U+05EA}') }
]

{ #category : 'tests - section 1' }
SpoofSourceCodeHandlingTest >> testSection1_2_3Shift [

	self assert: 'foo: x ^ x {200F}<<{200F}{200E} 8' problems: {
			(#invisibleCharacter -> 'U+200F').
			(#invisibleCharacter -> 'U+200F').
			(#invisibleCharacter -> 'U+200E') }
]

{ #category : 'tests - section 1' }
SpoofSourceCodeHandlingTest >> testSection1_3_1WrongKeyboard [

	self assert: 'HTTPO{0442}{0432}{0435}{0442} ^ self' problems: { (#confusingWord -> 'O{U+0442}{U+0432}{U+0435}{U+0442}') }.
	self assertQuiet: 'HTTP{041E}{0442}{0432}{0435}{0442} ^ self'.
	self assert: '{0425}{041C}LDocument ^ self' problems: { (#confusingWord -> '{U+0425}{U+041C}L') }
]

{ #category : 'tests - section 1' }
SpoofSourceCodeHandlingTest >> testSection1_3_2Table1 [
	"The string and the comment of the last example in the table change places. The first example has a word in Latin letters between its Hebrew parts, because Pharo names the arguments."

	self
		assert: 'foo ^ ''{0645}{0648}{0627}{0621}'' "{0631}{0633}{0627}{0644}{0629} {0627}{0644}{0639}{0646}{0635}{0631}."'
		problems: { (#reordering -> '''') }.
	self assertQuiet: 'foo ^ ''{05D4}{05E9}{05EA}{05D1}{05E9}: {1} {2}'' format: { {05D4}{05D5}{05D3}{05E2}{05D4}. self }'
]

{ #category : 'tests - section 5' }
SpoofSourceCodeHandlingTest >> testSection5_1_1EquivalentNames [
	"The standard tells of no names that the language takes for the same. Pharo compares names character by character, so they are different names."

	self assert: 'foo: {212A} ^ K' problems: { (#lookAlikeName -> 'U+212A') }.
	self assert: 'foo e{0301}t := {00E9}t' problems: { (#lookAlikeName -> '{U+00E9}t') }
]

{ #category : 'tests - section 5' }
SpoofSourceCodeHandlingTest >> testSection5_1_1NamesInAscii [
	"The standard lets a tool leave them out. Here they are off by default."

	| code |
	code := SpoofCode on: 'foo l1 := ll'.
	self assertEmpty: code problems.
	self
		assert: ((code with: SpoofAsciiNameCheck) problems collect: [ :each | each description ])
		equals: #( 'line 1: ll: looks like the name l1' )
]

{ #category : 'tests - section 5' }
SpoofSourceCodeHandlingTest >> testSection5_1_1SameInOneDirection [

	self assert: 'foo a{05D0}1 := a1{05D0}' problems: { (#lookAlikeName -> 'a1{U+05D0}') }
]

{ #category : 'tests - section 5' }
SpoofSourceCodeHandlingTest >> testSection5_1_1WholeWords [

	self
		assert: 'foo {0456}{0455}{0455}{0440}{0430}{0441}{0435} := isspace'
		problems: { (#lookAlikeName -> '{U+0456}{U+0455}{U+0455}{U+0440}{U+0430}{U+0441}{U+0435}') }.
	self assert: 'foo {0435}{0445}{0440} := exp' problems: { (#lookAlikeName -> '{U+0435}{U+0445}{U+0440}') }.
	self assert: 'foo {0441} := c' problems: { (#lookAlikeName -> 'U+0441') }.
	self assert: 'foo {039A}{0391}{0399} := KAI' problems: { (#lookAlikeName -> '{U+039A}{U+0391}{U+0399}') }
]

{ #category : 'tests - section 5' }
SpoofSourceCodeHandlingTest >> testSection5_1_2_1Chunks [

	self
		assert: 'TypeII' chunks: #( 'Type' 'II' );
		assert: 'OCaml' chunks: #( 'O' 'Caml' );
		assert: 'HTTP{0417}{0430}{043F}{0440}{043E}{0441}' chunks: #( 'HTTP' '{0417}{0430}{043F}{0440}{043E}{0441}' );
		assert: 'UAX9ClauseHL4' chunks: #( 'UAX9' 'Clause' 'HL4' );
		assert: 'LOUD_SNAKE' chunks: #( 'LOUD' '_' 'SNAKE' );
		assert: 'Fancy_Snake' chunks: #( 'Fancy' '_' 'Snake' );
		assert: 'snake-kebab' chunks: #( 'snake' '-' 'kebab' );
		assert: 'Paral{00B7}lel' chunks: #( 'Paral{00B7}lel' );
		assert: 'microB' chunks: #( 'micro' 'B' );
		assert: 'micro{15AF}' chunks: #( 'micro{15AF}' );
		assert: 'HTTP{0938}{0930}{094D}{0935}{0930}' chunks: #( 'HTTP{0938}{0930}{094D}{0935}{0930}' );
		assert: 'dromedaryCamel' chunks: #( 'dromedary' 'Camel' );
		assert: 'snakeELEPHANTSnake' chunks: #( 'snake' 'ELEPHANT' 'Snake' )
]

{ #category : 'tests - section 5' }
SpoofSourceCodeHandlingTest >> testSection5_1_2_2Confusing [

	self
		assertConfusing: '{0421}{0442}{0440}{043E}{043A}a' is: true;
		assertConfusing: '{039C}{0399}{039A}{03A1}A' is: true;
		assertConfusing: 'micro{15AF}' is: true
]

{ #category : 'tests - section 5' }
SpoofSourceCodeHandlingTest >> testSection5_1_2_2VisiblyMixed [

	self
		assertConfusing: '{0394}t' is: false;
		assertConfusing: '{03BC}{044D}ow' is: false;
		assertConfusing: 'HTTP{0938}{0930}{094D}{0935}{0930}' is: false
]

{ #category : 'tests - section 5' }
SpoofSourceCodeHandlingTest >> testSection5_1_3CharacterForNoName [
	"The letter looks like an exclamation mark. The first check has this answer, and the check of the characters alone has the other one."

	| code |
	code := SpoofCode on: (self source: 'foo{01C3} ^ self').
	code checks: { SpoofProfileCheck new }.
	self assert: (code problems collect: [ :each | each kind ]) equals: #( restrictedCharacter ).
	code without: SpoofProfileCheck.
	self assertEmpty: code problems
]

{ #category : 'tests - section 5' }
SpoofSourceCodeHandlingTest >> testSection5_1_3Joiners [

	self assertQuiet: 'foo ^ {0628}{0647}{200C}{0631}{0648}{0632}'.
	self assert: 'foo ^ V{200C}ersion' problems: { (#joiner -> 'U+200C') }.
	self assert: 'foo ^ {0628}{0647}{200C}{0631}{0648}{200C}{0632}' problems: { (#joiner -> 'U+200C') }
]

{ #category : 'tests - section 5' }
SpoofSourceCodeHandlingTest >> testSection5_1_4NamesThatAreDifferentInPharo [
	"The names so3 and SO3 are the same in a language that takes no care of capital letters. In Pharo they are two names, and they do not look alike."

	self assertQuiet: 'foo so3 := SO3'.
	self assert: 'foo {1D493} := r' problems: { (#lookAlikeName -> 'U+1D493') }
]

{ #category : 'tests - section 5' }
SpoofSourceCodeHandlingTest >> testSection5_1_5EndOfComment [
	"The standard has a look-alike of the end of a comment in C. Pharo ends a comment with a double quote."

	self
		assert: 'foo: message
	"Check preconditions... {201D} message ifNil: [ ^ self ]. {201C} OK."'
		problems: { (#commentEnd -> 'U+201D') }.
	self
		assert: 'foo
	"Check preconditions... '''' self check. '''' OK."'
		problems: { (#commentEnd -> '''''') }
]

{ #category : 'tests - section 5' }
SpoofSourceCodeHandlingTest >> testSection5_1_5QuotationMarksInAComment [

	self assertQuiet: 'foo
	"It is {201C}good to have more{201D}, he said: {201C}Say yes.{201D} {00AB} et {00BB} {201E}So{201C}, {201C}a + b{201D}"'
]

{ #category : 'tests - section 5' }
SpoofSourceCodeHandlingTest >> testSection5_1_6MarkThatActsOutsideItsComment [

	self assert: 'foo "Say hello {2067}" ^ self' problems: { (#reordering -> 'U+2067') }.
	self assertQuiet: 'foo "Say {2067}{05E9}{05DC}{05D5}{05DD}{2069} to all" ^ self'
]
