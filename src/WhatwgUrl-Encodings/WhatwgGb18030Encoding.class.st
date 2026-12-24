"
I am gb18030, for simplified Chinese. I have every code point but U+E5E5: the ones that are not in the index take four bytes.

```
WhatwgPercentEncodeSet query encode: '中' using: (WhatwgEncoding named: 'gb18030') >>> '%D6%D0'
```
"
Class {
	#name : 'WhatwgGb18030Encoding',
	#superclass : 'WhatwgIndexedEncoding',
	#category : 'WhatwgUrl-Encodings',
	#package : 'WhatwgUrl-Encodings'
}

{ #category : 'accessing' }
WhatwgGb18030Encoding class >> labelsByName [

	^ #( ( 'gb18030' 'gb18030' ) )
]

{ #category : 'encoding' }
WhatwgGb18030Encoding >> encodeCodePoint: aCodePoint byteDo: byteBlock unmappableDo: unmappableBlock [
	"Encoding Standard, gb18030 encoder. The index has U+3000 where older texts had U+E5E5, so U+E5E5 could not be read back."

	aCodePoint = 16rE5E5 ifTrue: [ ^ unmappableBlock value: aCodePoint ].
	(self privateUseBytesOf: aCodePoint) ifNotNil: [ :bytes | ^ bytes do: byteBlock ].
	(self index pointerOf: aCodePoint)
		ifNil: [ self encodeOutsideIndex: aCodePoint byteDo: byteBlock unmappableDo: unmappableBlock ]
		ifNotNil: [ :pointer | self encodePointer: pointer byteDo: byteBlock ]
]

{ #category : 'encoding' }
WhatwgGb18030Encoding >> encodeOutsideIndex: aCodePoint byteDo: byteBlock unmappableDo: unmappableBlock [

	| pointer |
	pointer := self rangesPointerOf: aCodePoint.
	byteBlock value: pointer // 12600 + 16r81.
	byteBlock value: pointer \\ 12600 // 1260 + 16r30.
	byteBlock value: pointer \\ 1260 // 10 + 16r81.
	byteBlock value: pointer \\ 10 + 16r30
]

{ #category : 'encoding' }
WhatwgGb18030Encoding >> encodePointer: aPointer byteDo: aBlock [

	| trail |
	trail := aPointer \\ 190.
	aBlock value: aPointer // 190 + 16r81.
	aBlock value: trail + (trail < 16r3F
			 ifTrue: [ 16r40 ]
			 ifFalse: [ 16r41 ])
]

{ #category : 'private' }
WhatwgGb18030Encoding >> privateUseBytesOf: aCodePoint [
	"Encoding Standard, the table of the gb18030 encoder: these code points of private use kept their bytes when the index gave them to other characters. Answer nil for the other code points."

	(aCodePoint between: 16rE78D and: 16rE864) ifFalse: [ ^ nil ].
	^ #( #( 16rE78D 16rA6 16rD9 ) #( 16rE78E 16rA6 16rDA ) #( 16rE78F 16rA6 16rDB ) #( 16rE790 16rA6 16rDC ) #( 16rE791 16rA6 16rDD )
	     #( 16rE792 16rA6 16rDE ) #( 16rE793 16rA6 16rDF ) #( 16rE794 16rA6 16rEC ) #( 16rE795 16rA6 16rED ) #( 16rE796 16rA6 16rF3 )
	     #( 16rE81E 16rFE 16r59 ) #( 16rE826 16rFE 16r61 ) #( 16rE82B 16rFE 16r66 ) #( 16rE82C 16rFE 16r67 ) #( 16rE832 16rFE 16r6D )
	     #( 16rE843 16rFE 16r7E ) #( 16rE854 16rFE 16r90 ) #( 16rE864 16rFE 16rA0 ) )
		  detect: [ :each | each first = aCodePoint ]
		  ifFound: [ :each | each allButFirst ]
		  ifNone: [ nil ]
]

{ #category : 'private' }
WhatwgGb18030Encoding >> rangesPointerOf: aCodePoint [
	"Encoding Standard, index gb18030 ranges pointer."

	| range |
	aCodePoint = 16rE7C7 ifTrue: [ ^ 7457 ].
	range := WhatwgEncodingIndex gb18030Ranges detect: [ :each | each value <= aCodePoint ].
	^ range key + aCodePoint - range value
]

{ #category : 'private' }
WhatwgGb18030Encoding >> readIndex [

	^ WhatwgEncodingIndex named: 'gb18030'
]
