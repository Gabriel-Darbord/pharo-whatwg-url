"
I read and write the form in which generated methods have their tables: integers with a variable length, compressed with zlib, in Base64.

```
WhatwgCompactData integersFrom: (WhatwgCompactData bytesOf: #( 0 5 -300 )) >>> #( 0 5 -300 )
```

#textFrom: gives the string that a method can have, and #bytesFrom: reads it.
"
Class {
	#name : 'WhatwgCompactData',
	#superclass : 'Object',
	#category : 'WhatwgUrl-Core-Encoding',
	#package : 'WhatwgUrl-Core',
	#tag : 'Encoding'
}

{ #category : 'reading' }
WhatwgCompactData class >> bytesFrom: aString [

	^ (ZLibReadStream on: aString base64Decoded) upToEnd asByteArray
]

{ #category : 'writing' }
WhatwgCompactData class >> bytesOf: integers [

	^ ByteArray streamContents: [ :out | integers do: [ :each | self writeSignedInteger: each on: out ] ]
]

{ #category : 'reading' }
WhatwgCompactData class >> integersFrom: aByteArray [
	"The opposite of #bytesOf:."

	| bytes |
	bytes := aByteArray readStream.
	^ Array streamContents: [ :out | [ bytes atEnd ] whileFalse: [ out nextPut: (self readSignedIntegerFrom: bytes) ] ]
]

{ #category : 'reading' }
WhatwgCompactData class >> readIntegerFrom: aStream [
	"Seven bits in each byte, the low ones first. The high bit says that another byte follows."

	| result shift byte |
	result := shift := 0.
	[
		byte := aStream next.
		result := result + ((byte bitAnd: 127) bitShift: shift).
		shift := shift + 7.
		byte > 127 ] whileTrue.
	^ result
]

{ #category : 'reading' }
WhatwgCompactData class >> readSignedIntegerFrom: aStream [
	"The low bit is the sign."

	| integer |
	integer := self readIntegerFrom: aStream.
	^ integer even
		  ifTrue: [ integer bitShift: -1 ]
		  ifFalse: [ (integer bitShift: -1) negated ]
]

{ #category : 'writing' }
WhatwgCompactData class >> textFrom: aByteArray [
	"Answer a string of short lines, which #bytesFrom: reads."

	| text |
	text := (ByteArray streamContents: [ :out |
			         (ZLibWriteStream on: out)
				         nextPutAll: aByteArray;
				         close ]) base64Encoded reject: [ :each | each isSeparator ].
	^ String streamContents: [ :out |
			  1 to: text size by: 120 do: [ :start |
					  start > 1 ifTrue: [ out cr ].
					  out nextPutAll: (text copyFrom: start to: (start + 119 min: text size)) ] ]
]

{ #category : 'writing' }
WhatwgCompactData class >> writeInteger: anInteger on: aStream [

	| rest |
	rest := anInteger.
	[ rest > 127 ] whileTrue: [
			aStream nextPut: (rest bitAnd: 127) + 128.
			rest := rest bitShift: -7 ].
	aStream nextPut: rest
]

{ #category : 'writing' }
WhatwgCompactData class >> writeSignedInteger: anInteger on: aStream [

	self
		writeInteger: (anInteger < 0
				 ifTrue: [ anInteger negated * 2 + 1 ]
				 ifFalse: [ anInteger * 2 ])
		on: aStream
]
