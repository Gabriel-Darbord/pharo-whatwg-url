"
I test that no regular expression takes a time without a limit: a match that fails after many ways ends, or says that it takes too long.
"
Class {
	#name : 'WhatwgRegExpLimitTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Pattern-Tests',
	#package : 'WhatwgUrl-Pattern-Tests'
}

{ #category : 'private' }
WhatwgRegExpLimitTest >> letters: aCount [
	"Letters that match until the last character."

	^ (String new: aCount withAll: $a) , '!'
]

{ #category : 'tests' }
WhatwgRegExpLimitTest >> testARightAnswerAfterManyWays [

	| text |
	text := (String new: 5000 withAll: $a) , 'b'.
	self assert: ((WhatwgRegExp on: '^(a|a)*(b)$') groupsOf: text) equals: #( 'a' 'b' )
]

{ #category : 'tests' }
WhatwgRegExpLimitTest >> testRepeatsInsideRepeats [
	"An engine that only goes back needs 2 ** 5000 steps here."

	#( '^(a+)+$' '^(a|a)*$' '^(a|aa)+$' '^(?:a*)*b$' '^(a+?)+?$' '^(?:a?){20}a{20}$' ) do: [ :each |
		self deny: ((WhatwgRegExp on: each) matches: (self letters: 5000)) ]
]

{ #category : 'tests' }
WhatwgRegExpLimitTest >> testSeveralWildcards [

	self deny: ((WhatwgRegExp on: '^(.*)a(.*)b(.*)c$') matches: (self letters: 5000))
]

{ #category : 'tests' }
WhatwgRegExpLimitTest >> testTheLimit [
	"A state with a back reference depends on what the groups hold, so it cannot be remembered. The answer is not known, and an error says it."

	self should: [ (WhatwgRegExp on: '^(a*)*\1b$') matches: (self letters: 5000) ] raise: WhatwgRegExpLimitError
]
