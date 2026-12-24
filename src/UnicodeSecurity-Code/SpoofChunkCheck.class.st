"
I find the words inside a name that mix scripts and do not show it: section 5.1.2 of UTS #55. `SpoofNameChunks` cuts the name into words and says which are confusing. This finds a wrong letter also when the right name is nowhere in the scope.
"
Class {
	#name : 'SpoofChunkCheck',
	#superclass : 'SpoofCodeCheck',
	#category : 'UnicodeSecurity-Code-Checks',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Checks'
}

{ #category : 'accessing' }
SpoofChunkCheck class >> rank [

	^ 30
]

{ #category : 'accessing' }
SpoofChunkCheck class >> section [

	^ '5.1.2'
]

{ #category : 'checking' }
SpoofChunkCheck >> problemsIn: aCode [

	| seen |
	seen := Set new.
	^ aCode names flatCollect: [ :part |
			  (part isAscii or: [ seen includes: part string ])
				  ifTrue: [ #(  ) ]
				  ifFalse: [
						  seen add: part string.
						  (SpoofNameChunks on: part string) confusingIntervals collect: [ :each |
								  self
									  problem: #confusingWord
									  in: aCode
									  from: part start + each first - 1
									  to: part start + each last - 1
									  reason: 'mixes scripts, and looks like a word that does not' ] ] ]
]
