"
I am a character that can stand for a part of a skeleton. My target is this part: the code points of my prototype. `SpoofLookAlikes` builds strings from me.

My scripts are the augmented ones. I am allowed when a name in the General Security Profile can have my character, alone or as a part of a composed character.
"
Class {
	#name : 'SpoofPiece',
	#superclass : 'Object',
	#instVars : [
		'codePoint',
		'target',
		'scripts',
		'isAllowed'
	],
	#category : 'UnicodeSecurity-Look-alikes',
	#package : 'UnicodeSecurity',
	#tag : 'Look-alikes'
}

{ #category : 'instance creation' }
SpoofPiece class >> codePoint: aCodePoint target: someCodePoints scripts: someScripts isAllowed: aBoolean [

	^ self new
		  setCodePoint: aCodePoint
		  target: someCodePoints
		  scripts: someScripts
		  isAllowed: aBoolean
]

{ #category : 'testing' }
SpoofPiece >> canReplace: aPiece [

	^ target = aPiece target and: [ isAllowed = aPiece isAllowed and: [ scripts = aPiece scripts ] ]
]

{ #category : 'accessing' }
SpoofPiece >> codePoint [

	^ codePoint
]

{ #category : 'testing' }
SpoofPiece >> isAllowed [

	^ isAllowed
]

{ #category : 'testing' }
SpoofPiece >> isAt: index in: someCodePoints [

	index + target size - 1 > someCodePoints size ifTrue: [ ^ false ].
	target withIndexDo: [ :each :offset | each = (someCodePoints at: index + offset - 1) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'accessing' }
SpoofPiece >> scripts [

	^ scripts
]

{ #category : 'initialization' }
SpoofPiece >> setCodePoint: aCodePoint target: someCodePoints scripts: someScripts isAllowed: aBoolean [

	codePoint := aCodePoint.
	target := someCodePoints.
	scripts := someScripts.
	isAllowed := aBoolean
]

{ #category : 'accessing' }
SpoofPiece >> size [
	"Answer how many code points of the skeleton I stand for."

	^ target size
]

{ #category : 'accessing' }
SpoofPiece >> target [

	^ target
]
