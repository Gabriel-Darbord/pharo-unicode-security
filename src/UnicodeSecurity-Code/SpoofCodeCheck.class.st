"
I look for one kind of problem in a `SpoofCode`. Each of my subclasses follows one section of UTS #55, which its method `section` names.

To add a check, make a subclass with the methods `section` on the class side and `problemsIn:` on the instance side. `isActiveByDefault` says whether a `SpoofCode` runs it when nobody chooses.

```smalltalk
SpoofCodeCheck default collect: [ :each | each class section ].
```
"
Class {
	#name : 'SpoofCodeCheck',
	#superclass : 'Object',
	#category : 'UnicodeSecurity-Code-Checks',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Checks'
}

{ #category : 'accessing' }
SpoofCodeCheck class >> default [
	"Answer an instance of each check that runs when nobody chooses."

	^ (self allSubclasses select: [ :each | each isAbstract not and: [ each isActiveByDefault ] ]) asArray
		  sort: [ :a :b | a rank < b rank or: [ a rank = b rank and: [ a name <= b name ] ] ];
		  collect: [ :each | each new ]
]

{ #category : 'testing' }
SpoofCodeCheck class >> isAbstract [

	^ self == SpoofCodeCheck
]

{ #category : 'testing' }
SpoofCodeCheck class >> isActiveByDefault [

	^ true
]

{ #category : 'accessing' }
SpoofCodeCheck class >> rank [
	"When two checks find the same characters, the one with the lower rank is told."

	^ 50
]

{ #category : 'accessing' }
SpoofCodeCheck class >> section [
	"Answer the number of the section of UTS #55 that asks for the check."

	^ self subclassResponsibility
]

{ #category : 'testing' }
SpoofCodeCheck >> needsOtherThanAscii [
	"Most checks find nothing in code that is pure ASCII, and are not run on it."

	^ true
]

{ #category : 'private' }
SpoofCodeCheck >> problem: aSymbol in: aCode from: start to: stop reason: aString [

	^ (SpoofCodeProblem
		   kind: aSymbol
		   in: aCode source
		   from: start
		   to: stop
		   reason: aString) setCode: aCode check: self
]

{ #category : 'checking' }
SpoofCodeCheck >> problemsIn: aCode [
	"Answer a collection of SpoofCodeProblem."

	^ self subclassResponsibility
]
