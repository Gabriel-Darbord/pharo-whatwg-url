"
I test how a pattern string is cut into tokens, and the places of the errors.
"
Class {
	#name : 'WhatwgPatternTokenizerTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Pattern-Tests',
	#package : 'WhatwgUrl-Pattern-Tests'
}

{ #category : 'private' }
WhatwgPatternTokenizerTest >> assert: aString failsAt: aPosition [
	"With a location an error is signalled. Without one, the constructor string parser goes on, and the character is a token of its own."

	self
		should: [
		WhatwgPatternTokenizer tokensOf: aString location: (WhatwgPatternLocation component: #pathname text: aString offset: 0) ]
		raise: WhatwgUrlPatternError
		withExceptionDo: [ :error | self assert: error position equals: aPosition ].
	self assert: ((self typesOf: aString) includes: #invalidChar)
]

{ #category : 'tests' }
WhatwgPatternTokenizerTest >> testEmptyString [

	self assert: (self typesOf: '') equals: #( #end )
]

{ #category : 'tests' }
WhatwgPatternTokenizerTest >> testEscapeWithoutCharacter [

	self assert: 'a\' failsAt: 2.
	self assert: '(a\' failsAt: 3
]

{ #category : 'tests' }
WhatwgPatternTokenizerTest >> testEveryType [

	self
		assert: (self typesOf: 'a:b(c){\d}*?+')
		equals: #( #char #name #regexp #open #escapedChar #close #asterisk #otherModifier #otherModifier #end )
]

{ #category : 'tests' }
WhatwgPatternTokenizerTest >> testGroupsInsideARegularExpression [

	self assert: (WhatwgPatternTokenizer tokensOf: '(a(?:b)\))') first value equals: 'a(?:b)\)'.
	self assert: '(a(b))' failsAt: 3.
	self assert: '(?:a)' failsAt: 2.
	self assert: '(a' failsAt: 1.
	self assert: '()' failsAt: 1
]

{ #category : 'tests' }
WhatwgPatternTokenizerTest >> testNamesAreIdentifiersOfUnicode [

	| name |
	name := self unicode: 'caf\u00E9_$1'.
	self assert: (WhatwgPatternTokenizer tokensOf: ':' , name , '-x') first value equals: name.
	self assert: ':1' failsAt: 1.
	self assert: ':' failsAt: 1.
	self assert: ': a' failsAt: 1
]

{ #category : 'tests' }
WhatwgPatternTokenizerTest >> testRegularExpressionsAreInAscii [

	self assert: (self unicode: '(\u00E9)') failsAt: 2.
	self assert: (self unicode: '(\\u00E9)') failsAt: 3
]

{ #category : 'tests' }
WhatwgPatternTokenizerTest >> testValuesAndPlaces [

	| tokens |
	tokens := WhatwgPatternTokenizer tokensOf: '/:id(\d+)\:'.
	self assert: (tokens collect: [ :each | each value ] as: Array) equals: #( '/' 'id' '\d+' ':' '' ).
	self assert: (tokens collect: [ :each | each index ] as: Array) equals: #( 1 2 5 10 12 )
]

{ #category : 'private' }
WhatwgPatternTokenizerTest >> typesOf: aString [

	^ (WhatwgPatternTokenizer tokensOf: aString) collect: [ :each | each type ] as: Array
]
