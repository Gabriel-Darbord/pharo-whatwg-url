"
I am GBK. The standard writes me as gb18030 without its forms of four bytes, and with one byte for the euro sign.

```
WhatwgPercentEncodeSet query encode: '中' using: (WhatwgEncoding named: 'gbk') >>> '%D6%D0'
```
"
Class {
	#name : 'WhatwgGbkEncoding',
	#superclass : 'WhatwgGb18030Encoding',
	#category : 'WhatwgUrl-Encodings',
	#package : 'WhatwgUrl-Encodings'
}

{ #category : 'accessing' }
WhatwgGbkEncoding class >> labelsByName [

	^ #( ( 'GBK' 'chinese' 'csgb2312' 'csiso58gb231280' 'gb2312' 'gb_2312' 'gb_2312-80' 'gbk' 'iso-ir-58' 'x-gbk' ) )
]

{ #category : 'encoding' }
WhatwgGbkEncoding >> encodeCodePoint: aCodePoint byteDo: byteBlock unmappableDo: unmappableBlock [

	aCodePoint = 16r20AC ifTrue: [ ^ byteBlock value: 16r80 ].
	super encodeCodePoint: aCodePoint byteDo: byteBlock unmappableDo: unmappableBlock
]

{ #category : 'encoding' }
WhatwgGbkEncoding >> encodeOutsideIndex: aCodePoint byteDo: byteBlock unmappableDo: unmappableBlock [

	unmappableBlock value: aCodePoint
]
