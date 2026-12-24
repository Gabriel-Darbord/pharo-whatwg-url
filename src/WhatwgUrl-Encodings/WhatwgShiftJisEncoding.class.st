"
I am Shift_JIS, for Japanese.

```
WhatwgPercentEncodeSet query encode: 'あ' using: (WhatwgEncoding named: 'shift_jis') >>> '%82%A0'
```
"
Class {
	#name : 'WhatwgShiftJisEncoding',
	#superclass : 'WhatwgIndexedEncoding',
	#category : 'WhatwgUrl-Encodings',
	#package : 'WhatwgUrl-Encodings'
}

{ #category : 'accessing' }
WhatwgShiftJisEncoding class >> labelsByName [

	^ #( ( 'Shift_JIS' 'csshiftjis' 'ms932' 'ms_kanji' 'shift-jis' 'shift_jis' 'sjis' 'windows-31j' 'x-sjis' ) )
]

{ #category : 'encoding' }
WhatwgShiftJisEncoding >> encodeCodePoint: aCodePoint byteDo: byteBlock unmappableDo: unmappableBlock [
	"Encoding Standard, Shift_JIS encoder."

	aCodePoint = 16r80 ifTrue: [ ^ byteBlock value: 16r80 ].
	aCodePoint = 16rA5 ifTrue: [ ^ byteBlock value: 16r5C ].
	aCodePoint = 16r203E ifTrue: [ ^ byteBlock value: 16r7E ].
	(aCodePoint between: 16rFF61 and: 16rFF9F) ifTrue: [ ^ byteBlock value: aCodePoint - 16rFF61 + 16rA1 ].
	super
		encodeCodePoint: (aCodePoint = 16r2212
				 ifTrue: [ 16rFF0D ]
				 ifFalse: [ aCodePoint ])
		byteDo: byteBlock
		unmappableDo: unmappableBlock
]

{ #category : 'encoding' }
WhatwgShiftJisEncoding >> encodePointer: aPointer byteDo: aBlock [

	| lead trail |
	lead := aPointer // 188.
	trail := aPointer \\ 188.
	aBlock value: lead + (lead < 16r1F
			 ifTrue: [ 16r81 ]
			 ifFalse: [ 16rC1 ]).
	aBlock value: trail + (trail < 16r3F
			 ifTrue: [ 16r40 ]
			 ifFalse: [ 16r41 ])
]

{ #category : 'private' }
WhatwgShiftJisEncoding >> readIndex [
	"Encoding Standard, index Shift_JIS pointer: these pointers are a second copy of other characters."

	^ (WhatwgEncodingIndex named: 'jis0208') withoutPointersFrom: 8272 to: 8835
]
