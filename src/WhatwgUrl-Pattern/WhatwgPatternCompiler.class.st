"
I make the eight components of a pattern from what a WhatwgPatternInit holds. I choose how each of them is read: what separates the parts of its groups, how its text is written in the canonical form, and whether it can ignore the case.

```
(WhatwgPatternCompiler componentsOf: (WhatwgPatternConstructorParser parse: 'https://example.com:443/*') ignoringCase: false) fifth pattern >>> ''
```

The protocol comes first, because the path is written in another way when no special scheme can match.
"
Class {
	#name : 'WhatwgPatternCompiler',
	#superclass : 'Object',
	#instVars : [
		'init',
		'strings',
		'isIgnoringCase'
	],
	#category : 'WhatwgUrl-Pattern-Pattern',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Pattern'
}

{ #category : 'compiling' }
WhatwgPatternCompiler class >> componentsOf: anInit ignoringCase: aBoolean [

	^ (self new setInit: anInit isIgnoringCase: aBoolean) components
]

{ #category : 'private' }
WhatwgPatternCompiler >> caseOptions [

	^ WhatwgPatternOptions default ignoresCase: isIgnoringCase
]

{ #category : 'private' }
WhatwgPatternCompiler >> compile: aName options: options encoder: aBlock [
	"Without a pattern, a component can be anything."

	^ WhatwgPatternComponent
		  name: aName
		  pattern: (strings at: aName ifAbsent: [ '*' ])
		  encoder: aBlock
		  options: options
		  location: (init locationOf: aName)
]

{ #category : 'compiling' }
WhatwgPatternCompiler >> components [

	| protocol |
	self removeDefaultPort.
	protocol := self compile: #protocol options: WhatwgPatternOptions default encoder: [ :text | WhatwgPatternCanonicalizer protocol: text ].
	^ {
		  protocol.
		  (self compile: #username options: WhatwgPatternOptions default encoder: [ :text | WhatwgPatternCanonicalizer username: text ]).
		  (self compile: #password options: WhatwgPatternOptions default encoder: [ :text | WhatwgPatternCanonicalizer password: text ]).
		  self hostname.
		  (self compile: #port options: WhatwgPatternOptions default encoder: [ :text | WhatwgPatternCanonicalizer port: text ]).
		  (self pathnameAfter: protocol).
		  (self compile: #search options: self caseOptions encoder: [ :text | WhatwgPatternCanonicalizer search: text ]).
		  (self compile: #hash options: self caseOptions encoder: [ :text | WhatwgPatternCanonicalizer hash: text ]) }
]

{ #category : 'private' }
WhatwgPatternCompiler >> hasIpv6Hostname [
	"Standard, hostname pattern is an IPv6 address."

	| hostname |
	hostname := strings at: #hostname ifAbsent: [ ^ false ].
	^ hostname size >= 2 and: [ #( '[' '{[' '\[' ) anySatisfy: [ :each | hostname beginsWith: each ] ]
]

{ #category : 'private' }
WhatwgPatternCompiler >> hostname [

	^ self
		  compile: #hostname
		  options: WhatwgPatternOptions hostname
		  encoder: (self hasIpv6Hostname
				   ifTrue: [ [ :text | WhatwgPatternCanonicalizer ipv6Hostname: text ] ]
				   ifFalse: [ [ :text | WhatwgPatternCanonicalizer hostname: text ] ])
]

{ #category : 'private' }
WhatwgPatternCompiler >> pathnameAfter: aProtocolComponent [

	aProtocolComponent matchesSpecialScheme ifTrue: [
		^ self
			  compile: #pathname
			  options: (WhatwgPatternOptions pathname ignoresCase: isIgnoringCase)
			  encoder: [ :text | WhatwgPatternCanonicalizer pathname: text ] ].
	^ self compile: #pathname options: self caseOptions encoder: [ :text | WhatwgPatternCanonicalizer opaquePathname: text ]
]

{ #category : 'private' }
WhatwgPatternCompiler >> removeDefaultPort [
	"In a canonical address, the default port of a special scheme is not written."

	| protocol |
	protocol := strings at: #protocol ifAbsent: [ ^ self ].
	(WhatwgUrl defaultPortOf: protocol) ifNotNil: [ :port |
		(strings at: #port ifAbsent: [ nil ]) = port printString ifTrue: [ strings at: #port put: '' ] ]
]

{ #category : 'initialization' }
WhatwgPatternCompiler >> setInit: anInit isIgnoringCase: aBoolean [

	init := anInit.
	isIgnoringCase := aBoolean.
	strings := anInit process
]
