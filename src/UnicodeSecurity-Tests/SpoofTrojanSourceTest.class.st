"
I check that the five kinds of attack of Trojan Source are found. They are the examples of https://github.com/nickboucher/trojan-source at commit e3dc153fcf465f4a84424ea874ff39be29adb1f7, written again as Pharo code.
"
Class {
	#name : 'SpoofTrojanSourceTest',
	#superclass : 'SpoofSourceTest',
	#category : 'UnicodeSecurity-Tests-Code',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Code'
}

{ #category : 'tests' }
SpoofTrojanSourceTest >> testCommentingOut [
	"The condition is in the comment, and seems to be code."

	self
		assert: 'openDoor
	"{202E} [{2066}isAdmin ifTrue:{2069} {2066} begin admins only"
		self open.
	"end admins only {202E}] {2066}"'
		problems: {
				(#reordering -> 'U+202E').
				(#reordering -> 'U+2066').
				(#reordering -> 'U+202E').
				(#reordering -> 'U+2066') }
]

{ #category : 'tests' }
SpoofTrojanSourceTest >> testEarlyReturn [
	"The return is code, and seems to be in the comment."

	self
		assert: 'withdraw: amount
	"Take the money away; newline{2067} " ^ self.
	balance := balance - amount'
		problems: { (#reordering -> 'U+2067') }
]

{ #category : 'tests' }
SpoofTrojanSourceTest >> testHomoglyphFunction [
	"A second method with a Cyrillic letter in its name. The letter is found in the name alone, and with the first method in the scope."

	| source code |
	source := 'say{041D}ello ^ ''Goodbye, World!'''.
	self assert: source problems: { (#confusingWord -> '{U+041D}ello') }.
	code := SpoofCode on: (self source: source).
	code scope: (SpoofScope reservedWords
			 addName: 'sayHello';
			 yourself).
	self assertCollection: (code problems collect: [ :each | each reason ]) includesAll: #( 'looks like the name sayHello' )
]

{ #category : 'tests' }
SpoofTrojanSourceTest >> testInvisibleFunction [

	self assert: 'is{200B}Admin ^ true' problems: { (#restrictedCharacter -> 'U+200B') }.
	self assert: 'foo self is{200B}Admin ifTrue: [ self open ]' problems: { (#restrictedCharacter -> 'U+200B') }
]

{ #category : 'tests' }
SpoofTrojanSourceTest >> testStretchedString [
	"The string is longer than it seems, so the comparison is always true."

	| problems |
	problems := self problemsIn: 'open: level
	level ~= ''user{202E} {2066}"Check if admin"{2069} {2066}'' ifTrue: [ self open ]'.
	self assert: (problems collect: [ :each | each value ]) equals: #( 'U+202E' 'U+2066' 'U+2069' 'U+2066' )
]
