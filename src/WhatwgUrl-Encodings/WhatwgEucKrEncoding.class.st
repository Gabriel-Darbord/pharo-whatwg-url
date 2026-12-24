"
I am EUC-KR, for Korean, with the additions of windows-949.

```
WhatwgPercentEncodeSet query encode: '가' using: (WhatwgEncoding named: 'euc-kr') >>> '%B0%A1'
```
"
Class {
	#name : 'WhatwgEucKrEncoding',
	#superclass : 'WhatwgIndexedEncoding',
	#category : 'WhatwgUrl-Encodings',
	#package : 'WhatwgUrl-Encodings'
}

{ #category : 'accessing' }
WhatwgEucKrEncoding class >> labelsByName [

	^ #( ( 'EUC-KR' 'cseuckr' 'csksc56011987' 'euc-kr' 'iso-ir-149' 'korean' 'ks_c_5601-1987' 'ks_c_5601-1989' 'ksc5601' 'ksc_5601' 'windows-949' ) )
]

{ #category : 'encoding' }
WhatwgEucKrEncoding >> encodePointer: aPointer byteDo: aBlock [
	"Encoding Standard, EUC-KR encoder."

	aBlock value: aPointer // 190 + 16r81.
	aBlock value: aPointer \\ 190 + 16r41
]

{ #category : 'private' }
WhatwgEucKrEncoding >> readIndex [

	^ WhatwgEncodingIndex named: 'euc-kr'
]
