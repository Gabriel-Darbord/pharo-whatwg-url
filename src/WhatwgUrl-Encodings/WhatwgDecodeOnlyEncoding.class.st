"
I am an encoding that the standard reads and never writes: replacement, UTF-16BE or UTF-16LE. UTF-8 writes in my place.

```
(WhatwgEncoding named: 'utf-16') outputEncoding name >>> 'UTF-8'
```
"
Class {
	#name : 'WhatwgDecodeOnlyEncoding',
	#superclass : 'WhatwgLegacyEncoding',
	#category : 'WhatwgUrl-Encodings',
	#package : 'WhatwgUrl-Encodings'
}

{ #category : 'accessing' }
WhatwgDecodeOnlyEncoding class >> labelsByName [

	^ #(
		( 'replacement' 'csiso2022kr' 'hz-gb-2312' 'iso-2022-cn' 'iso-2022-cn-ext' 'iso-2022-kr' 'replacement' )
		( 'UTF-16BE' 'unicodefffe' 'utf-16be' )
		( 'UTF-16LE' 'csunicode' 'iso-10646-ucs-2' 'ucs-2' 'unicode' 'unicodefeff' 'utf-16' 'utf-16le' ) )
]

{ #category : 'encoding' }
WhatwgDecodeOnlyEncoding >> encode: aString byteDo: byteBlock unmappableDo: unmappableBlock [
	"UTF-8 writes in my place."

	self outputEncoding encode: aString byteDo: byteBlock unmappableDo: unmappableBlock
]

{ #category : 'accessing' }
WhatwgDecodeOnlyEncoding >> outputEncoding [
	"Encoding Standard, get an output encoding."

	^ WhatwgUtf8Encoding default
]
