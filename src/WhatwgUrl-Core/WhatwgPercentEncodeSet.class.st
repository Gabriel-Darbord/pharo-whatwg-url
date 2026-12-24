"
I am a percent-encode set of the URL Standard: the code points that one part of an address must write as %XX. My class side has every set of the standard, and percent-decoding.

```
WhatwgPercentEncodeSet path encode: 'a b/c' >>> 'a%20b/c'
```
```
WhatwgPercentEncodeSet component encode: 'a b/c' >>> 'a%20b%2Fc'
```
```
WhatwgPercentEncodeSet decode: 'a%20b%2Fc' >>> 'a b/c'
```

The text is written in UTF-8 first. #encode:using: takes another encoding.
"
Class {
	#name : 'WhatwgPercentEncodeSet',
	#superclass : 'WhatwgCodePointSet',
	#instVars : [
		'name',
		'encodesSpaceAsPlus'
	],
	#classVars : [
		'EncodedBytes'
	],
	#classInstVars : [
		'sets'
	],
	#category : 'WhatwgUrl-Core-Encoding',
	#package : 'WhatwgUrl-Core',
	#tag : 'Encoding'
}

{ #category : 'private' }
WhatwgPercentEncodeSet class >> at: aName ifAbsentPut: aBlock [

	^ (sets ifNil: [ sets := IdentityDictionary new ]) at: aName ifAbsentPut: [
			  aBlock value
				  name: aName;
				  yourself ]
]

{ #category : 'sets' }
WhatwgPercentEncodeSet class >> c0Control [
	"Standard, C0 control percent-encode set."

	^ self at: #c0Control ifAbsentPut: [
			  self new
				  includeFrom: 0 to: 16r1F;
				  includeFrom: 16r7F to: 16r7F;
				  includeBeyond;
				  yourself ]
]

{ #category : 'sets' }
WhatwgPercentEncodeSet class >> component [
	"Standard, component percent-encode set: it gives what encodeURIComponent() gives in JavaScript."

	^ self at: #component ifAbsentPut: [ self userinfo extendedWith: '$%&+,' ]
]

{ #category : 'decoding' }
WhatwgPercentEncodeSet class >> decode: aString [
	"Standard, percent-decode, then UTF-8 decode without BOM."

	^ WhatwgUtf8Encoding decode: (self decodeToBytes: aString)
]

{ #category : 'decoding' }
WhatwgPercentEncodeSet class >> decodeBytes: aByteArray [
	"Standard, percent-decode a byte sequence."

	| index byte high low |
	(aByteArray includes: 16r25) ifFalse: [ ^ aByteArray ].
	index := 1.
	^ ByteArray streamContents: [ :out |
			  [ index > aByteArray size ] whileFalse: [
					  byte := aByteArray at: index.
					  (byte = 16r25 and: [
							   index + 2 <= aByteArray size and: [
								   (high := self hexValueOf: (aByteArray at: index + 1)) >= 0 and: [
									   (low := self hexValueOf: (aByteArray at: index + 2)) >= 0 ] ] ]) ifTrue: [
							  byte := high * 16 + low.
							  index := index + 2 ].
					  out nextPut: byte.
					  index := index + 1 ] ]
]

{ #category : 'decoding' }
WhatwgPercentEncodeSet class >> decodeToBytes: aString [
	"Standard, percent-decode a string. A % that two hex digits do not follow stays."

	^ self decodeBytes: (WhatwgUtf8Encoding encode: (WhatwgUtf8Encoding scalarValueString: aString))
]

{ #category : 'sets' }
WhatwgPercentEncodeSet class >> formUrlencoded [
	"Standard, application/x-www-form-urlencoded percent-encode set."

	^ self at: #formUrlencoded ifAbsentPut: [
			  (self component extendedWith: '!''()~')
				  encodeSpaceAsPlus;
				  yourself ]
]

{ #category : 'sets' }
WhatwgPercentEncodeSet class >> fragment [
	"Standard, fragment percent-encode set."

	^ self at: #fragment ifAbsentPut: [ self c0Control extendedWith: ' "<>`' ]
]

{ #category : 'decoding' }
WhatwgPercentEncodeSet class >> hexValueOf: aCodePoint [
	"Answer the value of an ASCII hex digit, or -1."

	(aCodePoint between: 48 and: 57) ifTrue: [ ^ aCodePoint - 48 ].
	(aCodePoint between: 65 and: 70) ifTrue: [ ^ aCodePoint - 55 ].
	(aCodePoint between: 97 and: 102) ifTrue: [ ^ aCodePoint - 87 ].
	^ -1
]

{ #category : 'class initialization' }
WhatwgPercentEncodeSet class >> initialize [

	sets := nil.
	EncodedBytes := (0 to: 255) collect: [ :byte | '%' , (byte printStringBase: 16 length: 2 padded: true) ]
]

{ #category : 'sets' }
WhatwgPercentEncodeSet class >> path [
	"Standard, path percent-encode set."

	^ self at: #path ifAbsentPut: [ self query extendedWith: '?^`{}' ]
]

{ #category : 'sets' }
WhatwgPercentEncodeSet class >> query [
	"Standard, query percent-encode set."

	^ self at: #query ifAbsentPut: [ self c0Control extendedWith: ' "#<>' ]
]

{ #category : 'sets' }
WhatwgPercentEncodeSet class >> specialQuery [
	"Standard, special-query percent-encode set."

	^ self at: #specialQuery ifAbsentPut: [ self query extendedWith: '''' ]
]

{ #category : 'sets' }
WhatwgPercentEncodeSet class >> userinfo [
	"Standard, userinfo percent-encode set."

	^ self at: #userinfo ifAbsentPut: [ self path extendedWith: '/:;=@[\]|' ]
]

{ #category : 'encoding' }
WhatwgPercentEncodeSet >> encode: aString [
	"Standard, UTF-8 percent-encode."

	| string |
	string := WhatwgUtf8Encoding scalarValueString: aString.
	^ self encode: string from: 1 to: string size
]

{ #category : 'encoding' }
WhatwgPercentEncodeSet >> encode: aString from: start to: stop [
	"Standard, UTF-8 percent-encode, for a part of aString, which has no surrogate. Answer a ByteString. The part is copied first, so that the search ends with it: a path of many segments would take a time that grows with its square."

	| part first |
	part := aString copyFrom: start to: stop.
	first := self indexIn: part from: 1.
	first > part size ifTrue: [ ^ part asOctetString ].
	^ String streamContents: [ :out |
			  out next: first - 1 putAll: part startingAt: 1.
			  first to: part size do: [ :index | self encodeCodePoint: (part at: index) asInteger on: out ] ]
]

{ #category : 'encoding' }
WhatwgPercentEncodeSet >> encode: aString using: anEncoding [
	"Standard, percent-encode after encoding: a code point that anEncoding does not have becomes a reference such as &#8253; whose punctuation is encoded."

	anEncoding outputEncoding isUtf8 ifTrue: [ ^ self encode: aString ].
	^ String streamContents: [ :out |
			  anEncoding
				  encode: (WhatwgUtf8Encoding scalarValueString: aString)
				  byteDo: [ :byte | self encodeByte: byte on: out ]
				  unmappableDo: [ :codePoint |
						  out
							  nextPutAll: '%26%23';
							  print: codePoint;
							  nextPutAll: '%3B' ] ]
]

{ #category : 'encoding' }
WhatwgPercentEncodeSet >> encodeByte: aByte on: aStream [

	(map at: aByte + 1) = 0 ifTrue: [ ^ aStream nextPut: (Character value: aByte) ].
	aStream nextPutAll: ((aByte = 16r20 and: [ encodesSpaceAsPlus ])
			 ifTrue: [ '+' ]
			 ifFalse: [ EncodedBytes at: aByte + 1 ])
]

{ #category : 'encoding' }
WhatwgPercentEncodeSet >> encodeCodePoint: aCodePoint on: aStream [

	aCodePoint < 16r80 ifTrue: [ ^ self encodeByte: aCodePoint on: aStream ].
	WhatwgUtf8Encoding bytesOf: aCodePoint do: [ :byte | aStream nextPutAll: (EncodedBytes at: byte + 1) ]
]

{ #category : 'initialization' }
WhatwgPercentEncodeSet >> encodeSpaceAsPlus [

	encodesSpaceAsPlus := true
]

{ #category : 'copying' }
WhatwgPercentEncodeSet >> extendedWith: aString [
	"Answer a set with the characters of aString too."

	^ self copy
		  includeAll: aString;
		  yourself
]

{ #category : 'initialization' }
WhatwgPercentEncodeSet >> initialize [

	super initialize.
	encodesSpaceAsPlus := false
]

{ #category : 'accessing' }
WhatwgPercentEncodeSet >> name [

	^ name
]

{ #category : 'accessing' }
WhatwgPercentEncodeSet >> name: aString [

	name := aString
]

{ #category : 'printing' }
WhatwgPercentEncodeSet >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		print: name
]
