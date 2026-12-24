"
I am Unicode IDNA Compatibility Processing, UTS #46: I write an international domain name in ASCII, and back in Unicode. I answer a WhatwgIdnaResult, which has the domain and the errors.

```
(WhatwgIdna lenient toAscii: 'faß.ExAmPlE') domain >>> 'xn--fa-hia.example'
```
```
(WhatwgIdna lenient toUnicode: 'xn--fa-hia.example') domain >>> 'faß.example'
```
```
(WhatwgIdna strict toAscii: '-a.b') errors asArray >>> #('V3')
```

My variables are the flags of UTS #46. #lenient has the flags with which the URL Standard reads an address, and #strict those with which it finds validation errors.

- checksHyphens is CheckHyphens: no hyphen first or last, nor both third and fourth.
- usesStd3Rules is UseSTD3ASCIIRules: of the ASCII characters, only a to z, digits and hyphens.
- verifiesDnsLength is VerifyDnsLength: 63 characters in a label, 253 in the domain, no empty label.
- isTransitional is Transitional_Processing, which the standard has deprecated: ß is ss.
- ignoresInvalidPunycode is IgnoreInvalidPunycode: a label that is no Punycode stays as it is.
- checksBidi is CheckBidi: the rules of RFC 5893 on labels that are written from right to left.
- checksJoiners is CheckJoiners: the rules of RFC 5892 on U+200C and U+200D.
"
Class {
	#name : 'WhatwgIdna',
	#superclass : 'Object',
	#instVars : [
		'checksHyphens',
		'usesStd3Rules',
		'verifiesDnsLength',
		'isTransitional',
		'ignoresInvalidPunycode',
		'checksBidi',
		'checksJoiners',
		'data'
	],
	#category : 'WhatwgUrl-Core-IDNA',
	#package : 'WhatwgUrl-Core',
	#tag : 'IDNA'
}

