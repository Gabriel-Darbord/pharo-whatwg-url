"
I test the data about Unicode that patterns need.
"
Class {
	#name : 'WhatwgPatternUnicodeDataTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Pattern-Tests',
	#package : 'WhatwgUrl-Pattern-Tests'
}

{ #category : 'private' }
WhatwgPatternUnicodeDataTest >> data [

	^ WhatwgPatternUnicodeData current
]

{ #category : 'tests' }
WhatwgPatternUnicodeDataTest >> testIdentifiers [

	#( 16r24 16r41 16r5F 16rE9 16r4E00 16r10450 ) do: [ :each |
			self assert: (self data isIdentifierStart: each).
			self assert: (self data isIdentifierPart: each) ].
	#( 16r30 16r300 16r200C 16r200D 16rE0100 ) do: [ :each |
			self deny: (self data isIdentifierStart: each).
			self assert: (self data isIdentifierPart: each) ].
	#( 16r20 16r2D 16rD800 16r1F6B2 16r10FFFF ) do: [ :each | self deny: (self data isIdentifierPart: each) ]
]

{ #category : 'tests' }
WhatwgPatternUnicodeDataTest >> testMembers [
	"The kelvin sign, U+212A, has the bit after the one of U+017F."

	self assert: (self data membersOf: 'gc' value: 'Nd') equals: 1 << 10 - 1 << 48.
	self assert: (self data membersOf: 'General_Category' value: 'Decimal_Number') equals: (self data membersOf: 'gc' value: 'Nd').
	self assert: (self data membersOf: 'gc' value: 'Digit') isNil.
	self assert: (self data membersOf: 'Age' value: '1.1') isNil
]

{ #category : 'tests' }
WhatwgPatternUnicodeDataTest >> testReset [

	| before |
	before := self data.
	WhatwgPatternUnicodeData reset.
	self deny: self data identicalTo: before
]
