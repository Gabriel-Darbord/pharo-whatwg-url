"
I am x-user-defined: the bytes from 128 are the private code points from U+F780.
"
Class {
	#name : 'WhatwgUserDefinedEncoding',
	#superclass : 'WhatwgLegacyEncoding',
	#category : 'WhatwgUrl-Encodings',
	#package : 'WhatwgUrl-Encodings'
}

{ #category : 'accessing' }
WhatwgUserDefinedEncoding class >> labelsByName [

	^ #( ( 'x-user-defined' 'x-user-defined' ) )
]

{ #category : 'encoding' }
WhatwgUserDefinedEncoding >> encodeCodePoint: aCodePoint byteDo: byteBlock unmappableDo: unmappableBlock [
	"Encoding Standard, x-user-defined encoder."

	(aCodePoint between: 16rF780 and: 16rF7FF)
		ifTrue: [ byteBlock value: aCodePoint - 16rF780 + 16r80 ]
		ifFalse: [ unmappableBlock value: aCodePoint ]
]