{ #category : 'instance creation' }
WhatwgIdna class >> lenient [
	"URL Standard, domain parser ToASCII with beStrict false."

	^ self new
]

{ #category : 'instance creation' }
WhatwgIdna class >> strict [
	"URL Standard, domain parser ToASCII with beStrict true."

	^ self new
		  checksHyphens: true;
		  usesStd3Rules: true;
		  verifiesDnsLength: true;
		  yourself
]

{ #category : 'direction' }
WhatwgIdna >> checkBidiRuleOf: aLabel into: aResult [
	"The six conditions of RFC 5893. The numbers are the codes of WhatwgUnicodeData class>>#bidiClassNames."

	| classes last |
	classes := Array
		           new: aLabel size
		           streamContents: [ :out | aLabel do: [ :each | out nextPut: (data bidiClassOf: each asInteger) ] ].
	last := classes reversed detect: [ :each | each ~= 10 ] ifNone: [ 10 ].
	classes first = 0 ifTrue: [
			(classes allSatisfy: [ :each | #( 0 4 5 6 7 8 9 10 ) includes: each ]) ifFalse: [ aResult addError: 'B5' ].
			(#( 0 4 ) includes: last) ifFalse: [ aResult addError: 'B6' ].
			^ self ].
	(classes first between: 1 and: 2) ifFalse: [ ^ aResult addError: 'B1' ].
	(classes allSatisfy: [ :each | each between: 1 and: 10 ]) ifFalse: [ aResult addError: 'B2' ].
	(last between: 1 and: 4) ifFalse: [ aResult addError: 'B3' ].
	((classes includes: 3) and: [ classes includes: 4 ]) ifTrue: [ aResult addError: 'B4' ]
]

{ #category : 'direction' }
WhatwgIdna >> checkDirectionOf: labels into: aResult [
	"RFC 5893, 2 The Bidi Rule: it is for every label as soon as one has a character that is written from right to left."

	(labels anySatisfy: [ :label | label anySatisfy: [ :each | (data bidiClassOf: each asInteger) between: 1 and: 3 ] ]) ifFalse: [
		^ self ].
	labels do: [ :label | label ifNotEmpty: [ self checkBidiRuleOf: label into: aResult ] ]
]

{ #category : 'joiners' }
WhatwgIdna >> checkJoinersOf: aLabel into: aResult [
	"RFC 5892, Appendix A.1 ZERO WIDTH NON-JOINER and A.2 ZERO WIDTH JOINER. Both can follow a virama, whose combining class is 9."

	aLabel withIndexDo: [ :each :index |
			(each asInteger between: 16r200C and: 16r200D) ifTrue: [
					(index > 1 and: [ (data combiningClassOf: (aLabel at: index - 1) asInteger) = 9 ]) ifFalse: [
							each asInteger = 16r200D
								ifTrue: [ aResult addError: 'C2' ]
								ifFalse: [ (self isBetweenJoiningLetters: index in: aLabel) ifFalse: [ aResult addError: 'C1' ] ] ] ] ]
]

{ #category : 'accessing' }
WhatwgIdna >> checksBidi: aBoolean [

	checksBidi := aBoolean
]

{ #category : 'accessing' }
WhatwgIdna >> checksHyphens: aBoolean [

	checksHyphens := aBoolean
]

{ #category : 'accessing' }
WhatwgIdna >> checksJoiners: aBoolean [

	checksJoiners := aBoolean
]

{ #category : 'processing' }
WhatwgIdna >> convert: aLabel into: aResult [
	"UTS #46, 4 Processing, step 4. Answer the label in Unicode."

	| label |
	(aLabel beginsWith: 'xn--') ifFalse: [
			self validate: aLabel into: aResult.
			^ aLabel ].
	label := (WhatwgCodePointSet isAscii: aLabel) ifTrue: [ WhatwgPunycode decode: (aLabel allButFirst: 4) ].
	label ifNil: [
			ignoresInvalidPunycode ifFalse: [ aResult addError: 'P4' ].
			^ aLabel ].
	(WhatwgCodePointSet isAscii: label) ifTrue: [ aResult addError: 'P4' ].
	(WhatwgNormalizer isNfc: label) ifFalse: [ aResult addError: 'V1' ].
	self validate: label into: aResult.
	^ label
]

{ #category : 'ASCII' }
WhatwgIdna >> encodeLabel: aLabel into: aResult [
	"UTS #46, 4.2 ToASCII, step 3."

	(WhatwgCodePointSet isAscii: aLabel) ifTrue: [ ^ aLabel ].
	(aLabel anySatisfy: [ :each | each asInteger between: 16rD800 and: 16rDFFF ]) ifTrue: [
			aResult addError: 'A3'.
			^ aLabel ].
	^ 'xn--' , (WhatwgPunycode encode: aLabel)
]

{ #category : 'accessing' }
WhatwgIdna >> ignoresInvalidPunycode: aBoolean [

	ignoresInvalidPunycode := aBoolean
]

{ #category : 'initialization' }
WhatwgIdna >> initialize [

	super initialize.
	data := WhatwgUnicodeData current.
	checksHyphens := usesStd3Rules := verifiesDnsLength := isTransitional := ignoresInvalidPunycode := false.
	checksBidi := checksJoiners := true
]

{ #category : 'joiners' }
WhatwgIdna >> isBetweenJoiningLetters: anIndex in: aLabel [
	"The regular expression of RFC 5892, Appendix A.1: a letter that joins to its left, L or D, and one that joins to its right, R or D, with any transparent characters between."

	^ (#( 1 3 ) includes: (self joiningTypeIn: aLabel from: anIndex step: -1)) and: [
		  #( 2 3 ) includes: (self joiningTypeIn: aLabel from: anIndex step: 1) ]
]

{ #category : 'validity' }
WhatwgIdna >> isStd3Character: aCharacter [
	"UTS #46, 4.1.1 UseSTD3ASCIIRules."

	^ (aCharacter between: $a and: $z) or: [ (aCharacter between: $0 and: $9) or: [ aCharacter = $- ] ]
]

{ #category : 'accessing' }
WhatwgIdna >> isTransitional: aBoolean [

	isTransitional := aBoolean
]

{ #category : 'processing' }
WhatwgIdna >> join: labels [

	^ String streamContents: [ :out | labels do: [ :each | out nextPutAll: each ] separatedBy: [ out nextPut: $. ] ]
]

{ #category : 'joiners' }
WhatwgIdna >> joiningTypeIn: aLabel from: anIndex step: step [
	"Answer the joining type of the next character that is not transparent, or 0, no joining, at the end."

	| index type |
	index := anIndex + step.
	[ index between: 1 and: aLabel size ] whileTrue: [
			type := data joiningTypeOf: (aLabel at: index) asInteger.
			type = 4 ifFalse: [ ^ type ].
			index := index + step ].
	^ 0
]

{ #category : 'processing' }
WhatwgIdna >> map: aString [
	"UTS #46, 4 Processing, step 1."

	(WhatwgCodePointSet isAscii: aString) ifTrue: [ ^ aString asLowercase ].
	^ String streamContents: [ :out | aString do: [ :each | self map: each on: out ] ]
]

{ #category : 'processing' }
WhatwgIdna >> map: aCharacter on: aStream [

	| codePoint status |
	codePoint := aCharacter asInteger.
	status := data statusOf: codePoint.
	(status = 2 or: [ status = 4 and: [ isTransitional ] ]) ifTrue: [
			^ aStream nextPutAll: ((isTransitional and: [ codePoint = 16r1E9E ])
					   ifTrue: [ 'ss' ]
					   ifFalse: [ data mappingOf: codePoint ]) ].
	status = 3 ifFalse: [ aStream nextPut: aCharacter ]
]

{ #category : 'processing' }
WhatwgIdna >> process: aString into: aResult [
	"UTS #46, 4 Processing. Answer the labels."

	| labels |
	labels := (WhatwgNormalizer nfc: (self map: aString)) splitOn: $..
	labels := labels collect: [ :each | self convert: each into: aResult ].
	checksBidi ifTrue: [ self checkDirectionOf: labels into: aResult ].
	^ labels
]

{ #category : 'converting' }
WhatwgIdna >> toAscii: aString [
	"UTS #46, 4.2 ToASCII. Answer a WhatwgIdnaResult."

	| result labels |
	result := WhatwgIdnaResult new.
	labels := (self process: aString into: result) collect: [ :each | self encodeLabel: each into: result ].
	verifiesDnsLength ifTrue: [ self verifyLengthOf: labels into: result ].
	^ result domain: (self join: labels)
]

{ #category : 'converting' }
WhatwgIdna >> toUnicode: aString [
	"UTS #46, 4.3 ToUnicode. Answer a WhatwgIdnaResult."

	| result |
	result := WhatwgIdnaResult new.
	^ result domain: (self join: (self process: aString into: result))
]

{ #category : 'accessing' }
WhatwgIdna >> usesStd3Rules: aBoolean [

	usesStd3Rules := aBoolean
]

{ #category : 'validity' }
WhatwgIdna >> validate: aLabel into: aResult [
	"UTS #46, 4.1 Validity Criteria, but for the first one and for the rules on direction, which need the other labels."

	aLabel ifEmpty: [ ^ self ].
	self validateHyphensOf: aLabel into: aResult.
	(aLabel includes: $.) ifTrue: [ aResult addError: 'V5' ].
	(data isMark: aLabel first asInteger) ifTrue: [ aResult addError: 'V6' ].
	(aLabel allSatisfy: [ :each | #( 1 4 ) includes: (data statusOf: each asInteger) ]) ifFalse: [ aResult addError: 'V7' ].
	(usesStd3Rules and: [ aLabel anySatisfy: [ :each | each asInteger < 128 and: [ (self isStd3Character: each) not ] ] ]) ifTrue: [
		aResult addError: 'U1' ].
	checksJoiners ifTrue: [ self checkJoinersOf: aLabel into: aResult ]
]

{ #category : 'validity' }
WhatwgIdna >> validateHyphensOf: aLabel into: aResult [

	checksHyphens ifFalse: [
			(aLabel beginsWith: 'xn--') ifTrue: [ aResult addError: 'V4' ].
			^ self ].
	(aLabel size > 3 and: [ (aLabel at: 3) = $- and: [ (aLabel at: 4) = $- ] ]) ifTrue: [ aResult addError: 'V2' ].
	(aLabel first = $- or: [ aLabel last = $- ]) ifTrue: [ aResult addError: 'V3' ]
]

{ #category : 'accessing' }
WhatwgIdna >> verifiesDnsLength: aBoolean [

	verifiesDnsLength := aBoolean
]

{ #category : 'ASCII' }
WhatwgIdna >> verifyLengthOf: labels into: aResult [
	"UTS #46, 4.2 ToASCII, step 4. The empty label at the end does not count for the length of the domain, but it is an error."

	| length |
	length := (labels sum: [ :each | each size + 1 ]) - 1.
	(labels size > 1 and: [ labels last isEmpty ]) ifTrue: [ length := length - 1 ].
	(length between: 1 and: 253) ifFalse: [ aResult addError: 'A4_1' ].
	(labels allSatisfy: [ :each | each size between: 1 and: 63 ]) ifFalse: [ aResult addError: 'A4_2' ]
]
