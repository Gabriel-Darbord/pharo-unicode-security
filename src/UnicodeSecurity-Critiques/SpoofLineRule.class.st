"
I show the places in a method where a line or a comment seems to end, and does not.
"
Class {
	#name : 'SpoofLineRule',
	#superclass : 'SpoofRule',
	#category : 'UnicodeSecurity-Critiques',
	#package : 'UnicodeSecurity-Critiques'
}

{ #category : 'accessing' }
SpoofLineRule class >> checkClasses [

	^ {
		  SpoofLineEndCheck.
		  SpoofCommentEndCheck }
]

{ #category : 'accessing' }
SpoofLineRule class >> rationale [

	^ 'Some editors end a line at a character that Pharo does not take for the end of a line, and some characters look like the double quote that ends a comment. A reader can then take a comment for code. See https://www.unicode.org/reports/tr55/'
]

{ #category : 'accessing' }
SpoofLineRule class >> ruleName [

	^ 'Line or comment does not end where it seems to'
]
