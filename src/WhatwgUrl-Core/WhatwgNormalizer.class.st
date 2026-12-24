"
I write a string in the Unicode Normalization Form C (UAX #15), at the Unicode version of WhatwgUnicodeData. A letter and an accent after it become one character when there is one.

```
(WhatwgNormalizer nfc: 'e' , (Character value: 16r301) asString) = 'é' >>> true
```
"
Class {
	#name : 'WhatwgNormalizer',
	#superclass : 'Object',
	#instVars : [
		'data'
	],
	#category : 'WhatwgUrl-Core-IDNA',
	#package : 'WhatwgUrl-Core',
	#tag : 'IDNA'
}

{ #category : 'testing' }
WhatwgNormalizer class >> isNfc: aString [

	^ (self nfc: aString) = aString
]

{ #category : 'normalizing' }
WhatwgNormalizer class >> nfc: aString [

	^ self new nfc: aString
]

{ #category : 'composition' }
WhatwgNormalizer >> compose: codePoints [
	"The Unicode Standard, 3.11 Canonical Composition Algorithm: a character joins the last starter, unless a character of the same class or of a higher one stands between them."

	| result starterIndex lastClass |
	result := OrderedCollection new: codePoints size.
	starterIndex := 0.
	lastClass := 0.
	codePoints do: [ :each |
			| class composition |
			class := data combiningClassOf: each.
			composition := (starterIndex > 0 and: [ lastClass < class or: [ starterIndex = result size ] ]) ifTrue: [
				               self compositionOf: (result at: starterIndex) with: each ].
			composition ifNotNil: [ result at: starterIndex put: composition ] ifNil: [
					result addLast: each.
					class = 0 ifTrue: [ starterIndex := result size ].
					lastClass := class ] ].
	^ result
]

{ #category : 'composition' }
WhatwgNormalizer >> compositionOf: first with: second [
	"The Unicode Standard, 3.12.3 Hangul Syllable Composition, then the table. Answer nil without a composition."

	((first between: 16r1100 and: 16r1112) and: [ second between: 16r1161 and: 16r1175 ]) ifTrue: [
		^ 16rAC00 + (first - 16r1100 * 21 + second - 16r1161 * 28) ].
	((first between: 16rAC00 and: 16rD7A3) and: [ first - 16rAC00 \\ 28 = 0 and: [ second between: 16r11A8 and: 16r11C2 ] ]) ifTrue: [
		^ first + second - 16r11A7 ].
	^ data compositionOf: first with: second
]

{ #category : 'decomposition' }
WhatwgNormalizer >> decompose: aString [
	"Answer the code points of the canonical decomposition."

	| codePoints |
	codePoints := OrderedCollection new: aString size.
	aString do: [ :each |
			| codePoint |
			codePoint := each asInteger.
			(codePoint between: 16rAC00 and: 16rD7A3)
				ifTrue: [ self decomposeHangul: codePoint into: codePoints ]
				ifFalse: [
				(data decompositionOf: codePoint) ifNil: [ codePoints addLast: codePoint ] ifNotNil: [ :parts | codePoints addAllLast: parts ] ] ].
	^ codePoints asArray
]

{ #category : 'decomposition' }
WhatwgNormalizer >> decomposeHangul: aCodePoint into: codePoints [
	"The Unicode Standard, 3.12.2 Hangul Syllable Decomposition: 28 trailing consonants for each of 21 vowels."

	| index |
	index := aCodePoint - 16rAC00.
	codePoints
		addLast: 16r1100 + (index // 588);
		addLast: 16r1161 + (index \\ 588 // 28).
	index \\ 28 > 0 ifTrue: [ codePoints addLast: 16r11A7 + (index \\ 28) ]
]

{ #category : 'initialization' }
WhatwgNormalizer >> initialize [

	super initialize.
	data := WhatwgUnicodeData current
]

{ #category : 'normalizing' }
WhatwgNormalizer >> isSurelyNfc: aString [
	"UAX #15, 9 Detecting Normalization Forms. The answer false means no or perhaps."

	| lastClass |
	lastClass := 0.
	aString do: [ :each |
			| codePoint class |
			codePoint := each asInteger.
			codePoint < 16r300
				ifTrue: [ lastClass := 0 ]
				ifFalse: [
						(data isSurelyInNfc: codePoint) ifFalse: [ ^ false ].
						class := data combiningClassOf: codePoint.
						(class > 0 and: [ class < lastClass ]) ifTrue: [ ^ false ].
						lastClass := class ] ].
	^ true
]

{ #category : 'normalizing' }
WhatwgNormalizer >> nfc: aString [
	"UAX #15, Normalization Form C. Answer aString itself when a quick look says that it is in this form."

	| codePoints |
	(self isSurelyNfc: aString) ifTrue: [ ^ aString ].
	codePoints := self compose: (self reorder: (self decompose: aString)).
	^ codePoints collect: [ :each | Character value: each ] as: String
]

{ #category : 'decomposition' }
WhatwgNormalizer >> reorder: codePoints [
	"The Unicode Standard, 3.11 Canonical Ordering Algorithm: sort each run of marks by their combining class, and leave those of one class in their order. A merge sort takes little time, even for a very long run."

	| start |
	start := nil.
	codePoints withIndexDo: [ :each :index |
			(data combiningClassOf: each) = 0
				ifTrue: [
						start ifNotNil: [ self reorder: codePoints from: start to: index - 1 ].
						start := nil ]
				ifFalse: [ start ifNil: [ start := index ] ] ].
	start ifNotNil: [ self reorder: codePoints from: start to: codePoints size ].
	^ codePoints
]

{ #category : 'decomposition' }
WhatwgNormalizer >> reorder: codePoints from: start to: stop [

	| marks |
	start = stop ifTrue: [ ^ self ].
	marks := codePoints copyFrom: start to: stop.
	marks sort: [ :a :b | (data combiningClassOf: a) <= (data combiningClassOf: b) ].
	codePoints
		replaceFrom: start
		to: stop
		with: marks
		startingAt: 1
]
