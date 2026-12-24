"
I am the origin of a source that comes from a file: the path of the file, and the line where the source starts.
"
Class {
	#name : 'SpoofFilePlace',
	#superclass : 'Object',
	#instVars : [
		'path',
		'line'
	],
	#category : 'UnicodeSecurity-Code-Reports',
	#package : 'UnicodeSecurity-Code',
	#tag : 'Reports'
}

{ #category : 'instance creation' }
SpoofFilePlace class >> path: aString line: aNumber [

	^ self new setPath: aString line: aNumber
]

{ #category : 'accessing' }
SpoofFilePlace >> line [

	^ line
]

{ #category : 'accessing' }
SpoofFilePlace >> path [

	^ path
]

{ #category : 'printing' }
SpoofFilePlace >> printOn: aStream [

	aStream
		nextPutAll: path;
		nextPut: $:;
		print: line
]

{ #category : 'initialization' }
SpoofFilePlace >> setPath: aString line: aNumber [

	path := aString.
	line := aNumber
]
