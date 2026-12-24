"
I test the dictionaries: what a base gives to them, and how the components become canonical, for a pattern and for an address.
"
Class {
	#name : 'WhatwgPatternInitTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Pattern-Tests',
	#package : 'WhatwgUrl-Pattern-Tests'
}

{ #category : 'private' }
WhatwgPatternInitTest >> input: associations [

	^ (WhatwgPatternInput from: associations asDictionary) process
]

{ #category : 'private' }
WhatwgPatternInitTest >> pattern: associations [

	^ WhatwgUrlPattern from: associations asDictionary
]

{ #category : 'tests' }
WhatwgPatternInitTest >> testABaseThatIsNotValid [

	self
		should: [ self pattern: { (#baseURL -> 'a') } ]
		raise: WhatwgUrlPatternError
		withExceptionDo: [ :error | self assert: error component equals: #baseURL ]
]

{ #category : 'tests' }
WhatwgPatternInitTest >> testAnInputThatIsNotValid [

	self assert: (self input: { (#port -> 'a') }) isNil.
	self assert: (self input: { (#hostname -> 'a b') }) isNil.
	self assert: (self input: { (#protocol -> '1a') }) isNil.
	self assert: (self input: { (#baseURL -> 'a') }) isNil
]

{ #category : 'tests' }
WhatwgPatternInitTest >> testCredentialsAreInheritedByAnAddressOnly [

	| base |
	base := #baseURL -> 'https://me:secret@example.com/'.
	self assert: (self pattern: { base }) username equals: '*'.
	self assert: ((self input: { base }) at: #username) equals: 'me'
]

{ #category : 'tests' }
WhatwgPatternInitTest >> testDefaultPort [

	self
		assert: (self pattern: {
					 (#protocol -> 'https').
					 (#port -> '443') }) port
		equals: ''.
	self
		assert: (self pattern: {
					 (#protocol -> 'http{s}?').
					 (#port -> '443') }) port
		equals: '443'.
	self
		assert: ((self input: {
					  (#protocol -> 'https').
					  (#port -> '443') }) at: #port)
		equals: ''
]

{ #category : 'tests' }
WhatwgPatternInitTest >> testHostnames [

	self
		assert: (self pattern: { (#hostname -> (self unicode: ':shop.CAF\u00C9.example')) }) hostname
		equals: ':shop.xn--caf-dma.example'.
	self assert: (self pattern: { (#hostname -> '[\:\:AB]') }) hostname equals: '[\:\:ab]'.
	self should: [ self pattern: { (#hostname -> 'a b') } ] raise: WhatwgUrlPatternError
]

{ #category : 'tests' }
WhatwgPatternInitTest >> testInheritanceStopsAtTheFirstComponentGiven [
	"What comes before the components given is taken from the base, what comes after them is not."

	| pattern |
	pattern := self pattern: {
			           (#pathname -> '/b').
			           (#baseURL -> 'https://example.com:8080/a?q#f') }.
	self assert: pattern protocol equals: 'https'.
	self assert: pattern hostname equals: 'example.com'.
	self assert: pattern port equals: '8080'.
	self assert: pattern pathname equals: '/b'.
	self assert: pattern search equals: '*'.
	self assert: pattern hashPart equals: '*'
]

{ #category : 'tests' }
WhatwgPatternInitTest >> testKeys [
	"A string is as good as a symbol, nil says that there is nothing, and another key means nothing, as in JavaScript."

	| pattern |
	pattern := self pattern: {
			           ('pathname' -> '/a').
			           (#search -> nil).
			           ('path' -> '/b') }.
	self assert: pattern pathname equals: '/a'.
	self assert: pattern search equals: '*'
]

{ #category : 'tests' }
WhatwgPatternInitTest >> testLeadingAndTrailingDelimiters [
	"The setters of an address have ? and # before the text, and : after the scheme. Both forms are right."

	| input |
	input := self input: {
			         (#protocol -> 'https:').
			         (#search -> '?a').
			         (#hash -> '#b') }.
	self assert: (input at: #protocol) equals: 'https'.
	self assert: (input at: #search) equals: 'a'.
	self assert: (input at: #hash) equals: 'b'
]

{ #category : 'tests' }
WhatwgPatternInitTest >> testOpaquePath [
	"A path is not opaque when its scheme can be a special one, or when there is none."

	self
		assert: (self pattern: {
					 (#protocol -> 'data').
					 (#pathname -> 'a b/../c') }) pathname
		equals: 'a b/../c'.
	self
		assert: (self pattern: {
					 (#protocol -> '(data|https)').
					 (#pathname -> '/a b/../c') }) pathname
		equals: '/c'
]

{ #category : 'tests' }
WhatwgPatternInitTest >> testRelativePath [

	self
		assert: (self pattern: {
					 (#pathname -> ':id').
					 (#baseURL -> 'https://example.com/a/b') }) pathname
		equals: '/a/:id'.
	self
		assert: ((self input: {
					  (#pathname -> '../c').
					  (#baseURL -> 'https://example.com/a/b') }) at: #pathname)
		equals: '/c'
]

{ #category : 'tests' }
WhatwgPatternInitTest >> testTheBaseOfAPatternIsNoPattern [
	"The characters of the base that mean something in a pattern get a \."

	self assert: (self pattern: { (#baseURL -> 'https://example.com/a+(b)*') }) pathname equals: '/a\+\(b\)\*'
]
