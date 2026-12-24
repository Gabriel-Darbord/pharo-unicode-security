"
I am the superclass of the rules that show the problems of a `SpoofCode` as critiques, in the browser and in each tool that runs the rules of Renraku. Each of my subclasses has some of the checks, so that a user can turn them off one by one.

The names are compared with the names of the image.

The package Bidi-Code of pharo-bidi has a rule for lines that are shown in another order, and for invisible characters outside comments and strings. My subclasses do not repeat it.
"
Class {
	#name : 'SpoofRule',
	#superclass : 'ReAbstractRule',
	#category : 'UnicodeSecurity-Critiques',
	#package : 'UnicodeSecurity-Critiques'
}

{ #category : 'accessing' }
SpoofRule class >> checkClasses [
	"Answer the subclasses of `SpoofCodeCheck` that the rule runs."

	^ self subclassResponsibility
]

{ #category : 'testing - interest' }
SpoofRule class >> checksMethod [

	^ self isAbstract not
]

{ #category : 'accessing' }
SpoofRule class >> group [

	^ self potentialBugsGroup
]

{ #category : 'testing' }
SpoofRule class >> isAbstract [

	^ self == SpoofRule
]

{ #category : 'running' }
SpoofRule >> check: aMethod forCritiquesDo: aBlock [

	self problemsIn: (SpoofCode onMethod: aMethod) do: [ :problem |
			aBlock cull: (ReTrivialCritique
					 withAnchor: (ReIntervalSourceAnchor entity: aMethod interval: (problem start to: problem stop))
					 by: self
					 hint: problem description) ]
]

{ #category : 'private' }
SpoofRule >> problemsIn: aCode do: aBlock [

	aCode
		checks: (self class checkClasses collect: [ :each | each new ]);
		scope: SpoofScope image.
	aCode problems do: aBlock
]
