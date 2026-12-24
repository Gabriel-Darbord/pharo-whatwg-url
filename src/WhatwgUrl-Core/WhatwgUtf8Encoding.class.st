"
I am UTF-8. My class side decodes too, and never fails: as the Encoding Standard says, bytes that are no UTF-8 become U+FFFD, and a byte order mark stays.

```
WhatwgUtf8Encoding decode: #[ 195 169 ] >>> 'é'
```

#scalarValueString: gives the string that the standard works on: without surrogates.
"
Class {
	#name : 'WhatwgUtf8Encoding',
	#superclass : 'WhatwgEncoding',
	#classInstVars : [
		'default'
	],
	#category : 'WhatwgUrl-Core-Encoding',
	#package : 'WhatwgUrl-Core',
	#tag : 'Encoding'
}

{ #category : 'encoding' }
WhatwgUtf8Encoding class >> bytesOf: aCodePoint do: aBlock [
	"Encoding Standard, UTF-8 encoder: evaluate aBlock with each byte of aCodePoint."

	aCodePoint < 16r80 ifTrue: [ ^ aBlock value: aCodePoint ].
	aCodePoint < 16r800
		ifTrue: [ aBlock value: 16rC0 + (aCodePoint bitShift: -6) ]
		ifFalse: [
				aCodePoint < 16r10000
					ifTrue: [ aBlock value: 16rE0 + (aCodePoint bitShift: -12) ]
					ifFalse: [
							aBlock value: 16rF0 + (aCodePoint bitShift: -18).
							aBlock value: 16r80 + ((aCodePoint bitShift: -12) bitAnd: 16r3F) ].
				aBlock value: 16r80 + ((aCodePoint bitShift: -6) bitAnd: 16r3F) ].
	aBlock value: 16r80 + (aCodePoint bitAnd: 16r3F)
]

{ #category : 'decoding' }
WhatwgUtf8Encoding class >> decode: aByteArray [
	"Encoding Standard, UTF-8 decode without BOM: a sequence that is wrong becomes U+FFFD, and a byte order mark is a character like the others."

	| index |
	(aByteArray allSatisfy: [ :each | each < 16r80 ]) ifTrue: [ ^ aByteArray asString ].
	index := 1.
	^ String streamContents: [ :out | [ index > aByteArray size ] whileFalse: [ index := self decode: aByteArray at: index on: out ] ]
]

{ #category : 'decoding' }
WhatwgUtf8Encoding class >> decode: aByteArray at: start on: aStream [
	"Encoding Standard, UTF-8 decoder: write the code point that begins at start, or U+FFFD, and answer the index after what was read. A byte that cannot continue the sequence is not read."

	| byte codePoint needed lower upper index |
	byte := aByteArray at: start.
	byte < 16r80 ifTrue: [
			aStream nextPut: (Character value: byte).
			^ start + 1 ].
	(byte between: 16rC2 and: 16rF4) ifFalse: [
			aStream nextPut: self replacementCharacter.
			^ start + 1 ].
	byte < 16rE0
		ifTrue: [
				needed := 1.
				codePoint := byte bitAnd: 16r1F ]
		ifFalse: [
				byte < 16rF0
					ifTrue: [
							needed := 2.
							codePoint := byte bitAnd: 16rF ]
					ifFalse: [
							needed := 3.
							codePoint := byte bitAnd: 16r7 ] ].
	lower := byte = 16rE0
		         ifTrue: [ 16rA0 ]
		         ifFalse: [
				         byte = 16rF0
					         ifTrue: [ 16r90 ]
					         ifFalse: [ 16r80 ] ].
	upper := byte = 16rED
		         ifTrue: [ 16r9F ]
		         ifFalse: [
				         byte = 16rF4
					         ifTrue: [ 16r8F ]
					         ifFalse: [ 16rBF ] ].
	index := start + 1.
	[ needed > 0 ] whileTrue: [
			byte := aByteArray at: index ifAbsent: [ 0 ].
			(byte between: lower and: upper) ifFalse: [
					aStream nextPut: self replacementCharacter.
					^ index ].
			lower := 16r80.
			upper := 16rBF.
			codePoint := (codePoint bitShift: 6) + (byte bitAnd: 16r3F).
			index := index + 1.
			needed := needed - 1 ].
	aStream nextPut: (Character value: codePoint).
	^ index
]

{ #category : 'accessing' }
WhatwgUtf8Encoding class >> default [

	^ default ifNil: [ default := self new ]
]

{ #category : 'encoding' }
WhatwgUtf8Encoding class >> encode: aString [
	"Answer the bytes of aString, which has no surrogate."

	aString isAsciiString ifTrue: [ ^ aString asByteArray ].
	^ ByteArray streamContents: [ :bytes | aString do: [ :each | self bytesOf: each asInteger do: [ :byte | bytes nextPut: byte ] ] ]
]

{ #category : 'accessing' }
WhatwgUtf8Encoding class >> instanceForLabel: aLabel [

	^ (#( 'unicode-1-1-utf-8' 'unicode11utf8' 'unicode20utf8' 'utf-8' 'utf8' 'x-unicode20utf8' ) includes: aLabel) ifTrue: [
		  self default ]
]

{ #category : 'accessing' }
WhatwgUtf8Encoding class >> replacementCharacter [

	^ Character value: 16rFFFD
]

{ #category : 'converting' }
WhatwgUtf8Encoding class >> scalarValueOf: aString at: index on: aStream [
	"Write the scalar value at index and answer the index after it."

	| codePoint next |
	codePoint := (aString at: index) asInteger.
	(codePoint between: 16rD800 and: 16rDFFF) ifFalse: [
			aStream nextPut: (codePoint > 16r10FFFF
					 ifTrue: [ self replacementCharacter ]
					 ifFalse: [ aString at: index ]).
			^ index + 1 ].
	next := (aString at: index + 1 ifAbsent: [ Character null ]) asInteger.
	(codePoint < 16rDC00 and: [ next between: 16rDC00 and: 16rDFFF ]) ifFalse: [
			aStream nextPut: self replacementCharacter.
			^ index + 1 ].
	aStream nextPut: (Character value: 16r10000 + (codePoint - 16rD800 bitShift: 10) + (next - 16rDC00)).
	^ index + 2
]

{ #category : 'converting' }
WhatwgUtf8Encoding class >> scalarValueString: aString [
	"Web IDL, conversion to USVString: answer aString with the two halves of a surrogate pair as one code point, and U+FFFD in place of a surrogate that is alone. A Pharo string can also hold values above U+10FFFF, which are no code points: they become U+FFFD too."

	| index |
	aString isByteString ifTrue: [ ^ aString asString ].
	(aString anySatisfy: [ :each | each asInteger > 16r10FFFF or: [ each asInteger between: 16rD800 and: 16rDFFF ] ]) ifFalse: [
		^ aString asString asOctetString ].
	index := 1.
	^ String streamContents: [ :out |
		  [ index > aString size ] whileFalse: [ index := self scalarValueOf: aString at: index on: out ] ]
]

{ #category : 'encoding' }
WhatwgUtf8Encoding >> encode: aString byteDo: byteBlock unmappableDo: unmappableBlock [

	aString do: [ :each | self class bytesOf: each asInteger do: byteBlock ]
]

{ #category : 'testing' }
WhatwgUtf8Encoding >> isUtf8 [

	^ true
]

{ #category : 'accessing' }
WhatwgUtf8Encoding >> name [

	^ 'UTF-8'
]
