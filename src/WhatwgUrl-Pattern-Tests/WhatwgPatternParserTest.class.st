"
I test the parts of the pattern of one component, and the canonical string that comes from them.
"
Class {
	#name : 'WhatwgPatternParserTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Pattern-Tests',
	#package : 'WhatwgUrl-Pattern-Tests'
}

{ #category : 'private' }
WhatwgPatternParserTest >> assertPath: aString becomes: expected [

	self assert: (WhatwgUrlPattern from: { (#pathname -> aString) } asDictionary) pathname equals: expected
]

{ #category : 'private' }
WhatwgPatternParserTest >> assertRefused: aString at: aPosition [

	self
		should: [ WhatwgUrlPattern from: { (#pathname -> aString) } asDictionary ]
		raise: WhatwgUrlPatternError
		withExceptionDo: [ :error | self assert: error position equals: aPosition ]
]

{ #category : 'tests' }
WhatwgPatternParserTest >> testABraceEndsThePrefix [

	| parts |
	parts := WhatwgPatternParser partsOf: '/a/{:id}?'.
	self assert: parts first text equals: '/a/'.
	self assert: parts second prefix equals: ''
]

{ #category : 'tests' }
WhatwgPatternParserTest >> testBracesAndModifiersOutOfPlace [

	self assertRefused: '/{a' at: 4.
	self assertRefused: '/a}' at: 3.
	self assertRefused: '/{a{b}}' at: 4.
	self assertRefused: '/+' at: 2
]

{ #category : 'tests' }
WhatwgPatternParserTest >> testCanonicalStrings [

	self assertPath: '/a/{:id}' becomes: '/a/{:id}'.
	self assertPath: '/{a}/b' becomes: '/a/b'.
	self assertPath: '/{a}?/b' becomes: '/{a}?/b'.
	self assertPath: '/(.*)' becomes: '/*'.
	self assertPath: '/:id([^\/]+?)' becomes: '/:id'.
	self assertPath: '/:id{b}' becomes: '{/:id}b'.
	self assertPath: '/a/../b' becomes: '/b'.
	self assertPath: (self unicode: '/caf\u00E9') becomes: '/caf%C3%A9'.
	self assertPath: '/a\:b' becomes: '/a\:b'
]

{ #category : 'tests' }
WhatwgPatternParserTest >> testNumbersOfTheGroupsWithoutName [

	| parts |
	parts := WhatwgPatternParser partsOf: '/*/:a/(b)/*'.
	self assert: (parts collect: [ :each | each name ] as: Array) equals: #( '0' 'a' '1' '2' )
]

{ #category : 'tests' }
WhatwgPatternParserTest >> testSameNameTwice [

	self assertRefused: '/:a/:a' at: 5
]

{ #category : 'tests' }
WhatwgPatternParserTest >> testTextIsEncodedBetweenTheGroups [

	self assertPath: '/a b/:id/c d' becomes: '/a%20b/:id/c%20d'
]

{ #category : 'tests' }
WhatwgPatternParserTest >> testThePrefixOfAGroup [
	"In a path the / before a group belongs to it, so an optional group takes the / with it."

	| parts |
	parts := WhatwgPatternParser partsOf: '/a/:id?'.
	self assert: parts size equals: 2.
	self assert: parts first text equals: '/a'.
	self assert: parts second name equals: 'id'.
	self assert: parts second prefix equals: '/'.
	self assert: parts second modifier equals: '?'
]
