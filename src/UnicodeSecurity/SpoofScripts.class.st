"
I am a set of scripts, such as Latin and Cyrillic. The codes of ISO 15924 name them: `Latn`, `Cyrl`.

```smalltalk
(SpoofScripts withCodes: #( Latn Cyrl )) longNames. ""#('Latin' 'Cyrillic')""
(SpoofScripts withCodes: #( Hira )) augmented. ""SpoofScripts(Jpan Hira)""
```

Section 5.1 of UTS #39 finds the scripts of a string with two operations. A character that several scripts use has a set with all of them, and `augmented` adds the writing systems that mix scripts, such as Jpan for the Japanese. The scripts of a string are what the sets of its characters have in common: `&`.

`SpoofScripts all` stands for every script. It is the set of a character such as a digit, which no script owns.

I never change. My mask has one bit for each script, in the order of `SpoofScripts class>>codes`, and is -1 for all scripts.
"
Class {
	#name : 'SpoofScripts',
	#superclass : 'Object',
	#instVars : [
		'mask'
	],
	#category : 'UnicodeSecurity-Data',
	#package : 'UnicodeSecurity',
	#tag : 'Data'
}

{ #category : 'instance creation' }
SpoofScripts class >> all [

	^ self mask: -1
]

{ #category : 'accessing' }
SpoofScripts class >> augmentations [
	"Each script that belongs to a writing system that mixes scripts, with these systems."

	^ #( #( Hani #( Hanb Hntl Jpan Kore ) ) #( Hira #( Jpan ) ) #( Kana #( Jpan ) ) #( Hang #( Kore ) ) #( Bopo #( Hanb ) )
	     #( Latn #( Hntl ) ) )
]

{ #category : 'generated data' }
SpoofScripts class >> codes [
	"SpoofDataGenerator writes this method."

	^ #(#Arab #Armn #Beng #Cyrl #Deva #Ethi #Geor #Grek #Gujr #Guru #Hang #Hani #Hebr #Hira #Kana #Khmr #Knda #Laoo #Latn #Mlym #Mymr #Orya #Sinh #Taml #Telu #Thaa #Thai #Tibt #Hanb #Hntl #Jpan #Kore #Adlm #Aghb #Ahom #Armi #Avst #Bali #Bamu #Bass #Batk #Berf #Bhks #Bopo #Brah #Brai #Bugi #Buhd #Cakm #Cans #Cari #Cham #Cher #Chrs #Copt #Cpmn #Cprt #Diak #Dogr #Dsrt #Dupl #Egyp #Elba #Elym #Gara #Glag #Gong #Gonm #Goth #Gran #Gukh #Hano #Hatr #Hluw #Hmng #Hmnp #Hrkt #Hung #Ital #Java #Jurc #Kali #Kawi #Khar #Khoj #Kits #Krai #Kthi #Lana #Lepc #Limb #Lina #Linb #Lisu #Lyci #Lydi #Mahj #Maka #Mand #Mani #Marc #Medf #Mend #Merc #Mero #Modi #Mong #Mroo #Mtei #Mult #Nagm #Nand #Narb #Nbat #Newa #Nkoo #Nshu #Ogam #Olck #Onao #Orkh #Osge #Osma #Ougr #Palm #Pauc #Pcun #Perm #Phag #Phli #Phlp #Phnx #Plrd #Prti #Rjng #Rohg #Runr #Samr #Sarb #Saur #Seal #Sgnw #Shaw #Shrd #Sidd #Sidt #Sind #Sogd #Sogo #Sora #Soyo #Sund #Sunu #Sylo #Syrc #Tagb #Takr #Tale #Talu #Tang #Tavt #Tayo #Tfng #Tglg #Tirh #Tnsa #Todr #Tols #Toto #Tutg #Ugar #Vaii #Vith #Wara #Wcho #Xpeo #Xsux #Yezi #Yiii #Zanb #Zzzz)
]

{ #category : 'generated data' }
SpoofScripts class >> longNames [
	"SpoofDataGenerator writes this method."

	^ #('Arabic' 'Armenian' 'Bengali' 'Cyrillic' 'Devanagari' 'Ethiopic' 'Georgian' 'Greek' 'Gujarati' 'Gurmukhi' 'Hangul' 'Han' 'Hebrew' 'Hiragana' 'Katakana' 'Khmer' 'Kannada' 'Lao' 'Latin' 'Malayalam' 'Myanmar' 'Oriya' 'Sinhala' 'Tamil' 'Telugu' 'Thaana' 'Thai' 'Tibetan' 'Hanb' 'Hntl' 'Jpan' 'Kore' 'Adlam' 'Caucasian_Albanian' 'Ahom' 'Imperial_Aramaic' 'Avestan' 'Balinese' 'Bamum' 'Bassa_Vah' 'Batak' 'Beria_Erfe' 'Bhaiksuki' 'Bopomofo' 'Brahmi' 'Braille' 'Buginese' 'Buhid' 'Chakma' 'Canadian_Aboriginal' 'Carian' 'Cham' 'Cherokee' 'Chorasmian' 'Coptic' 'Cypro_Minoan' 'Cypriot' 'Dives_Akuru' 'Dogra' 'Deseret' 'Duployan' 'Egyptian_Hieroglyphs' 'Elbasan' 'Elymaic' 'Garay' 'Glagolitic' 'Gunjala_Gondi' 'Masaram_Gondi' 'Gothic' 'Grantha' 'Gurung_Khema' 'Hanunoo' 'Hatran' 'Anatolian_Hieroglyphs' 'Pahawh_Hmong' 'Nyiakeng_Puachue_Hmong' 'Katakana_Or_Hiragana' 'Old_Hungarian' 'Old_Italic' 'Javanese' 'Jurchen' 'Kayah_Li' 'Kawi' 'Kharoshthi' 'Khojki' 'Khitan_Small_Script' 'Kirat_Rai' 'Kaithi' 'Tai_Tham' 'Lepcha' 'Limbu' 'Linear_A' 'Linear_B' 'Lisu' 'Lycian' 'Lydian' 'Mahajani' 'Makasar' 'Mandaic' 'Manichaean' 'Marchen' 'Medefaidrin' 'Mende_Kikakui' 'Meroitic_Cursive' 'Meroitic_Hieroglyphs' 'Modi' 'Mongolian' 'Mro' 'Meetei_Mayek' 'Multani' 'Nag_Mundari' 'Nandinagari' 'Old_North_Arabian' 'Nabataean' 'Newa' 'Nko' 'Nushu' 'Ogham' 'Ol_Chiki' 'Ol_Onal' 'Old_Turkic' 'Osage' 'Osmanya' 'Old_Uyghur' 'Palmyrene' 'Pau_Cin_Hau' 'Proto_Cuneiform' 'Old_Permic' 'Phags_Pa' 'Inscriptional_Pahlavi' 'Psalter_Pahlavi' 'Phoenician' 'Miao' 'Inscriptional_Parthian' 'Rejang' 'Hanifi_Rohingya' 'Runic' 'Samaritan' 'Old_South_Arabian' 'Saurashtra' 'Seal' 'SignWriting' 'Shavian' 'Sharada' 'Siddham' 'Sidetic' 'Khudawadi' 'Sogdian' 'Old_Sogdian' 'Sora_Sompeng' 'Soyombo' 'Sundanese' 'Sunuwar' 'Syloti_Nagri' 'Syriac' 'Tagbanwa' 'Takri' 'Tai_Le' 'New_Tai_Lue' 'Tangut' 'Tai_Viet' 'Tai_Yo' 'Tifinagh' 'Tagalog' 'Tirhuta' 'Tangsa' 'Todhri' 'Tolong_Siki' 'Toto' 'Tulu_Tigalari' 'Ugaritic' 'Vai' 'Vithkuqi' 'Warang_Citi' 'Wancho' 'Old_Persian' 'Cuneiform' 'Yezidi' 'Yi' 'Zanabazar_Square' 'Unknown')
]

{ #category : 'instance creation' }
SpoofScripts class >> mask: anInteger [

	^ self basicNew setMask: anInteger
]

{ #category : 'accessing' }
SpoofScripts class >> maskOf: aCode [
	"Common and Inherited are in every script."

	(#( Zyyy Zinh ) includes: aCode) ifTrue: [ ^ -1 ].
	^ 1 bitShift: (self codes indexOf: aCode ifAbsent: [ NotFound signalFor: aCode in: self codes ]) - 1
]

{ #category : 'accessing' }
SpoofScripts class >> mixedCodes [
	"The writing systems of section 5.1 of UTS #39 that mix scripts: Chinese with Bopomofo, Chinese with Latin, Japanese and Korean."

	^ #( Hanb Hntl Jpan Kore )
]

{ #category : 'instance creation' }
SpoofScripts class >> none [

	^ self mask: 0
]

{ #category : 'instance creation' }
SpoofScripts class >> recommended [
	"The scripts that people use for a language of today, from table 5 of UAX #31. Bopomofo is not one of them since Unicode 17."

	^ self withCodes: self recommendedCodes
]

{ #category : 'accessing' }
SpoofScripts class >> recommendedCodes [
	"The table also has Common and Inherited, which are not scripts here: `all` stands for them."

	^ #( Arab Armn Beng Cyrl Deva Ethi Geor Grek Gujr Guru Hang Hani Hebr Hira Kana Khmr Knda Laoo Latn Mlym Mymr Orya Sinh Taml Telu
	     Thaa Thai Tibt )
]

{ #category : 'instance creation' }
SpoofScripts class >> withCodes: someCodes [
	"The codes are those of ISO 15924, such as #Latn."

	^ self mask: (someCodes inject: 0 into: [ :mask :code | mask bitOr: (self maskOf: code) ])
]

{ #category : 'set operations' }
SpoofScripts >> & someScripts [
	"Answer the scripts that both have."

	^ self class mask: (mask bitAnd: someScripts mask)
]

{ #category : 'comparing' }
SpoofScripts >> = anObject [

	^ self class = anObject class and: [ mask = anObject mask ]
]

{ #category : 'set operations' }
SpoofScripts >> augmented [
	"Answer my scripts with the writing systems that mix one of them with others."

	self isAll ifTrue: [ ^ self ].
	^ self class augmentations inject: self into: [ :scripts :each |
			  (self includes: each first)
				  ifTrue: [ scripts | (self class withCodes: each second) ]
				  ifFalse: [ scripts ] ]
]

{ #category : 'accessing' }
SpoofScripts >> codes [
	"Answer the codes of my scripts. The code of all scripts is Zyyy, which is the one of Common."

	self isAll ifTrue: [ ^ #( Zyyy ) ].
	^ self class codes withIndexSelect: [ :code :index | (mask bitAt: index) = 1 ]
]

{ #category : 'comparing' }
SpoofScripts >> hash [

	^ mask hash
]

{ #category : 'testing' }
SpoofScripts >> includes: aCode [

	^ self intersects: (self class mask: (self class maskOf: aCode))
]

{ #category : 'testing' }
SpoofScripts >> includesAll: someScripts [

	^ (mask bitAnd: someScripts mask) = someScripts mask
]

{ #category : 'testing' }
SpoofScripts >> intersects: someScripts [

	^ (mask bitAnd: someScripts mask) ~= 0
]

{ #category : 'testing' }
SpoofScripts >> isAll [

	^ mask = -1
]

{ #category : 'testing' }
SpoofScripts >> isEmpty [

	^ mask = 0
]

{ #category : 'testing' }
SpoofScripts >> isNotEmpty [

	^ mask ~= 0
]

{ #category : 'accessing' }
SpoofScripts >> longNames [

	self isAll ifTrue: [ ^ #( 'Common' ) ].
	^ self class longNames withIndexSelect: [ :name :index | (mask bitAt: index) = 1 ]
]

{ #category : 'accessing' }
SpoofScripts >> mask [

	^ mask
]

{ #category : 'printing' }
SpoofScripts >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPut: $(;
		nextPutAll: (' ' join: self codes);
		nextPut: $)
]

{ #category : 'initialization' }
SpoofScripts >> setMask: anInteger [

	mask := anInteger
]

{ #category : 'set operations' }
SpoofScripts >> | someScripts [

	^ self class mask: (mask bitOr: someScripts mask)
]
