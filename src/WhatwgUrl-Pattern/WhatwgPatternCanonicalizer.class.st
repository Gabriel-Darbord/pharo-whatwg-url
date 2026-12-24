"
I write a part of an address in the form that the URL Standard gives it. The compiler of patterns uses me for the plain text of a pattern, and the match for a component that comes from a dictionary: so both sides are in the same form when they meet.

```
WhatwgPatternCanonicalizer pathname: '/a/../b c' >>> '/b%20c'
```

My messages are the encoding callbacks of the URL Pattern Standard. Each answers a string in ASCII, or nil when the URL Standard refuses the text.
"
Class {
	#name : 'WhatwgPatternCanonicalizer',
	#superclass : 'Object',
	#category : 'WhatwgUrl-Pattern-Pattern',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Pattern'
}

{ #category : 'private' }
WhatwgPatternCanonicalizer class >> dummyUrl [
	"Standard, create a dummy URL."

	^ WhatwgUrl fromString: 'https://dummy.invalid/'
]

{ #category : 'canonicalizing' }
WhatwgPatternCanonicalizer class >> hash: aString [

	aString ifEmpty: [ ^ '' ].
	^ (self parse: aString into: (self dummyUrl setFragment: '') state: #fragmentState) fragment
]

{ #category : 'canonicalizing' }
WhatwgPatternCanonicalizer class >> hostname: aString [

	aString ifEmpty: [ ^ '' ].
	^ (self parse: aString into: self dummyUrl state: #hostnameState) ifNotNil: [ :url | url hostname ]
]

{ #category : 'canonicalizing' }
WhatwgPatternCanonicalizer class >> ipv6Hostname: aString [
	"The groups of a pattern cut the address into pieces, so only its characters can be checked."

	^ (aString allSatisfy: [ :each | '0123456789abcdefABCDEF[]:' includes: each ]) ifTrue: [ aString asLowercase ]
]

{ #category : 'canonicalizing' }
WhatwgPatternCanonicalizer class >> opaquePathname: aString [

	aString ifEmpty: [ ^ '' ].
	^ (self parse: aString into: (self dummyUrl setOpaquePath: '') state: #opaquePathState) ifNotNil: [ :url | url pathname ]
]

{ #category : 'private' }
WhatwgPatternCanonicalizer class >> parse: aString into: aUrl state: aSelector [
	"Answer aUrl after the change, or nil when the parser refuses it."

	| parser |
	parser := WhatwgUrlParser new.
	parser parse: aString into: aUrl state: aSelector.
	^ parser hasFailed ifFalse: [ aUrl ]
]

{ #category : 'canonicalizing' }
WhatwgPatternCanonicalizer class >> password: aString [

	^ WhatwgPercentEncodeSet userinfo encode: aString
]

{ #category : 'canonicalizing' }
WhatwgPatternCanonicalizer class >> pathname: aString [
	"A piece of a path without a slash at its beginning must not get one: the standard puts two characters there and takes them away again. Two dots in the piece can remove these characters, and the standard does not say what is left then. Answer nil, as Node refuses such a piece."

	| isRooted path |
	aString ifEmpty: [ ^ '' ].
	isRooted := aString first = $/.
	path := (self
		         parse: (isRooted
				          ifTrue: [ aString ]
				          ifFalse: [ '/-' , aString ])
		         into: self dummyUrl emptyPath
		         state: #pathStartState) pathname.
	isRooted ifTrue: [ ^ path ].
	^ path size >= 2 ifTrue: [ path allButFirst: 2 ]
]

{ #category : 'canonicalizing' }
WhatwgPatternCanonicalizer class >> port: aString [

	^ self port: aString scheme: ''
]

{ #category : 'canonicalizing' }
WhatwgPatternCanonicalizer class >> port: aString scheme: aScheme [
	"The default port of the scheme becomes an empty string."

	aString ifEmpty: [ ^ '' ].
	^ (self parse: aString into: (self dummyUrl setScheme: aScheme) state: #portState) ifNotNil: [ :url |
		  url portNumber ifNil: [ '' ] ifNotNil: [ :port | port printString ] ]
]

{ #category : 'canonicalizing' }
WhatwgPatternCanonicalizer class >> protocol: aString [

	aString ifEmpty: [ ^ '' ].
	^ (WhatwgUrl parse: aString , '://dummy.invalid/') ifNotNil: [ :url | url scheme ]
]

{ #category : 'canonicalizing' }
WhatwgPatternCanonicalizer class >> search: aString [

	aString ifEmpty: [ ^ '' ].
	^ (self parse: aString into: (self dummyUrl setQuery: '') state: #queryState) query
]

{ #category : 'canonicalizing' }
WhatwgPatternCanonicalizer class >> username: aString [

	^ WhatwgPercentEncodeSet userinfo encode: aString
]
