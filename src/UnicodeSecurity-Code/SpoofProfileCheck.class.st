"
I find the characters that a name or a number should not have: section 5.1.3 of UTS #55. I use the profile `SpoofProfile sourceCode`, and I tell also of digits of two systems and of marks that hide, which are in sections 5.3 and 5.4 of UTS #39.

UTS #55 asks that one can turn this check off alone: `SpoofCode>>without:` does it.
"
Class {
	#name : 'SpoofProfileCheck',
	#superclass : 'SpoofCodeCheck',
	#category : 'UnicodeSecurity-Code-Checks',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Checks'
}

{ #category : 'accessing' }
SpoofProfileCheck class >> rank [

	^ 25
]

{ #category : 'accessing' }
SpoofProfileCheck class >> section [

	^ '5.1.3'
]

{ #category : 'private' }
SpoofProfileCheck >> nameOf: aPart [
	"The mix of scripts is for `SpoofChunkCheck`."

	^ (SpoofName on: aPart string profile: SpoofProfile sourceCode)
		  limit: #unrestricted;
		  yourself
]

{ #category : 'checking' }
SpoofProfileCheck >> problemsIn: aCode [
	"Pharo takes the digits of all scripts in a number that starts with a digit in ASCII."

	^ aCode namesAndNumbers flatCollect: [ :part |
			  part isAscii
				  ifTrue: [ #(  ) ]
				  ifFalse: [
						  (self nameOf: part) problems collect: [ :each |
								  self
									  problem: each kind
									  in: aCode
									  from: part start + each start - 1
									  to: part start + each stop - 1
									  reason: each reason ] ] ]
]
