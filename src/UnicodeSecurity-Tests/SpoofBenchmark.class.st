"
I measure the memory of the tables and the time of the checks. The page `docs/speed.md` has the numbers.

```smalltalk
SpoofBenchmark new memory
```
"
Class {
	#name : 'SpoofBenchmark',
	#superclass : 'Object',
	#category : 'UnicodeSecurity-Tests-Support',
	#package : 'UnicodeSecurity-Tests',
	#tag : 'Support'
}

{ #category : 'measuring' }
SpoofBenchmark >> bytesFrom: anObject [
	"Answer the memory of the object and of all that it alone brings: not the classes, the symbols and the small integers."

	| seen waiting |
	seen := IdentitySet new.
	waiting := OrderedCollection with: anObject.
	[ waiting isEmpty ] whileFalse: [
			| each |
			each := waiting removeLast.
			(each isNil or: [ each isSymbol or: [ each isClass or: [ each class isImmediateClass or: [ seen includes: each ] ] ] ])
				ifFalse: [
						seen add: each.
						each class isPointers ifTrue: [
								1 to: each class instSize do: [ :index | waiting add: (each instVarAt: index) ].
								1 to: each basicSize do: [ :index | waiting add: (each basicAt: index) ] ] ] ].
	^ seen inject: 0 into: [ :sum :each | sum + each sizeInMemory ]
]

{ #category : 'running' }
SpoofBenchmark >> memory [
	"Answer how many bytes the tables take: packed in the method, once they are read, and once somebody has asked for all look-alikes of a string."

	| characters |
	SpoofCharacters reset.
	characters := SpoofCharacters current.
	^ {
		  (#packed -> SpoofData packed sizeInMemory).
		  (#read -> (self bytesFrom: characters)).
		  (#withLookAlikes -> (self bytesFrom: (characters
				     pieces;
				     yourself))) }
]

{ #category : 'measuring' }
SpoofBenchmark >> millisecondsToRun: aBlock [

	Smalltalk garbageCollect.
	^ aBlock timeToRun asMilliSeconds
]

{ #category : 'accessing' }
SpoofBenchmark >> names: aSize [
	"Answer different names, always the same ones: the selectors of the image, with some letters replaced by look-alikes from Greek and Cyrillic. A number at the end makes a name that comes twice different."

	| random selectors names replacements |
	random := Random seed: 39.
	selectors := (Symbol selectorTable asArray select: [ :each | each isNotNil ] thenCollect: [ :each | each asString ]) sort.
	replacements := Dictionary newFrom:
		                (#( $a 16r430 $c 16r441 $e 16r435 $o 16r3BF $p 16r440 $x 16r445 ) pairsCollect: [ :letter :code |
			                 letter -> code asCharacter ]).
	names := OrderedCollection new: aSize.
	names addAll: (selectors first: (selectors size min: aSize // 2)).
	names := names asSet.
	[ names size < aSize ] whileTrue: [
			| name |
			name := (selectors atRandom: random) collect: [ :each |
					        (random nextInteger: 4) = 1
						        ifTrue: [ replacements at: each ifAbsent: [ each ] ]
						        ifFalse: [ each ] ].
			names add: ((names includes: name)
					 ifTrue: [ name , names size printString ]
					 ifFalse: [ name ]) ].
	^ names asArray
]

{ #category : 'running' }
SpoofBenchmark >> times [
	"Answer how long the main questions take, in milliseconds. The tables are read again first."

	| names groups |
	names := self names: 100000.
	groups := SpoofNameGroups new.
	SpoofCharacters reset.
	^ {
		  (#readTheTables -> (self millisecondsToRun: [ SpoofCharacters current ])).
		  (#group100000Names -> (self millisecondsToRun: [
				    groups
					    addAll: names;
					    lookAlikes ])).
		  (#check100000Names -> (self millisecondsToRun: [ names do: [ :each | (SpoofName on: each) isSafe ] ])).
		  (#checkAllCode -> (self millisecondsToRun: [ SpoofReport onImage problems ])) }
]
