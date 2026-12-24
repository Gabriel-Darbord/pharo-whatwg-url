"
I test WhatwgUtf8Encoding.
"
Class {
	#name : 'WhatwgUtf8EncodingTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'tests' }
WhatwgUtf8EncodingTest >> testDecode [

	self
		assert: (WhatwgUtf8Encoding decode: #[ 195 169 226 130 172 240 159 146 169 ])
		equals: (self unicode: '\u00E9\u20AC\uD83D\uDCA9')
]

{ #category : 'tests' }
WhatwgUtf8EncodingTest >> testDecodeKeepsTheByteOrderMark [

	self assert: (WhatwgUtf8Encoding decode: #[ 239 187 191 97 ]) equals: (self unicode: '\uFEFFa')
]

{ #category : 'tests' }
WhatwgUtf8EncodingTest >> testDecodeWrongSequences [
	"Encoding Standard, UTF-8 decoder: each longest beginning of a sequence gives one U+FFFD."

	{
		(#[ 97 255 98 ] -> 'a\uFFFDb').
		(#[ 226 130 ] -> '\uFFFD').
		(#[ 226 130 97 ] -> '\uFFFDa').
		(#[ 192 128 ] -> '\uFFFD\uFFFD').
		(#[ 224 128 128 ] -> '\uFFFD\uFFFD\uFFFD').
		(#[ 237 160 128 ] -> '\uFFFD\uFFFD\uFFFD').
		(#[ 240 159 146 ] -> '\uFFFD').
		(#[ 244 144 128 128 ] -> '\uFFFD\uFFFD\uFFFD\uFFFD') } do: [ :each |
		self assert: (WhatwgUtf8Encoding decode: each key) equals: (self unicode: each value) ]
]

{ #category : 'tests' }
WhatwgUtf8EncodingTest >> testEncode [

	self assert: (WhatwgUtf8Encoding encode: 'abc') equals: #[ 97 98 99 ].
	self
		assert: (WhatwgUtf8Encoding encode: (self unicode: '\u00E9\u20AC\uD83D\uDCA9'))
		equals: #[ 195 169 226 130 172 240 159 146 169 ]
]

{ #category : 'tests' }
WhatwgUtf8EncodingTest >> testLabels [

	self assert: (WhatwgEncoding named: 'UTF-8') isUtf8.
	self assert: (WhatwgEncoding named: ' utf8 ') isUtf8.
	self should: [ WhatwgEncoding named: 'no-encoding' ] raise: NotFound.
	self assert: (WhatwgEncoding named: 'no-encoding' ifNone: [ 1 ]) equals: 1
]

{ #category : 'tests' }
WhatwgUtf8EncodingTest >> testScalarValueString [

	self assert: (WhatwgUtf8Encoding scalarValueString: 'abc') equals: 'abc'.
	self assert: (self unicode: '\uD83D\uDCA9') first asInteger equals: 16r1F4A9.
	self assert: (self unicode: 'a\uDCA9\uD83D') equals: (self unicode: 'a\uFFFD\uFFFD')
]
