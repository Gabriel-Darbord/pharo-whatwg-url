"
I am the files about the class URLPattern that have their own cases, in data/wpt/urlpattern/.

The tests of urlpattern-detached-frame-regexp.html are about a frame of a browser that is gone. There is no frame here: I keep what they ask of the pattern.
"
Class {
	#name : 'WhatwgWptPatternScriptTest',
	#superclass : 'WhatwgWptScriptTest',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'private' }
WhatwgWptPatternScriptTest >> assert: aPatternString in: aName hasRegExpGroups: aBoolean [

	self assert: (self pattern: { (aName -> aPatternString) }) hasRegExpGroups equals: aBoolean
]

{ #category : 'private' }
WhatwgWptPatternScriptTest >> pattern: aDictionary [

	^ WhatwgUrlPattern from: aDictionary asDictionary
]

{ #category : 'tests - constructor' }
WhatwgWptPatternScriptTest >> testConstructorWithUndefined [
	"An argument that is undefined is as if it was not there: an empty dictionary, and no options."

	<wpt: 'urlpattern-constructor.any.js' title: 'Test constructor with undefined'>
	self assert: ((WhatwgUrlPattern from: Dictionary new) test: 'https://example.org/')
]

{ #category : 'tests - regular expressions' }
WhatwgWptPatternScriptTest >> testEmptyRegExpGroup [

	<wpt: 'urlpattern-empty-regexp-group.html' title: 'URLPattern rejects an empty regexp group ''()'' with a TypeError'>
	self should: [ self pattern: { (#pathname -> '()') } ] raise: WhatwgUrlPatternError
]

{ #category : 'tests - credentials' }
WhatwgWptPatternScriptTest >> testExecAnswersPercentEncodedCredentials [

	<wpt: 'urlpattern-should-match-percent-encoded-username-and-password.html' title:
	'exec() should return the percent-encoded username and password'>
	| match |
	match := (self pattern: {
			          (#username -> '*').
			          (#password -> '*') }) exec: 'https://%61:%62@example.com/'.
	self assert: match username input equals: '%61'.
	self assert: match password input equals: '%62'
]

{ #category : 'tests - regular expressions' }
WhatwgWptPatternScriptTest >> testHasRegExpGroups [

	<wpt: 'urlpattern-hasregexpgroups-tests.js' title: ''>
	self deny: (self pattern: #(  )) hasRegExpGroups.
	WhatwgUrlPattern componentNames do: [ :each |
			self assert: '*' in: each hasRegExpGroups: false.
			self assert: ':foo' in: each hasRegExpGroups: false.
			self assert: ':foo?' in: each hasRegExpGroups: false.
			self assert: ':foo(hi)' in: each hasRegExpGroups: true.
			self assert: '(hi)' in: each hasRegExpGroups: true.
			(#( #protocol #port ) includes: each) ifFalse: [
					self assert: 'a-{:hello}-z-*-a' in: each hasRegExpGroups: false.
					self assert: 'a-(hi)-z-(lo)-a' in: each hasRegExpGroups: true ] ].
	self assert: '/a/:foo/:baz?/b/*' in: #pathname hasRegExpGroups: false.
	self assert: '/a/:foo/:baz([a-z]+)?/b/*' in: #pathname hasRegExpGroups: true
]

{ #category : 'tests - regular expressions' }
WhatwgWptPatternScriptTest >> testNamedRegExpGroup [

	<wpt: 'urlpattern-detached-frame-regexp.html' title: 'Named regexp group matches after the owning frame is detached'>
	| pattern match |
	pattern := self pattern: { (#pathname -> '/books/:id(\d+)') }.
	self assert: pattern hasRegExpGroups.
	match := pattern exec: 'https://example.com/books/123'.
	self assert: match pathname input equals: '/books/123'.
	self assert: (match pathname at: 'id') equals: '123'
]

{ #category : 'tests - regular expressions' }
WhatwgWptPatternScriptTest >> testNamedRegExpGroupThatDoesNotMatch [

	<wpt: 'urlpattern-detached-frame-regexp.html' title: 'Non-matching regexp input returns null after the owning frame is detached'>
	self assert: ((self pattern: { (#pathname -> '/books/:id(\d+)') }) exec: 'https://example.com/books/abc') isNil
]

{ #category : 'tests - credentials' }
WhatwgWptPatternScriptTest >> testPasswordIsPercentEncoded [

	<wpt: 'urlpattern-should-match-percent-encoded-username-and-password.html' title:
	'test() should match the percent-encoded password'>
	self assert: ((self pattern: { (#password -> '%62') }) test: 'https://:%62@example.com/').
	self deny: ((self pattern: { (#password -> 'b') }) test: 'https://:%62@example.com/')
]

{ #category : 'tests - regular expressions' }
WhatwgWptPatternScriptTest >> testRegExpGroupThatIsNotEmpty [

	<wpt: 'urlpattern-empty-regexp-group.html' title: 'URLPattern accepts a non-empty regexp group ''(a)'''>
	self assert: (self pattern: { (#pathname -> '(a)') }) pathname equals: '(a)'
]

{ #category : 'tests - regular expressions' }
WhatwgWptPatternScriptTest >> testRegExpGroupWithoutName [

	<wpt: 'urlpattern-detached-frame-regexp.html' title: 'Anonymous regexp group via test() after the owning frame is detached'>
	| pattern |
	pattern := self pattern: { (#pathname -> '/(foo|bar)') }.
	self assert: (pattern test: 'https://example.com/foo').
	self deny: (pattern test: 'https://example.com/baz')
]

{ #category : 'tests - regular expressions' }
WhatwgWptPatternScriptTest >> testRegExpGroupsInSeveralComponents [

	<wpt: 'urlpattern-detached-frame-regexp.html' title:
	'Regexp groups across multiple components after the owning frame is detached'>
	| match |
	match := (self pattern: {
			          (#hostname -> ':sub(.*)\.example\.com').
			          (#pathname -> '/v:version(\d+)/:rest*') }) exec: 'https://api.example.com/v2/users/42'.
	self assert: (match hostname at: 'sub') equals: 'api'.
	self assert: (match pathname at: 'version') equals: '2'.
	self assert: (match pathname at: 'rest') equals: 'users/42'
]

{ #category : 'tests - constructor' }
WhatwgWptPatternScriptTest >> testUnclosedToken [

	<wpt: 'urlpattern-constructor.any.js' title: 'Test unclosed token'>
	#( 'https://example.org/%(' 'https://example.org/%((' '(\' ) do: [ :each |
		self should: [ WhatwgUrlPattern from: each ] raise: WhatwgUrlPatternError ]
]

{ #category : 'tests - credentials' }
WhatwgWptPatternScriptTest >> testUsernameIsPercentEncoded [

	<wpt: 'urlpattern-should-match-percent-encoded-username-and-password.html' title:
	'test() should match the percent-encoded username'>
	self assert: ((self pattern: { (#username -> '%61') }) test: 'https://%61@example.com/').
	self deny: ((self pattern: { (#username -> 'a') }) test: 'https://%61@example.com/')
]
