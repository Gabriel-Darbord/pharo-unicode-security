"
I find the names that look alike among many names.

```smalltalk
| names |
names := SpoofNameGroups new.
names addAll: #( 'modern' 'modem' 'scope' 'rnodern' ).
names lookAlikes. ""#(#('modern' 'modem' 'rnodern'))""
names lookAlikesOf: 'modern'. ""#('modem' 'rnodern')""
```

I keep the names in a dictionary, by their skeletons, so that no name is compared with another one. The time grows with the number of names, not with the number of pairs.

Two names that are the same text, such as an accented letter written as one character or as two, count as one name: the first that came.
"
Class {
	#name : 'SpoofNameGroups',
	#superclass : 'Object',
	#instVars : [
		'builder',
		'groups'
	],
	#category : 'UnicodeSecurity-Look-alikes',
	#package : 'UnicodeSecurity',
	#tag : 'Look-alikes'
}

{ #category : 'instance creation' }
SpoofNameGroups class >> builder: aSkeletonBuilder [
	"Without this message, the names are in a text from left to right."

	^ self basicNew setBuilder: aSkeletonBuilder
]

{ #category : 'instance creation' }
SpoofNameGroups class >> new [

	^ self builder: SpoofSkeletonBuilder leftToRight
]

{ #category : 'adding' }
SpoofNameGroups >> add: aString [

	| group |
	group := groups at: (builder skeletonOf: aString) ifAbsentPut: [ OrderedCollection new: 1 ].
	(group anySatisfy: [ :each | self is: each equivalentTo: aString ]) ifFalse: [ group add: aString ].
	^ aString
]

{ #category : 'adding' }
SpoofNameGroups >> addAll: someStrings [

	someStrings do: [ :each | self add: each ].
	^ someStrings
]

{ #category : 'private' }
SpoofNameGroups >> is: aString equivalentTo: anotherString [

	aString = anotherString ifTrue: [ ^ true ].
	(aString isWideString or: [ anotherString isWideString ]) ifFalse: [ ^ false ].
	^ (SpoofComparison of: aString with: anotherString builder: builder) isEquivalent
]

{ #category : 'accessing' }
SpoofNameGroups >> lookAlikes [
	"Answer the groups of at least two names, in the order in which the names came."

	^ groups values select: [ :each | each size > 1 ] thenCollect: [ :each | each asArray ]
]

{ #category : 'accessing' }
SpoofNameGroups >> lookAlikesOf: aString [
	"Answer my names that look like this one, without the name itself."

	^ ((groups at: (builder skeletonOf: aString) ifAbsent: [ #(  ) ]) reject: [ :each | self is: each equivalentTo: aString ])
		  asArray
]

{ #category : 'initialization' }
SpoofNameGroups >> setBuilder: aSkeletonBuilder [

	builder := aSkeletonBuilder.
	groups := OrderedDictionary new
]
