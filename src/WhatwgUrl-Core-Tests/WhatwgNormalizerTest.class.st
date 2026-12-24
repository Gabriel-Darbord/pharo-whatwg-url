"
I test WhatwgNormalizer beside the suite of Unicode.
"
Class {
	#name : 'WhatwgNormalizerTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'tests' }
WhatwgNormalizerTest >> assert: aString nfc: expected [

	self assert: (WhatwgNormalizer nfc: (self unicode: aString)) equals: (self unicode: expected)
]

{ #category : 'tests' }
WhatwgNormalizerTest >> testABlockedMarkDoesNotCompose [

	self assert: 'a\u0305\u0301' nfc: 'a\u0305\u0301'
]

{ #category : 'tests' }
WhatwgNormalizerTest >> testComposition [

	self assert: 'e\u0301' nfc: '\u00E9'.
	self assert: '\u212B' nfc: '\u00C5'.
	self assert: 'a' nfc: 'a'.
	self assert: '' nfc: ''
]

{ #category : 'tests' }
WhatwgNormalizerTest >> testExcludedCompositionStaysApart [

	self assert: '\u0958' nfc: '\u0915\u093C'
]

{ #category : 'tests' }
WhatwgNormalizerTest >> testHangul [

	self assert: '\u1112\u1161\u11AB' nfc: '\uD55C'.
	self assert: '\uD558\u11AB' nfc: '\uD55C'
]

{ #category : 'tests' }
WhatwgNormalizerTest >> testIsNfc [

	self assert: (WhatwgNormalizer isNfc: (self unicode: '\u00E9')).
	self deny: (WhatwgNormalizer isNfc: (self unicode: 'e\u0301'))
]

{ #category : 'tests' }
WhatwgNormalizerTest >> testManyMarksAreNotSlow [
	"The marks are ordered in n log n steps: a text of marks that go down would else take n * n steps."

	| marks |
	marks := (String new: 50000 withAll: (Character value: 16r307)) , (String new: 50000 withAll: (Character value: 16r323)).
	self assert: (WhatwgNormalizer nfc: 'q' , marks) last equals: (Character value: 16r307)
]

{ #category : 'tests' }
WhatwgNormalizerTest >> testMarksAreOrdered [

	self assert: 'q\u0307\u0323' nfc: 'q\u0323\u0307'.
	self assert: 'd\u0307\u0323' nfc: '\u1E0D\u0307'
]
