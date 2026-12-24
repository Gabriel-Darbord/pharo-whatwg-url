"
I test WhatwgOrigin.
"
Class {
	#name : 'WhatwgOriginTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'tests' }
WhatwgOriginTest >> origin: aString [

	^ (WhatwgUrl fromString: aString) origin
]

{ #category : 'tests' }
WhatwgOriginTest >> testBlob [

	self assert: (self origin: 'blob:https://x:1/a') asString equals: 'https://x:1'
]

{ #category : 'tests' }
WhatwgOriginTest >> testEquality [

	self assert: (self origin: 'https://x:443/a') equals: (self origin: 'https://X/b').
	self assert: (self origin: 'https://x:443/a') hash equals: (self origin: 'https://X/b') hash.
	self deny: (self origin: 'https://x') equals: (self origin: 'http://x').
	self deny: (self origin: 'https://x') equals: (self origin: 'https://x:1').
	self deny: (self origin: 'https://x') equals: (self origin: 'https://y')
]

{ #category : 'tests' }
WhatwgOriginTest >> testIsSameOriginAs [

	| url file |
	url := WhatwgUrl fromString: 'https://x/a'.
	self assert: (url isSameOriginAs: (WhatwgUrl fromString: 'https://x/b')).
	self deny: (url isSameOriginAs: (WhatwgUrl fromString: 'https://y/a')).
	file := WhatwgUrl fromString: 'file:///a'.
	self deny: (file isSameOriginAs: file)
]

{ #category : 'tests' }
WhatwgOriginTest >> testOpaque [

	#( 'data:,x' 'file:///a' 'mailto:a@b' 'git://x/' 'blob:x' 'blob:ftp://x/a' ) do: [ :each |
			| origin |
			origin := self origin: each.
			self assert: origin isOpaque.
			self assert: origin asString equals: 'null'.
			self assert: origin equals: origin.
			self deny: origin equals: (self origin: each) ]
]

{ #category : 'tests' }
WhatwgOriginTest >> testParts [

	| origin |
	origin := self origin: 'https://user@Example.org:8080/a?b'.
	self assert: origin scheme equals: 'https'.
	self assert: origin host asString equals: 'example.org'.
	self assert: origin port equals: 8080.
	self assert: origin asString equals: 'https://example.org:8080'.
	self deny: origin isOpaque
]
