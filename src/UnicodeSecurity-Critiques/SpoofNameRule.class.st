"
I show the names in a method that look like another name, that mix scripts and do not show it, or that have a character that is not for names.
"
Class {
	#name : 'SpoofNameRule',
	#superclass : 'SpoofRule',
	#category : 'UnicodeSecurity-Critiques',
	#package : 'UnicodeSecurity-Critiques'
}

{ #category : 'accessing' }
SpoofNameRule class >> checkClasses [

	^ {
		  SpoofNameCheck.
		  SpoofProfileCheck.
		  SpoofChunkCheck }
]

{ #category : 'accessing' }
SpoofNameRule class >> rationale [

	^ 'Letters of two alphabets can look the same, so a name can seem to be another one. See https://www.unicode.org/reports/tr55/'
]

{ #category : 'accessing' }
SpoofNameRule class >> ruleName [

	^ 'Name looks like another one'
]
