"
I am Big5, for traditional Chinese.

```
WhatwgPercentEncodeSet query encode: '中' using: (WhatwgEncoding named: 'big5') >>> '%A4%A4'
```
"
Class {
	#name : 'WhatwgBig5Encoding',
	#superclass : 'WhatwgIndexedEncoding',
	#category : 'WhatwgUrl-Encodings',
	#package : 'WhatwgUrl-Encodings'
}

{ #category : 'accessing' }
WhatwgBig5Encoding class >> labelsByName [

	^ #( ( 'Big5' 'big5' 'big5-hkscs' 'cn-big5' 'csbig5' 'x-x-big5' ) )
]

{ #category : 'encoding' }
WhatwgBig5Encoding >> encodePointer: aPointer byteDo: aBlock [
	"Encoding Standard, Big5 encoder."

	| trail |
	trail := aPointer \\ 157.
	aBlock value: aPointer // 157 + 16r81.
	aBlock value: trail + (trail < 16r3F
			 ifTrue: [ 16r40 ]
			 ifFalse: [ 16r62 ])
]

{ #category : 'private' }
WhatwgBig5Encoding >> readIndex [
	"Encoding Standard, index Big5 pointer: do not write the characters of Hong Kong, which come before the lead byte 0xA1, and take the last pointer for six code points."

	^ ((WhatwgEncodingIndex named: 'big5') withoutPointersFrom: 0 to: (16rA1 - 16r81) * 157 - 1)
		  preferLastPointerOf: #( 16r2550 16r255E 16r2561 16r256A 16r5341 16r5345 );
		  yourself
]
