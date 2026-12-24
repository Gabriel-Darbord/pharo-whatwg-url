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
WhatwgRegExpLimitTest >> deny: aPattern matchesLetters: aCount [
	"The pattern has no regular expression, so an answer must come."

	| pattern |
	pattern := WhatwgUrlPattern from: { (#pathname -> aPattern) } asDictionary.
	self deny: pattern hasRegExpGroups.
	self deny: (pattern test: 'https://a/' , (String new: aCount withAll: $a))
]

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
WhatwgRegExpLimitTest >> testManyPartsAndALongAddress [
	"The steps grow with the length of the address and with the number of the parts, and so does the limit."

	self deny: '/' , ('{a}?*' repeat: 16) , 'z' matchesLetters: 100000.
	self deny: '/' , ('*a' repeat: 24) , 'z' matchesLetters: 100000.
	self deny: '/' , ('*a' repeat: 64) , 'z' matchesLetters: 5000
]

{ #category : 'tests' }
WhatwgRegExpLimitTest >> testManyPartsOfEachKind [

	#( '{a}?' '{a}*' '{a}+' '{aa}?' '*a' '{*}*' '{*a}+' '{a*a}*' ) do: [ :each |
		self deny: '/' , (each repeat: 40) , '*z' matchesLetters: 2000 ]
]

{ #category : 'tests' }
WhatwgRegExpLimitTest >> testOptionalLettersAreRemembered [
	"Each letter doubled the steps when the engine forgot where a repeat with a maximum had started."

	self deny: ((WhatwgRegExp on: '^(?:a?){60}b$') matches: (self letters: 60)).
	self deny: ((WhatwgRegExp on: '^' , ('a?' repeat: 60) , '.*b$') matches: (self letters: 60)).
	self deny: ((WhatwgRegExp on: '^' , ('a{0,3}?' repeat: 60) , '.*b$') matches: (self letters: 60)).
	self assert: ((WhatwgRegExp on: '^' , ('a?' repeat: 60) , '(a*)$') groupsOf: (String new: 61 withAll: $a)) equals: #( 'a' )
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

{ #category : 'tests' }
WhatwgRegExpLimitTest >> testTheLimitGrowsWithTheStates [
	"There is no place for the states of the last one, so nothing says that its steps end."

	self assert: (WhatwgRegExpMatcher stepLimitFor: 1000 states: nil) equals: 1100000.
	self assert: (WhatwgRegExpMatcher stepLimitFor: 1000 states: 3) equals: 1100000.
	self assert: (WhatwgRegExpMatcher stepLimitFor: 1000 states: 50) equals: 1500000.
	self assert: (WhatwgRegExpMatcher stepLimitFor: 1000 states: 16000) equals: 1100000
]
