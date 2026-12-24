"
I test the percent-encode sets with the examples of the URL Standard, 1.3 Percent-encoded bytes.
"
Class {
	#name : 'WhatwgPercentEncodeSetTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'tests' }
WhatwgPercentEncodeSetTest >> testAnotherEncoding [

	self
		assert: (WhatwgPercentEncodeSet specialQuery encode: (self unicode: 'a \u00E9\u20AC') using: WhatwgFakeEncoding new)
		equals: 'a%20%E9%26%238364%3B'
]

{ #category : 'tests' }
WhatwgPercentEncodeSetTest >> testDecodeBytesThatAreNoUtf8 [

	self assert: (WhatwgPercentEncodeSet decode: 'a%FFb%C3%A9') equals: (self unicode: 'a\uFFFDb\u00E9').
	self assert: (WhatwgPercentEncodeSet decodeToBytes: '%FF%') equals: #[ 255 37 ]
]

{ #category : 'tests' }
WhatwgPercentEncodeSetTest >> testExamplesOfTheStandard [
	"Standard, 1.3 Percent-encoded bytes, the examples in UTF-8."

	self assert: (WhatwgPercentEncodeSet component encode: '#') equals: '%23'.
	self assert: (WhatwgPercentEncodeSet decode: '%25%s%1G') equals: '%%s%1G'.
	self assert: (WhatwgPercentEncodeSet decodeToBytes: (self unicode: '\u203D%25%2E')) equals: #[ 16rE2 16r80 16rBD 16r25 16r2E ].
	self assert: (WhatwgPercentEncodeSet component encode: (self unicode: '\u2261')) equals: '%E2%89%A1'.
	self assert: (WhatwgPercentEncodeSet component encode: (self unicode: '\u203D')) equals: '%E2%80%BD'.
	self assert: (WhatwgPercentEncodeSet userinfo encode: (self unicode: 'Say what\u203D')) equals: 'Say%20what%E2%80%BD'
]

{ #category : 'tests' }
WhatwgPercentEncodeSetTest >> testExtendedWith [

	| set |
	set := WhatwgPercentEncodeSet path extendedWith: '/%'.
	self assert: (set encode: 'a/b%') equals: 'a%2Fb%25'.
	self assert: (WhatwgPercentEncodeSet path encode: 'a/b%') equals: 'a/b%'
]

{ #category : 'tests' }
WhatwgPercentEncodeSetTest >> testFormSet [

	| set |
	set := WhatwgPercentEncodeSet formUrlencoded.
	self assert: (set encode: 'aZ09*-._') equals: 'aZ09*-._'.
	self assert: (set encode: ' ') equals: '+'.
	self assert: (set encode: '!''()~+') equals: '%21%27%28%29%7E%2B'
]

{ #category : 'tests' }
WhatwgPercentEncodeSetTest >> testLoneSurrogate [

	self assert: (WhatwgPercentEncodeSet component encode: (self utf16: 'a\uD800b')) equals: 'a%EF%BF%BDb'
]

{ #category : 'tests' }
WhatwgPercentEncodeSetTest >> testSets [
	"Standard, 1.3 Percent-encoded bytes, the definition of each set in the ASCII range."

	| controls printable |
	controls := (0 to: 31) , #( 127 ).
	printable := 32 to: 126.
	{
		(WhatwgPercentEncodeSet c0Control -> '').
		(WhatwgPercentEncodeSet fragment -> ' "<>`').
		(WhatwgPercentEncodeSet query -> ' "#<>').
		(WhatwgPercentEncodeSet specialQuery -> ' "#<>''').
		(WhatwgPercentEncodeSet path -> ' "#<>?^`{}').
		(WhatwgPercentEncodeSet userinfo -> ' "#<>?^`{}/:;=@[\]|').
		(WhatwgPercentEncodeSet component -> ' "#<>?^`{}/:;=@[\]|$%&+,') } do: [ :each |
			| changed |
			changed := printable select: [ :code | (each key encode: (String with: (Character value: code))) size = 3 ].
			self assert: changed asSet equals: (each value asSet collect: #asInteger).
			controls do: [ :code |
					self
						assert: (each key encode: (String with: (Character value: code)))
						equals: '%' , (code printStringBase: 16 length: 2 padded: true) ] ]
]
