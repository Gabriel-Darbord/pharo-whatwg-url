"
I test how a pattern string for a whole address is cut into components: which :, ? and # begin the next component, and which are part of a group.
"
Class {
	#name : 'WhatwgPatternConstructorParserTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Pattern-Tests',
	#package : 'WhatwgUrl-Pattern-Tests'
}

{ #category : 'private' }
WhatwgPatternConstructorParserTest >> assert: aString splitsInto: associations [
	"A component that is not in associations must not be there: it is not the same as an empty one."

	| init expected |
	init := WhatwgPatternConstructorParser parse: aString.
	expected := associations asDictionary.
	WhatwgPatternInit componentNames do: [ :each |
			self assert: (init includes: each) equals: (expected includesKey: each).
			expected at: each ifPresent: [ :text | self assert: (init at: each) equals: text ] ]
]

{ #category : 'tests' }
WhatwgPatternConstructorParserTest >> testABraceHidesTheDelimiters [

	self assert: 'https://{sub.}?example.com{:8080}?/a' splitsInto: {
			(#protocol -> 'https').
			(#hostname -> '{sub.}?example.com{:8080}?').
			(#port -> '').
			(#pathname -> '/a') }
]

{ #category : 'tests' }
WhatwgPatternConstructorParserTest >> testEveryComponent [

	self assert: 'https://me\:secret@example.com:8080/a?b#c' splitsInto: {
			(#protocol -> 'https').
			(#username -> 'me').
			(#password -> 'secret').
			(#hostname -> 'example.com').
			(#port -> '8080').
			(#pathname -> '/a').
			(#search -> 'b').
			(#hash -> 'c') }
]

{ #category : 'tests' }
WhatwgPatternConstructorParserTest >> testPlaceOfAnErrorInTheWholeString [

	self should: [ WhatwgUrlPattern from: 'https://example.com/a?b=(' ] raise: WhatwgUrlPatternError withExceptionDo: [ :error |
			self assert: error component equals: #search.
			self assert: error position equals: 25 ]
]

{ #category : 'tests' }
WhatwgPatternConstructorParserTest >> testRelativePatterns [

	self assert: '?a#b' splitsInto: {
			(#search -> 'a').
			(#hash -> 'b') }.
	self assert: '#b' splitsInto: { (#hash -> 'b') }.
	self assert: 'a/b' splitsInto: { (#pathname -> 'a/b') }.
	self assert: '' splitsInto: { (#pathname -> '') }
]

{ #category : 'tests' }
WhatwgPatternConstructorParserTest >> testTheColonsOfIPv6 [

	self assert: 'https://[::1]:80/' splitsInto: {
			(#protocol -> 'https').
			(#hostname -> '[::1]').
			(#port -> '80').
			(#pathname -> '/') }
]

{ #category : 'tests' }
WhatwgPatternConstructorParserTest >> testTheEarlierComponentsAreEmpty [
	"The components before the last one that is there are empty. Those after it can be anything."

	self assert: 'https://example.com/a' splitsInto: {
			(#protocol -> 'https').
			(#hostname -> 'example.com').
			(#port -> '').
			(#pathname -> '/a') }.
	self assert: 'https://example.com' splitsInto: {
			(#protocol -> 'https').
			(#hostname -> 'example.com').
			(#port -> '') }
]

{ #category : 'tests' }
WhatwgPatternConstructorParserTest >> testTheQuestionMarkOfAModifier [
	"After a name, a group or a star, ? is a modifier. Elsewhere, or after a \, it begins the search."

	self assert: '/a/:id?' splitsInto: { (#pathname -> '/a/:id?') }.
	self assert: '/a/(b)?' splitsInto: { (#pathname -> '/a/(b)?') }.
	self assert: '/a{b}?' splitsInto: { (#pathname -> '/a{b}?') }.
	self assert: '/a/*?' splitsInto: { (#pathname -> '/a/*?') }.
	self assert: '/a/:id\?b' splitsInto: {
			(#pathname -> '/a/:id').
			(#search -> 'b') }.
	self assert: '/a?b' splitsInto: {
			(#pathname -> '/a').
			(#search -> 'b') }.
	self assert: '/a/:id??b' splitsInto: {
			(#pathname -> '/a/:id?').
			(#search -> 'b') }
]

{ #category : 'tests' }
WhatwgPatternConstructorParserTest >> testTheSchemeDecidesAboutThePath [
	"After a scheme that is not special and no //, the path is opaque."

	self assert: 'data\:text/*' splitsInto: {
			(#protocol -> 'data').
			(#hostname -> '').
			(#port -> '').
			(#pathname -> 'text/*') }.
	self assert: 'https\:example.com' splitsInto: {
			(#protocol -> 'https').
			(#hostname -> 'example.com').
			(#port -> '') }
]
