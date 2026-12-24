"
I show the strings and the characters in a method that have an invisible character, that look like another one, or that have a word that mixes scripts and does not show it.
"
Class {
	#name : 'SpoofLiteralRule',
	#superclass : 'SpoofRule',
	#category : 'UnicodeSecurity-Critiques',
	#package : 'UnicodeSecurity-Critiques'
}

{ #category : 'accessing' }
SpoofLiteralRule class >> checkClasses [

	^ {
		  SpoofInvisibleCheck.
		  SpoofLiteralCheck.
		  SpoofTextCheck }
]

{ #category : 'accessing' }
SpoofLiteralRule class >> rationale [

	^ 'An invisible character, or a letter of another alphabet, makes two strings different that look the same. Write such a character with its code point, so that a reader sees it.'
]

{ #category : 'accessing' }
SpoofLiteralRule class >> ruleName [

	^ 'String or character is not what it seems'
]
