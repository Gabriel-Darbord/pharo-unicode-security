"
I show the problems in the definition and in the comment of a class. All default checks run there, because the rule of pharo-bidi looks at methods only.
"
Class {
	#name : 'SpoofClassRule',
	#superclass : 'SpoofRule',
	#category : 'UnicodeSecurity-Critiques',
	#package : 'UnicodeSecurity-Critiques'
}

{ #category : 'accessing' }
SpoofClassRule class >> checkClasses [

	^ SpoofCodeCheck default collect: [ :each | each class ]
]

{ #category : 'testing - interest' }
SpoofClassRule class >> checksClass [

	^ true
]

{ #category : 'testing - interest' }
SpoofClassRule class >> checksMethod [

	^ false
]

{ #category : 'accessing' }
SpoofClassRule class >> rationale [

	^ 'The definition or the comment of the class has a name that looks like another one, an invisible character, or text that is shown in another order. See https://www.unicode.org/reports/tr55/'
]

{ #category : 'accessing' }
SpoofClassRule class >> ruleName [

	^ 'Definition or comment of the class is not what it seems'
]

{ #category : 'running' }
SpoofClassRule >> check: aClass forCritiquesDo: aBlock [

	aClass isMeta ifTrue: [ ^ self ].
	{
		((SpoofCode onDefinition: aClass) -> 'definition').
		((SpoofCode onCommentOf: aClass) -> 'comment') } do: [ :each |
			self problemsIn: each key do: [ :problem |
					aBlock cull: (ReTrivialCritique withAnchor: (ReSourceAnchor entity: aClass) by: self hint: ('{1}, {2}' format: {
									  each value.
									  problem description })) ] ]
]
