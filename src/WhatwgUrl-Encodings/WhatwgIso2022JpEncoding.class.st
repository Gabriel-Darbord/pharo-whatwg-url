"
I am ISO-2022-JP, for Japanese. The same byte has several meanings here: an escape sequence says which set of characters comes next, so I remember the last one while I write a string.

```
WhatwgPercentEncodeSet query encode: '¥' using: (WhatwgEncoding named: 'iso-2022-jp') >>> '%1B(J\%1B(B'
```
"
Class {
	#name : 'WhatwgIso2022JpEncoding',
	#superclass : 'WhatwgIndexedEncoding',
	#category : 'WhatwgUrl-Encodings',
	#package : 'WhatwgUrl-Encodings'
}

{ #category : 'accessing' }
WhatwgIso2022JpEncoding class >> labelsByName [

	^ #( ( 'ISO-2022-JP' 'csiso2022jp' 'iso-2022-jp' ) )
]

{ #category : 'accessing' }
WhatwgIso2022JpEncoding >> asciiEscape [

	^ #[ 16r1B 16r28 16r42 ]
]

{ #category : 'encoding' }
WhatwgIso2022JpEncoding >> encode: aString byteDo: byteBlock unmappableDo: unmappableBlock [
	"Encoding Standard, ISO-2022-JP encoder. The state is the escape sequence of the set of characters that the bytes are in."

	| state |
	state := self asciiEscape.
	aString do: [ :each |
			| codePoint pointer needed |
			codePoint := self normalized: each asInteger.
			pointer := codePoint < 16r80 ifFalse: [ self index pointerOf: codePoint ].
			needed := self escapeFor: codePoint pointer: pointer in: state.
			needed = state ifFalse: [
					needed do: byteBlock.
					state := needed ].
			pointer
				ifNil: [ self encodeCodePoint: codePoint byteDo: byteBlock unmappableDo: unmappableBlock ]
				ifNotNil: [ self encodePointer: pointer byteDo: byteBlock ] ].
	state = self asciiEscape ifFalse: [ self asciiEscape do: byteBlock ]
]

{ #category : 'encoding' }
WhatwgIso2022JpEncoding >> encodeCodePoint: aCodePoint byteDo: byteBlock unmappableDo: unmappableBlock [
	"Write a code point that takes one byte. The bytes of an escape sequence would change the meaning of the text after them, so they are refused, under the name U+FFFD."

	aCodePoint = 16rA5 ifTrue: [ ^ byteBlock value: 16r5C ].
	aCodePoint = 16r203E ifTrue: [ ^ byteBlock value: 16r7E ].
	(#( 16rE 16rF 16r1B ) includes: aCodePoint) ifTrue: [ ^ unmappableBlock value: 16rFFFD ].
	(aCodePoint < 16r80
		 ifTrue: [ byteBlock ]
		 ifFalse: [ unmappableBlock ]) value: aCodePoint
]

{ #category : 'encoding' }
WhatwgIso2022JpEncoding >> encodePointer: aPointer byteDo: aBlock [

	aBlock value: aPointer // 94 + 16r21.
	aBlock value: aPointer \\ 94 + 16r21
]

{ #category : 'private' }
WhatwgIso2022JpEncoding >> escapeFor: aCodePoint pointer: aPointer in: state [
	"Answer the state that aCodePoint needs. The set Roman is ASCII but for two characters, so a text stays in it as long as it can. A character that cannot be written leaves the set of two bytes only."

	aPointer ifNotNil: [ ^ self jis0208Escape ].
	(aCodePoint = 16rA5 or: [ aCodePoint = 16r203E ]) ifTrue: [ ^ self romanEscape ].
	^ (state = self romanEscape and: [ aCodePoint ~= 16r5C and: [ aCodePoint ~= 16r7E ] ])
		  ifTrue: [ state ]
		  ifFalse: [ self asciiEscape ]
]

{ #category : 'accessing' }
WhatwgIso2022JpEncoding >> jis0208Escape [

	^ #[ 16r1B 16r24 16r42 ]
]

{ #category : 'private' }
WhatwgIso2022JpEncoding >> normalized: aCodePoint [
	"The standard writes the minus sign as a wide hyphen, and the narrow katakana as the wide ones."

	aCodePoint = 16r2212 ifTrue: [ ^ 16rFF0D ].
	^ (aCodePoint between: 16rFF61 and: 16rFF9F)
		  ifTrue: [ (WhatwgEncodingIndex named: 'iso-2022-jp-katakana') codePointAt: aCodePoint - 16rFF61 ]
		  ifFalse: [ aCodePoint ]
]

{ #category : 'private' }
WhatwgIso2022JpEncoding >> readIndex [

	^ WhatwgEncodingIndex named: 'jis0208'
]

{ #category : 'accessing' }
WhatwgIso2022JpEncoding >> romanEscape [

	^ #[ 16r1B 16r28 16r4A ]
]
