"
I test the patterns as a program uses them.
"
Class {
	#name : 'WhatwgUrlPatternTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Pattern-Tests',
	#package : 'WhatwgUrl-Pattern-Tests'
}

{ #category : 'private' }
WhatwgUrlPatternTest >> path: aString [

	^ WhatwgUrlPattern from: { (#pathname -> aString) } asDictionary
]

{ #category : 'tests - match' }
WhatwgUrlPatternTest >> testAnAddressThatIsNotValid [
	"It matches nothing, not even the pattern that matches everything. It is no error."

	| all |
	all := WhatwgUrlPattern from: Dictionary new.
	self assert: (all test: 'https://example.com').
	self deny: (all test: 'https://a b/').
	self deny: (all test: '/a').
	self deny: (all test: '/a' base: 'nowhere').
	self assert: (all exec: 'https://a b/') isNil.
	self should: [ all test: Dictionary new base: 'https://example.com' ] raise: WhatwgUrlPatternError
]

{ #category : 'tests' }
WhatwgUrlPatternTest >> testAnErrorInTheBaseHasNoPlace [
	"The host of the base is right for its scheme, but a pattern has the host of an address of the web."

	self
		should: [ WhatwgUrlPattern from: { (#baseURL -> 'foo://%host/a') } asDictionary ]
		raise: WhatwgUrlPatternError
		withExceptionDo: [ :error |
				self assert: error component equals: #hostname.
				self assert: error input isNil.
				self assert: error position isNil.
				self assert: (error messageText includesSubstring: 'hostname') ]
]

{ #category : 'tests - construction' }
WhatwgUrlPatternTest >> testBase [

	self assert: (WhatwgUrlPattern from: '/b/:id' base: 'https://example.com/a') hostname equals: 'example.com'.
	self should: [ WhatwgUrlPattern from: '/b/:id' ] raise: WhatwgUrlPatternError.
	self should: [ WhatwgUrlPattern from: '/b' base: 'nowhere' ] raise: WhatwgUrlPatternError.
	self should: [ WhatwgUrlPattern from: Dictionary new base: 'https://example.com' ] raise: WhatwgUrlPatternError
]

{ #category : 'tests - construction' }
WhatwgUrlPatternTest >> testComponents [

	| pattern |
	pattern := WhatwgUrlPattern from: 'https://*.example.com/:id'.
	self assert: pattern protocol equals: 'https'.
	self assert: pattern username equals: '*'.
	self assert: pattern password equals: '*'.
	self assert: pattern hostname equals: '*.example.com'.
	self assert: pattern port equals: ''.
	self assert: pattern pathname equals: '/:id'.
	self assert: pattern search equals: '*'.
	self assert: pattern hashPart equals: '*'
]

{ #category : 'tests' }
WhatwgUrlPatternTest >> testDotsThatRemoveTheBeginningOfAPiece [
	"The piece of a path is read after two characters that the standard adds. Two dots can remove them."

	| pattern |
	self should: [ WhatwgUrlPattern from: { (#pathname -> '{a/..}?x') } asDictionary ] raise: WhatwgUrlPatternError.
	pattern := WhatwgUrlPattern from: { (#pathname -> '*') } asDictionary.
	self deny: (pattern test: { (#pathname -> 'a/..') } asDictionary).
	self assert: (pattern exec: { (#pathname -> 'a/../b') } asDictionary) pathname input equals: ''.
	self assert: (pattern exec: { (#pathname -> '../b') } asDictionary) pathname input equals: '../b'
]

{ #category : 'tests - construction' }
WhatwgUrlPatternTest >> testErrorSaysWhere [

	self should: [ WhatwgUrlPattern from: 'https://example.com/([a-z)' ] raise: WhatwgUrlPatternError withExceptionDo: [ :error |
			self assert: error component equals: #pathname.
			self assert: error input equals: 'https://example.com/([a-z)'.
			self assert: (error position between: 21 and: 26).
			self assert: (error messageText includesSubstring: error position printString).
			self assert: (error messageText includesSubstring: error reason) ]
]

{ #category : 'tests - match' }
WhatwgUrlPatternTest >> testGroupsByNameOrNumber [

	| match |
	match := ((self path: '/:a/*') exec: 'https://example.com/b/c') pathname.
	self assert: (match at: 'a') equals: 'b'.
	self assert: (match at: #a) equals: 'b'.
	self assert: (match at: 0) equals: 'c'.
	self assert: (match at: '0') equals: 'c'.
	self assertCollection: match groups keys hasSameElements: #( 'a' '0' ).
	self assert: (match at: 'z' ifAbsent: [ 1 ]) equals: 1.
	self should: [ match at: 'z' ] raise: KeyNotFound
]

{ #category : 'tests - match' }
WhatwgUrlPatternTest >> testIgnoringCase [
	"Only the path, the search and the hash can ignore the case. A scheme and a domain are in lower case already."

	| pattern |
	pattern := WhatwgUrlPattern from: 'https://example.com/Tea?Q=*' ignoreCase: true.
	self assert: (pattern test: 'https://EXAMPLE.com/tEA?q=1').
	self deny: ((WhatwgUrlPattern from: 'https://example.com/Tea') test: 'https://example.com/tea').
	self deny: ((WhatwgUrlPattern from: 'https\://Me@example.com' ignoreCase: true) test: 'https://me@example.com')
]

{ #category : 'tests - match' }
WhatwgUrlPatternTest >> testInputs [

	| dictionary |
	dictionary := { ('pathname' -> '/a') } asDictionary.
	self assert: ((self path: '/a') exec: dictionary) inputs asArray equals: { dictionary }.
	self assert: ((self path: '/a') exec: 'a' base: 'https://example.com') inputs asArray equals: #( 'a' 'https://example.com' ).
	self assert: ((self path: '/a') test: (WhatwgUrl fromString: 'https://example.com/a'))
]

{ #category : 'tests - match' }
WhatwgUrlPatternTest >> testInternationalHostname [

	| pattern |
	pattern := WhatwgUrlPattern from: (self unicode: 'https://caf\u00E9.example/*').
	self assert: (pattern test: (self unicode: 'https://CAFE\u0301.example/a')).
	self assert: (pattern test: 'https://xn--caf-dma.example/a')
]

{ #category : 'tests' }
WhatwgUrlPatternTest >> testPrintString [

	self assert: ((WhatwgUrlPattern from: 'https://example.com/:id') printString includesSubstring: '/:id').
	self assert: (((self path: '/:id') exec: 'https://example.com/a') printString includesSubstring: 'pathname id=')
]

{ #category : 'tests - match' }
WhatwgUrlPatternTest >> testRepeatedGroups [

	| pattern |
	pattern := self path: '/files/:path+'.
	self assert: ((pattern exec: 'https://example.com/files/a/b') pathname at: 'path') equals: 'a/b'.
	self deny: (pattern test: 'https://example.com/files').
	self assert: (((self path: '/files/:path*') exec: 'https://example.com/files') pathname at: 'path') isNil
]

{ #category : 'tests - match' }
WhatwgUrlPatternTest >> testSeparatorsStayEncoded [

	self assert: (((self path: '/:id') exec: 'https://example.com/a%2Fb') pathname at: 'id') equals: 'a%2Fb'.
	self assert: (((self path: '/:id') exec: 'https://example.com/%252f') pathname at: 'id') equals: '%252f'.
	self deny: ((self path: '/:id') test: 'https://example.com/a/b').
	self deny: ((self path: '/a%2Fb') test: 'https://example.com/a%2fb')
]

{ #category : 'tests - match' }
WhatwgUrlPatternTest >> testThreeOutcomesOfAGroup [
	"No match, a group that took no part, and a group with an empty string are three things."

	self assert: ((self path: '/a/:id') exec: 'https://example.com/a') isNil.
	self assert: (((self path: '/a/:id?') exec: 'https://example.com/a') pathname at: 'id') isNil.
	self assert: (((self path: '/a/*') exec: 'https://example.com/a/') pathname at: 0) equals: ''
]
