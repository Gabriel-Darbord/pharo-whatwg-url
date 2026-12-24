"
I hold the components of a pattern as the caller gave them, and complete them as the standard says in ""process a URLPatternInit"": they lose their separators, and the address in `baseURL` gives those that are missing.

```
(WhatwgPatternInit from: { 'pathname' -> 'b' . 'baseURL' -> 'https://example.com/a/c' } asDictionary) process at: #pathname >>> '/a/b'
```

For each component I remember its place in the text of the caller. So an error in it has the right position. My subclass WhatwgPatternInput does the same for an address to match.
"
Class {
	#name : 'WhatwgPatternInit',
	#superclass : 'Object',
	#instVars : [
		'values',
		'locations',
		'result',
		'base'
	],
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'constants' }
WhatwgPatternInit class >> componentNames [

	^ #( #protocol #username #password #hostname #port #pathname #search #hash )
]

{ #category : 'components' }
WhatwgPatternInit class >> componentsOf: aUrl [
	"Answer the components of aUrl in the order of their names. The pattern sees an empty string for what an address does not have."

	^ {
		  aUrl scheme.
		  aUrl username.
		  aUrl password.
		  aUrl hostname.
		  (aUrl portNumber
			   ifNil: [ '' ]
			   ifNotNil: [ :port | port printString ]).
		  aUrl pathname.
		  (aUrl query ifNil: [ '' ]).
		  (aUrl fragment ifNil: [ '' ]) }
]

{ #category : 'instance creation' }
WhatwgPatternInit class >> from: aDictionary [
	"The keys are the names of the components and baseURL, as symbols or strings. As in JavaScript, another key means nothing. A key whose value is nil is not there."

	| init |
	init := self new.
	aDictionary keysAndValuesDo: [ :key :value |
		value ifNotNil: [ (self componentNames , #( #baseURL ) detect: [ :each | each = key asString ] ifNone: [ nil ]) ifNotNil: [ :name |
				| text |
				text := WhatwgUtf8Encoding scalarValueString: value asString.
				init at: name put: text location: (WhatwgPatternLocation component: name text: text offset: 0) ] ] ].
	^ init
]

{ #category : 'processing' }
WhatwgPatternInit >> addDefaults [
	"A component of a pattern that is missing stays so: the pattern gives it a star."
]

{ #category : 'accessing' }
WhatwgPatternInit >> at: aName [

	^ values at: aName
]

{ #category : 'accessing' }
WhatwgPatternInit >> at: aName put: aString location: aLocation [

	values at: aName put: aString.
	locations at: aName put: aLocation
]

{ #category : 'base' }
WhatwgPatternInit >> escapeBase: aString [
	"A special character in the base stands for itself."

	^ WhatwgPatternParser escape: aString
]

{ #category : 'testing' }
WhatwgPatternInit >> includes: aName [

	^ values includesKey: aName
]

{ #category : 'base' }
WhatwgPatternInit >> inherit [
	"Each component comes from the base until one that is given: what is more to the right belongs to that one."

	self inherit: #( #protocol #hostname #port #pathname #search #hash )
]

{ #category : 'base' }
WhatwgPatternInit >> inherit: someNames [

	| fromBase |
	fromBase := self class componentsOf: base.
	someNames do: [ :each |
		(values includesKey: each) ifTrue: [ ^ self ].
		result at: each put: (self escapeBase: (fromBase at: (self class componentNames indexOf: each))) ]
]

{ #category : 'initialization' }
WhatwgPatternInit >> initialize [

	super initialize.
	values := IdentityDictionary new.
	locations := IdentityDictionary new
]

{ #category : 'base' }
WhatwgPatternInit >> isAbsolutePathname: aString [

	^ #( '/' '\/' '{/' ) anySatisfy: [ :each | aString beginsWith: each ]
]

{ #category : 'base' }
WhatwgPatternInit >> joinPathname: aString [
	"A relative path goes after the last slash of the path of the base."

	| path |
	(base isNil or: [ base hasOpaquePath or: [ self isAbsolutePathname: aString ] ]) ifTrue: [ ^ aString ].
	path := self escapeBase: base pathname.
	path := path copyFrom: 1 to: (path lastIndexOf: $/).
	locations at: #pathname put: ((locations at: #pathname) movedBy: path size negated).
	^ path , aString
]

{ #category : 'accessing' }
WhatwgPatternInit >> locationOf: aName [
	"What the caller did not give has no place in a text."

	^ locations at: aName ifAbsent: [ WhatwgPatternLocation component: aName text: nil offset: 0 ]
]

{ #category : 'processing' }
WhatwgPatternInit >> process [
	"Answer the components after the changes, by name. Answer nil when the base cannot be read."

	| protocol |
	result := IdentityDictionary new.
	self addDefaults.
	values at: #baseURL ifPresent: [ :text |
		base := self readBase: text.
		base ifNil: [ ^ nil ].
		self inherit ].
	self process: #protocol with: [ :value | self processProtocol: value ].
	self process: #username with: [ :value | self processUsername: value ].
	self process: #password with: [ :value | self processPassword: value ].
	self process: #hostname with: [ :value | self processHostname: value ].
	protocol := result at: #protocol ifAbsent: [ '' ].
	self process: #port with: [ :value | self processPort: value protocol: protocol ].
	self process: #pathname with: [ :value | self processPathname: (self joinPathname: value) protocol: protocol ].
	self process: #search with: [ :value | self processSearch: (self removePrefix: '?' from: value at: #search) ].
	self process: #hash with: [ :value | self processHash: (self removePrefix: '#' from: value at: #hash) ].
	^ result
]

{ #category : 'processing' }
WhatwgPatternInit >> process: aName with: aBlock [

	values at: aName ifPresent: [ :value | result at: aName put: (aBlock value: value) ]
]

{ #category : 'components' }
WhatwgPatternInit >> processHash: aString [

	^ aString
]

{ #category : 'components' }
WhatwgPatternInit >> processHostname: aString [

	^ aString
]

{ #category : 'components' }
WhatwgPatternInit >> processPassword: aString [

	^ aString
]

{ #category : 'components' }
WhatwgPatternInit >> processPathname: aString protocol: aProtocol [

	^ aString
]

{ #category : 'components' }
WhatwgPatternInit >> processPort: aString protocol: aProtocol [

	^ aString
]

{ #category : 'components' }
WhatwgPatternInit >> processProtocol: aString [

	^ aString withoutSuffix: ':'
]

{ #category : 'components' }
WhatwgPatternInit >> processSearch: aString [

	^ aString
]

{ #category : 'components' }
WhatwgPatternInit >> processUsername: aString [

	^ aString
]

{ #category : 'base' }
WhatwgPatternInit >> readBase: aString [

	^ (WhatwgUrl parse: aString) ifNil: [ (locations at: #baseURL) fail: 'it is not a valid absolute address' at: 1 ]
]

{ #category : 'private' }
WhatwgPatternInit >> removePrefix: aPrefix from: aString at: aName [

	(aString beginsWith: aPrefix) ifFalse: [ ^ aString ].
	locations at: aName put: ((locations at: aName) movedBy: aPrefix size).
	^ aString allButFirst: aPrefix size
]
