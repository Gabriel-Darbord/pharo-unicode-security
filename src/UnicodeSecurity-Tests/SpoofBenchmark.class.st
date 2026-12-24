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
	"Answer how many bytes the tables take, packed in the method and once they are read."

	^ {
		  (#packed -> SpoofData packed sizeInMemory).
		  (#read -> (self bytesFrom: SpoofCharacters current)) }
]
