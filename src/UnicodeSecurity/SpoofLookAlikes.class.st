"
I find out which strings could look like a string, among all the strings that Unicode can write. Sections 4.1 and 4.2 of UTS #39 ask this.

```smalltalk
| lookAlikes |
lookAlikes := SpoofLookAlikes safe: 'circle'.
lookAlikes hasWholeScript. ""true""
(lookAlikes scripts includes: #Cyrl). ""true""
(lookAlikes exampleIn: #Cyrl) size. ""6""
((SpoofLookAlikes safe: 'fly') scripts includes: #Cyrl). ""false""
```

There are too many such strings to write them all. I go through the skeleton from its beginning, and for each place I keep the sets of scripts that a string up to there can have, with one example of each set. There are few sets, so I am fast.

`safe:` makes me take only the characters of the General Security Profile, as section 5.1.2 of UTS #55 asks. `of:` takes all characters, and then nearly every string has look-alikes: mathematical letters and old scripts give them.

I leave two things out:

- characters that are not drawn. With them every string would have a look-alike that mixes scripts;
- the order of Hebrew and Arabic. My examples have their characters in the order in which they are shown from left to right.
"
Class {
	#name : 'SpoofLookAlikes',
	#superclass : 'Object',
	#instVars : [
		'string',
		'characters',
		'onlyAllowed',
		'found'
	],
	#category : 'UnicodeSecurity-Look-alikes',
	#package : 'UnicodeSecurity',
	#tag : 'Look-alikes'
}

{ #category : 'instance creation' }
SpoofLookAlikes class >> of: aString [

	^ self of: aString characters: SpoofCharacters current
]

{ #category : 'instance creation' }
SpoofLookAlikes class >> of: aString characters: someCharacters [

	^ self new setString: aString characters: someCharacters onlyAllowed: false
]

{ #category : 'instance creation' }
SpoofLookAlikes class >> safe: aString [
	"The look-alikes have only characters of the General Security Profile."

	^ self safe: aString characters: SpoofCharacters current
]

{ #category : 'instance creation' }
SpoofLookAlikes class >> safe: aString characters: someCharacters [

	^ self new setString: aString characters: someCharacters onlyAllowed: true
]

{ #category : 'accessing' }
SpoofLookAlikes >> exampleIn: aCode [
	"Answer a string in this script that looks like the string, or nil when there is none."

	self found keysAndValuesDo: [ :scripts :example | (scripts isAll not and: [ scripts includes: aCode ]) ifTrue: [ ^ example ] ].
	^ nil
]

{ #category : 'accessing' }
SpoofLookAlikes >> exampleWithin: someScripts [
	"Answer a string that looks like the string and has no script but these, or nil. A string that only has characters of all scripts, such as digits, does not count."

	self found keysAndValuesDo: [ :scripts :example |
		(scripts isNotEmpty and: [ scripts isAll not and: [ someScripts includesAll: scripts ] ]) ifTrue: [ ^ example ] ].
	^ nil
]

{ #category : 'private' }
SpoofLookAlikes >> extend: aStep with: aPiece into: anotherStep [

	aStep keysAndValuesDo: [ :scripts :example |
		anotherStep at: scripts & aPiece scripts ifAbsentPut: [ example copyWith: aPiece codePoint asCharacter ] ]
]

{ #category : 'accessing' }
SpoofLookAlikes >> found [
	"Answer the resolved script sets that the look-alikes can have, each with an example. The empty set is the one of the look-alikes that mix scripts."

	^ found ifNil: [ found := self search ]
]

{ #category : 'testing' }
SpoofLookAlikes >> hasMixedScript [
	"Section 4.2: answer whether a string that has no script in common with mine looks like the string."

	| own |
	own := self resolvedScripts.
	^ self found keys anySatisfy: [ :each | (each intersects: own) not ]
]

{ #category : 'testing' }
SpoofLookAlikes >> hasWholeScript [
	"Section 4.1: answer whether a string in one script, which is not a script of mine, looks like the string."

	| own |
	own := self resolvedScripts.
	^ self found keys anySatisfy: [ :each | each isNotEmpty and: [ (each intersects: own) not ] ]
]

{ #category : 'accessing' }
SpoofLookAlikes >> resolvedScripts [
	"Answer the scripts of the string itself."

	^ characters resolvedScriptsOf: string
]

{ #category : 'accessing' }
SpoofLookAlikes >> scripts [
	"Answer all the scripts in which the string has a look-alike: the last algorithm of section 4.1."

	^ self found keys inject: SpoofScripts none into: [ :sum :each |
			  each isAll
				  ifTrue: [ sum ]
				  ifFalse: [ sum | each ] ]
]

{ #category : 'private' }
SpoofLookAlikes >> search [

	| skeleton steps |
	skeleton := (SpoofSkeletonBuilder level: 0 characters: characters) skeletonOf: string.
	skeleton := skeleton asArray collect: [ :each | each asInteger ].
	steps := (0 to: skeleton size) collect: [ :each | OrderedDictionary new ].
	steps first at: SpoofScripts all put: ''.
	1 to: skeleton size do: [ :index |
			| step |
			step := steps at: index.
			step ifNotEmpty: [
					(characters pieces at: index in: skeleton) do: [ :piece |
						(onlyAllowed not or: [ piece isAllowed ]) ifTrue: [ self extend: step with: piece into: (steps at: index + piece size) ] ] ] ].
	^ steps last
]

{ #category : 'initialization' }
SpoofLookAlikes >> setString: aString characters: someCharacters onlyAllowed: aBoolean [

	string := aString.
	characters := someCharacters.
	onlyAllowed := aBoolean
]
