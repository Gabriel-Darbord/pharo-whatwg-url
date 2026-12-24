"
I test what a pattern says about an address that it does not match.
"
Class {
	#name : 'WhatwgUrlPatternExplanationTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Pattern-Tests',
	#package : 'WhatwgUrl-Pattern-Tests'
}

{ #category : 'private' }
WhatwgUrlPatternExplanationTest >> explain: aString [

	^ (WhatwgUrlPattern from: 'https://example.com/books/:id(\d+)\?q=*') explain: aString
]

{ #category : 'tests' }
WhatwgUrlPatternExplanationTest >> testAnAddressThatIsNotValid [

	| explanation |
	explanation := self explain: 'nowhere'.
	self deny: explanation isValidAddress.
	self deny: explanation isMatch.
	self assert: (explanation printString includesSubstring: 'not valid')
]

{ #category : 'tests' }
WhatwgUrlPatternExplanationTest >> testComponentsThatFail [

	| explanation |
	explanation := self explain: 'http://example.com/books/one?q=a'.
	self deny: explanation isMatch.
	self assert: (explanation failures collect: [ :each | each component ] as: Array) equals: #( #protocol #pathname )
]

{ #category : 'tests' }
WhatwgUrlPatternExplanationTest >> testHowFarThePatternReads [

	| failure |
	failure := (self explain: 'https://example.com/books/12a?q=a') failures first.
	self assert: failure input equals: '/books/12a'.
	self assert: failure pattern equals: '/books/:id(\d+)'.
	self assert: failure readStart equals: '/books/12'.
	self assert: (failure printString includesSubstring: '/books/12')
]

{ #category : 'tests' }
WhatwgUrlPatternExplanationTest >> testMatch [

	| explanation |
	explanation := self explain: 'https://example.com/books/12?q=a'.
	self assert: explanation isMatch.
	self assertEmpty: explanation failures.
	self assert: explanation trials size equals: 8
]
