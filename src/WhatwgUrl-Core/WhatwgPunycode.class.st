"
I write Unicode characters with ASCII letters, digits and hyphens, and I read them back: Punycode, RFC 3492. The prefix xn-- is not mine: see WhatwgIdna.

```
WhatwgPunycode encode: 'bücher' >>> 'bcher-kva'
```
```
WhatwgPunycode decode: 'bcher-kva' >>> 'bücher'
```

The RFC inserts the characters one by one, or reads the whole string again for each character. That takes a time that grows with the square of the length. I use WhatwgSlotCounter, so a very long label is no way to keep a program busy.
"
Class {
	#name : 'WhatwgPunycode',
	#superclass : 'Object',
	#category : 'WhatwgUrl-Core-IDNA',
	#package : 'WhatwgUrl-Core',
	#tag : 'IDNA'
}

{ #category : 'private' }
WhatwgPunycode class >> adapt: aDelta count: anInteger isFirst: aBoolean [
	"RFC 3492, 6.1 Bias adaptation function."

	| delta bias |
	delta := aDelta // (aBoolean
		          ifTrue: [ 700 ]
		          ifFalse: [ 2 ]).
	delta := delta + (delta // anInteger).
	bias := 0.
	[ delta > 455 ] whileTrue: [
			delta := delta // 35.
			bias := bias + 36 ].
	^ bias + (36 * delta // (delta + 38))
]

{ #category : 'decoding' }
WhatwgPunycode class >> decode: aString [
	"RFC 3492, 6.2 Decoding procedure. Answer nil when aString is no Punycode. aString is in ASCII."

	| basicSize places codePoints codePoint place count bias index delta |
	count := basicSize := (aString lastIndexOf: $-) - 1 max: 0.
	places := OrderedCollection new.
	codePoints := OrderedCollection new.
	codePoint := 128.
	place := 0.
	bias := 72.
	index := basicSize = 0
		         ifTrue: [ 1 ]
		         ifFalse: [ basicSize + 2 ].
	[ index > aString size ] whileFalse: [
			delta := self
				         read: aString
				         from: index
				         bias: bias
				         limit: 16r110000 * (count + 1)
				         into: [ :next | index := next ].
			delta ifNil: [ ^ nil ].
			count := count + 1.
			bias := self adapt: delta count: count isFirst: places isEmpty.
			place := place + delta.
			codePoint := codePoint + (place // count).
			codePoint > 16r10FFFF ifTrue: [ ^ nil ].
			place := place \\ count.
			places add: place.
			codePoints add: codePoint.
			place := place + 1 ].
	^ self insert: codePoints at: places into: (aString first: basicSize)
]

{ #category : 'private' }
WhatwgPunycode class >> digitFor: anInteger [

	^ 'abcdefghijklmnopqrstuvwxyz0123456789' at: anInteger + 1
]

{ #category : 'private' }
WhatwgPunycode class >> digitValueOf: aCharacter [
	"Answer -1 for a character that is no digit of Punycode."

	(aCharacter between: $a and: $z) ifTrue: [ ^ aCharacter asInteger - 97 ].
	(aCharacter between: $0 and: $9) ifTrue: [ ^ aCharacter asInteger - 22 ].
	(aCharacter between: $A and: $Z) ifTrue: [ ^ aCharacter asInteger - 65 ].
	^ -1
]

{ #category : 'encoding' }
WhatwgPunycode class >> encode: aString [
	"RFC 3492, 6.3 Encoding procedure. A character of the string that is not ASCII is written as the distance from the one before, in the order of the code points: the distance counts the characters that are already written on its left."

	| basic others written bias handled codePoint start delta |
	basic := aString select: [ :each | each asInteger < 128 ].
	others := (1 to: aString size) select: [ :index | (aString at: index) asInteger >= 128 ].
	others := others asArray sort: [ :a :b |
		          (aString at: a) asInteger < (aString at: b) asInteger or: [ (aString at: a) = (aString at: b) and: [ a <= b ] ] ].
	written := WhatwgSlotCounter new: aString size.
	aString withIndexDo: [ :each :index | each asInteger < 128 ifTrue: [ written mark: index ] ].
	handled := basic size.
	codePoint := 128.
	start := 0.
	bias := 72.
	^ String streamContents: [ :out |
			  out nextPutAll: basic asOctetString.
			  basic ifNotEmpty: [ out nextPut: $- ].
			  others do: [ :index |
					  | next before |
					  next := (aString at: index) asInteger.
					  before := written countUpTo: index.
					  delta := next - codePoint * (handled + 1) + before - start.
					  self write: delta bias: bias on: out.
					  bias := self adapt: delta count: handled + 1 isFirst: handled = basic size.
					  written mark: index.
					  handled := handled + 1.
					  codePoint := next.
					  start := before + 1 ] ]
]

{ #category : 'decoding' }
WhatwgPunycode class >> insert: codePoints at: places into: aString [
	"Answer aString with each code point inserted at its place, one after the other. The last one is where its place says. So go back from it, and give each one a slot that is still free."

	| result free slot |
	codePoints ifEmpty: [ ^ aString ].
	result := WideString new: aString size + codePoints size.
	free := WhatwgSlotCounter allMarked: result size.
	codePoints size to: 1 by: -1 do: [ :index |
			slot := free indexOfRank: (places at: index) + 1.
			result at: slot put: (Character value: (codePoints at: index)).
			free unmark: slot ].
	slot := 0.
	aString do: [ :each |
			[
				slot := slot + 1.
				(result at: slot) asInteger = 0 ] whileFalse.
			result at: slot put: each ].
	^ result
]

{ #category : 'decoding' }
WhatwgPunycode class >> read: aString from: start bias: bias limit: limit into: aBlock [
	"Read a variable-length integer, and give the index after it to aBlock. Answer nil when there is none, or when it is over the limit: then no code point is so far."

	| index value weight step digit threshold |
	index := start.
	value := 0.
	weight := 1.
	step := 36.
	[
		index > aString size ifTrue: [ ^ nil ].
		digit := self digitValueOf: (aString at: index).
		digit < 0 ifTrue: [ ^ nil ].
		index := index + 1.
		value := value + (digit * weight).
		value > limit ifTrue: [ ^ nil ].
		threshold := step - bias min: 26 max: 1.
		digit < threshold ] whileFalse: [
			weight := weight * (36 - threshold).
			step := step + 36 ].
	aBlock value: index.
	^ value
]

{ #category : 'encoding' }
WhatwgPunycode class >> write: anInteger bias: bias on: aStream [
	"Write a variable-length integer."

	| rest step threshold |
	rest := anInteger.
	step := 36.
	[
		threshold := step - bias min: 26 max: 1.
		rest < threshold ] whileFalse: [
			aStream nextPut: (self digitFor: threshold + (rest - threshold \\ (36 - threshold))).
			rest := rest - threshold // (36 - threshold).
			step := step + 36 ].
	aStream nextPut: (self digitFor: rest)
]
