"
I test WhatwgFormUrlencoded.
"
Class {
	#name : 'WhatwgFormUrlencodedTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'tests - speed' }
WhatwgFormUrlencodedTest >> testManyPlusSignsTakeATimeThatGrowsWithTheLength [
	"With a time that grows with its square, this takes minutes and passes the time limit of a test."

	self
		assert: (WhatwgFormUrlencoded parse: 'q=' , (String new: 1000000 withAll: $+)) asArray
		equals: { ('q' -> (String new: 1000000 withAll: Character space)) }
]

{ #category : 'tests' }
WhatwgFormUrlencodedTest >> testParse [

	self assert: (WhatwgFormUrlencoded parse: 'a=1&&b=2+3&c&=d&e=f=g&%26=%3D&') asArray equals: {
			('a' -> '1').
			('b' -> '2 3').
			('c' -> '').
			('' -> 'd').
			('e' -> 'f=g').
			('&' -> '=') }
]

{ #category : 'tests' }
WhatwgFormUrlencodedTest >> testParseBytes [
	"The bytes of a character can be written in two ways in the same character: they are joined before UTF-8 is read."

	self
		assert: (WhatwgFormUrlencoded parseBytes: #[ 97 61 226 37 56 50 37 65 67 ]) asArray
		equals: { ('a' -> (self unicode: '\u20AC')) }.
	self assert: (WhatwgFormUrlencoded parseBytes: #[ 97 61 255 ]) asArray equals: { ('a' -> (self unicode: '\uFFFD')) }
]

{ #category : 'tests' }
WhatwgFormUrlencodedTest >> testParseBytesLeavesItsArgument [

	| bytes |
	bytes := 'a+b=c+d' asByteArray.
	self assert: (WhatwgFormUrlencoded parseBytes: bytes) asArray equals: { ('a b' -> 'c d') }.
	self assert: bytes equals: 'a+b=c+d' asByteArray
]

{ #category : 'tests' }
WhatwgFormUrlencodedTest >> testParseEmpty [

	self assertEmpty: (WhatwgFormUrlencoded parse: '')
]

{ #category : 'tests' }
WhatwgFormUrlencodedTest >> testRoundTrip [

	| pairs |
	pairs := {
		         ('' -> '').
		         ('a&b' -> 'c=d').
		         ('+' -> ' ').
		         ((self unicode: '\uD83D\uDCA9') -> '%25') }.
	self assert: (WhatwgFormUrlencoded parse: (WhatwgFormUrlencoded serialize: pairs)) asArray equals: pairs
]

{ #category : 'tests' }
WhatwgFormUrlencodedTest >> testSerialize [

	self
		assert: (WhatwgFormUrlencoded serialize: {
					 ('a b' -> (self unicode: '\u20AC')).
					 ('*-._' -> '!''()~&=+%') })
		equals: 'a+b=%E2%82%AC&*-._=%21%27%28%29%7E%26%3D%2B%25'.
	self assert: (WhatwgFormUrlencoded serialize: #(  )) equals: ''
]

{ #category : 'tests' }
WhatwgFormUrlencodedTest >> testSerializeInAnotherEncoding [

	self
		assert: (WhatwgFormUrlencoded serialize: { ('a' -> (self unicode: '\u00E9 \u20AC')) } encoding: WhatwgFakeEncoding new)
		equals: 'a=%E9+%26%238364%3B'
]
