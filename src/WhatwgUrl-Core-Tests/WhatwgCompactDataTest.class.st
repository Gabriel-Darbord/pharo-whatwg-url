"
I test WhatwgCompactData.
"
Class {
	#name : 'WhatwgCompactDataTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'tests' }
WhatwgCompactDataTest >> testLinesOfTheTextAreShort [

	| random bytes text |
	random := Random seed: 1.
	bytes := ByteArray streamContents: [ :out | 1000 timesRepeat: [ out nextPut: (random nextInteger: 256) - 1 ] ].
	text := WhatwgCompactData textFrom: bytes.
	text linesDo: [ :line | self assert: line size <= 120 ].
	self assert: (WhatwgCompactData bytesFrom: text) equals: bytes
]

{ #category : 'tests' }
WhatwgCompactDataTest >> testRoundTrip [

	| integers text |
	integers := #( 0 1 -1 63 64 -64 127 128 16384 -16385 1114111 ).
	text := WhatwgCompactData textFrom: (WhatwgCompactData bytesOf: integers).
	self assert: (WhatwgCompactData integersFrom: (WhatwgCompactData bytesFrom: text)) equals: integers
]
