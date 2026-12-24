"
I test WhatwgPunycode with the samples of RFC 3492, 7.1.
"
Class {
	#name : 'WhatwgPunycodeTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'tests' }
WhatwgPunycodeTest >> samples [
	"The samples of RFC 3492, 7.1."

	^ {
		  ('\u0644\u064A\u0647\u0645\u0627\u0628\u062A\u0643\u0644\u0645\u0648\u0634\u0639\u0631\u0628\u064A\u061F'
		   -> 'egbpdaj6bu4bxfgehfvwxn').
		  ('\u4ED6\u4EEC\u4E3A\u4EC0\u4E48\u4E0D\u8BF4\u4E2D\u6587' -> 'ihqwcrb4cv8a8dqg056pqjye').
		  ('\u4ED6\u5011\u7232\u4EC0\u9EBD\u4E0D\u8AAA\u4E2D\u6587' -> 'ihqwctvzc91f659drss3x8bo0yb').
		  ('Pro\u010Dprost\u011Bnemluv\u00ED\u010Desky' -> 'Proprostnemluvesky-uyb24dma41a').
		  ('\u05DC\u05DE\u05D4\u05D4\u05DD\u05E4\u05E9\u05D5\u05D8\u05DC\u05D0\u05DE\u05D3\u05D1\u05E8\u05D9\u05DD\u05E2\u05D1\u05E8\u05D9\u05EA'
		   -> '4dbcagdahymbxekheh6e0a7fei0b').
		  ('3\u5E74B\u7D44\u91D1\u516B\u5148\u751F' -> '3B-ww4c5e180e575a65lsy2b').
		  ('\u5B89\u5BA4\u5948\u7F8E\u6075-with-SUPER-MONKEYS' -> '-with-SUPER-MONKEYS-pc58ag80a8qai00g7n9n').
		  ('Hello-Another-Way-\u305D\u308C\u305E\u308C\u306E\u5834\u6240' -> 'Hello-Another-Way--fc4qua05auwb3674vfr0b').
		  ('\u3072\u3068\u3064\u5C4B\u6839\u306E\u4E0B2' -> '2-u9tlzr9756bt3uc0v').
		  ('Maji\u3067Koi\u3059\u308B5\u79D2\u524D' -> 'MajiKoi5-783gue6qz075azm5e').
		  ('\u30D1\u30D5\u30A3\u30FCde\u30EB\u30F3\u30D0' -> 'de-jg4avhby1noc0d').
		  ('\u305D\u306E\u30B9\u30D4\u30FC\u30C9\u3067' -> 'd9juau41awczczp').
		  ('-> $1.00 <-' -> '-> $1.00 <--') }
]

{ #category : 'tests' }
WhatwgPunycodeTest >> testDecode [

	self samples do: [ :each | self assert: (WhatwgPunycode decode: each value) equals: (self unicode: each key) ]
]

{ #category : 'tests' }
WhatwgPunycodeTest >> testDecodeReadsBothCases [

	self assert: (WhatwgPunycode decode: 'FA-HIA') equals: (self unicode: 'FA\u00DF')
]

{ #category : 'tests' }
WhatwgPunycodeTest >> testDecodeWhatIsNoPunycode [

	#( 'a-\u00E9' '99999999' 'a-b' '!' 'a-!' ) do: [ :each |
		(WhatwgPunycode decode: (self unicode: each)) ifNotNil: [ :string | self fail: each , ' gives ' , string ] ]
]

{ #category : 'tests' }
WhatwgPunycodeTest >> testEncode [

	self samples do: [ :each | self assert: (WhatwgPunycode encode: (self unicode: each key)) equals: each value ]
]

{ #category : 'tests' }
WhatwgPunycodeTest >> testRoundTripOfAnyCodePoint [

	| random |
	random := Random seed: 3492.
	200 timesRepeat: [
			| string |
			string := String new: (random nextInteger: 30) streamContents: [ :out |
					          (random nextInteger: 30) timesRepeat: [
						          out nextPut: (Character value: (random nextInteger: (#( 127 16r7FF 16rD7FF 16r10FFFF ) atRandom: random))) ] ].
			self assert: (WhatwgPunycode decode: (WhatwgPunycode encode: string)) equals: string ]
]
