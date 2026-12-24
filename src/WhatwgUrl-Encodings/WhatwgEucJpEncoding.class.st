"
I am EUC-JP, for Japanese.

```
WhatwgPercentEncodeSet query encode: 'あ' using: (WhatwgEncoding named: 'euc-jp') >>> '%A4%A2'
```
"
Class {
	#name : 'WhatwgEucJpEncoding',
	#superclass : 'WhatwgIndexedEncoding',
	#category : 'WhatwgUrl-Encodings',
	#package : 'WhatwgUrl-Encodings'
}

{ #category : 'accessing' }
WhatwgEucJpEncoding class >> labelsByName [

	^ #( ( 'EUC-JP' 'cseucpkdfmtjapanese' 'euc-jp' 'x-euc-jp' ) )
]

{ #category : 'encoding' }
WhatwgEucJpEncoding >> encodeCodePoint: aCodePoint byteDo: byteBlock unmappableDo: unmappableBlock [
	"Encoding Standard, EUC-JP encoder."

	aCodePoint = 16rA5 ifTrue: [ ^ byteBlock value: 16r5C ].
	aCodePoint = 16r203E ifTrue: [ ^ byteBlock value: 16r7E ].
	(aCodePoint between: 16rFF61 and: 16rFF9F) ifTrue: [
			byteBlock value: 16r8E.
			^ byteBlock value: aCodePoint - 16rFF61 + 16rA1 ].
	super
		encodeCodePoint: (aCodePoint = 16r2212
				 ifTrue: [ 16rFF0D ]
				 ifFalse: [ aCodePoint ])
		byteDo: byteBlock
		unmappableDo: unmappableBlock
]

{ #category : 'encoding' }
WhatwgEucJpEncoding >> encodePointer: aPointer byteDo: aBlock [

	aBlock value: aPointer // 94 + 16rA1.
	aBlock value: aPointer \\ 94 + 16rA1
]

{ #category : 'private' }
WhatwgEucJpEncoding >> readIndex [

	^ WhatwgEncodingIndex named: 'jis0208'
]
