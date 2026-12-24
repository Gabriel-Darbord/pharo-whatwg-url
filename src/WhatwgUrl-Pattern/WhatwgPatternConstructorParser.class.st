"
I cut a pattern that is written as one address into its eight components, as `https://*.example.com/users/:id`. I am the state machine that the standard calls ""parse a constructor string"".

```
(WhatwgPatternConstructorParser parse: 'https://[::1]:80/a?b') at: #hostname >>> '[::1]'
```

I look for the characters that separate the components, and pass over what is inside a group: the colon of `:id`, those of an IPv6 address and the question mark of `/:id?` separate nothing. A component that is not in the string is not in my result either, except where the standard gives it a value.

I read the tokens and not the characters. `start` is the first token of the current component, and `state` is the message that reads the current token.
"
Class {
	#name : 'WhatwgPatternConstructorParser',
	#superclass : 'Object',
	#instVars : [
		'input',
		'tokens',
		'index',
		'start',
		'isMoved',
		'state',
		'groupDepth',
		'bracketDepth',
		'isSpecial',
		'init'
	],
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'parsing' }
WhatwgPatternConstructorParser class >> parse: aString [
	"Answer a WhatwgPatternInit with the components of aString."

	^ self new
		  setInput: aString;
		  parse
]

{ #category : 'constants' }
WhatwgPatternConstructorParser class >> stateOrder [
	"The states that read something, in the order of an address."

	^ #( #protocolState #authorityState #usernameState #passwordState #hostnameState #portState #pathnameState #searchState
	     #hashState )
]

{ #category : 'changing' }
WhatwgPatternConstructorParser >> addComponentsBefore: aState [
	"A component that is passed over, between those that are there, is empty."

	| from to |
	from := self class stateOrder indexOf: state.
	to := self class stateOrder indexOf: aState.
	#( #hostnameState #pathnameState #searchState ) do: [ :each |
		| component rank |
		component := self componentOf: each.
		rank := self class stateOrder indexOf: each.
		(from < rank and: [ rank < to and: [ (init includes: component) not ] ]) ifTrue: [
			self
				put: ((component == #pathname and: [ isSpecial ])
						 ifTrue: [ '/' ]
						 ifFalse: [ '' ])
				at: component ] ]
]

{ #category : 'states' }
WhatwgPatternConstructorParser >> authorityState [

	(self isNext: '@') ifTrue: [ ^ self rewindTo: #usernameState ].
	((self isNext: '/') or: [ self isSearchPrefix or: [ self isHashPrefix ] ]) ifTrue: [ self rewindTo: #hostnameState ]
]

{ #category : 'changing' }
WhatwgPatternConstructorParser >> changeTo: aState skipping: anInteger [
	"Keep the component that ends here, and begin another one after anInteger tokens."

	(self componentOf: state) ifNotNil: [ :component |
		init at: component put: self componentString location: (self locationOf: component) ].
	(state == #initState or: [ aState == #doneState ]) ifFalse: [ self addComponentsBefore: aState ].
	state := aState.
	index := index + anInteger.
	start := index.
	isMoved := true
]

{ #category : 'private' }
WhatwgPatternConstructorParser >> componentOf: aState [
	"Answer nil when aState reads no component."

	| position |
	position := #( #protocolState #usernameState #passwordState #hostnameState #portState #pathnameState #searchState #hashState )
		            indexOf: aState.
	^ position = 0 ifFalse: [
		  #( #protocol #username #password #hostname #port #pathname #search #hash ) at: position ]
]

{ #category : 'private' }
WhatwgPatternConstructorParser >> componentString [

	^ input copyFrom: (tokens at: (start min: tokens size)) index to: (tokens at: index) index - 1
]

{ #category : 'private' }
WhatwgPatternConstructorParser >> hasSpecialProtocol [
	"Standard, compute protocol matches a special scheme flag."

	^ (WhatwgPatternComponent protocol: self componentString location: (self locationOf: #protocol)) matchesSpecialScheme
]

{ #category : 'states' }
WhatwgPatternConstructorParser >> hashState [
	"All the rest is in the hash."
]

{ #category : 'states' }
WhatwgPatternConstructorParser >> hostnameState [
	"The colons between the brackets of an IPv6 address do not begin a port."

	(self isNext: '[') ifTrue: [ ^ bracketDepth := bracketDepth + 1 ].
	(self isNext: ']') ifTrue: [ ^ bracketDepth := bracketDepth - 1 ].
	((self isNext: ':') and: [ bracketDepth = 0 ]) ifTrue: [ ^ self changeTo: #portState skipping: 1 ].
	self portState
]

{ #category : 'states' }
WhatwgPatternConstructorParser >> initState [

	(self isNext: ':') ifTrue: [ self rewindTo: #protocolState ]
]

{ #category : 'tokens' }
WhatwgPatternConstructorParser >> is: aString at: anIndex [
	"Is the token at anIndex the character aString, without a meaning for the pattern? After the last token, I look at the last one."

	^ (tokens at: (anIndex min: tokens size)) isPlain: aString
]

{ #category : 'tokens' }
WhatwgPatternConstructorParser >> isHashPrefix [

	^ self isNext: '#'
]

{ #category : 'tokens' }
WhatwgPatternConstructorParser >> isNext: aString [

	^ self is: aString at: index
]

{ #category : 'tokens' }
WhatwgPatternConstructorParser >> isSearchPrefix [
	"A question mark after a group is a modifier: it makes the group optional."

	(self isNext: '?') ifTrue: [ ^ true ].
	(tokens at: index) value = '?' ifFalse: [ ^ false ].
	^ index = 1 or: [ (tokens at: index - 1) canHaveModifier not ]
]

{ #category : 'private' }
WhatwgPatternConstructorParser >> locationOf: aComponent [

	^ WhatwgPatternLocation component: aComponent text: input offset: (tokens at: (start min: tokens size)) index - 1
]

{ #category : 'parsing' }
WhatwgPatternConstructorParser >> parse [
	"A change of state chooses the next token itself. Without one, it is the token after this one."

	[ state == #doneState ] whileFalse: [
		isMoved := false.
		self readToken.
		isMoved ifFalse: [ index := index + 1 ] ].
	((init includes: #hostname) and: [ (init includes: #port) not ]) ifTrue: [ self put: '' at: #port ].
	^ init
]

{ #category : 'states' }
WhatwgPatternConstructorParser >> passwordState [

	(self isNext: '@') ifTrue: [ self changeTo: #hostnameState skipping: 1 ]
]

{ #category : 'states' }
WhatwgPatternConstructorParser >> pathnameState [

	self isSearchPrefix ifTrue: [ ^ self changeTo: #searchState skipping: 1 ].
	self searchState
]

{ #category : 'states' }
WhatwgPatternConstructorParser >> portState [

	(self isNext: '/') ifTrue: [ ^ self changeTo: #pathnameState skipping: 0 ].
	self pathnameState
]

{ #category : 'states' }
WhatwgPatternConstructorParser >> protocolState [

	(self isNext: ':') ifFalse: [ ^ self ].
	isSpecial := self hasSpecialProtocol.
	((self is: '/' at: index + 1) and: [ self is: '/' at: index + 2 ]) ifTrue: [ ^ self changeTo: #authorityState skipping: 3 ].
	self
		changeTo: (isSpecial
				 ifTrue: [ #authorityState ]
				 ifFalse: [ #pathnameState ])
		skipping: 1
]

{ #category : 'private' }
WhatwgPatternConstructorParser >> put: aString at: aComponent [

	init at: aComponent put: aString location: (WhatwgPatternLocation component: aComponent text: input offset: 0)
]

{ #category : 'parsing' }
WhatwgPatternConstructorParser >> readEnd [
	"Without a protocol, the string is a relative one: I go back to see with which component it begins. Without an @, there is no username."

	state == #initState ifTrue: [
		self rewind.
		self isHashPrefix ifTrue: [ ^ self changeTo: #hashState skipping: 1 ].
		self isSearchPrefix ifTrue: [ ^ self changeTo: #searchState skipping: 1 ].
		^ self changeTo: #pathnameState skipping: 0 ].
	state == #authorityState ifTrue: [ ^ self rewindTo: #hostnameState ].
	self changeTo: #doneState skipping: 0
]

{ #category : 'parsing' }
WhatwgPatternConstructorParser >> readToken [

	| token |
	token := tokens at: index.
	(token is: #end) ifTrue: [ ^ self readEnd ].
	(token is: #open) ifTrue: [ ^ groupDepth := groupDepth + 1 ].
	groupDepth > 0 ifTrue: [
		(token is: #close) ifFalse: [ ^ self ].
		groupDepth := groupDepth - 1 ].
	self perform: state
]

{ #category : 'changing' }
WhatwgPatternConstructorParser >> rewind [

	index := start.
	isMoved := true
]

{ #category : 'changing' }
WhatwgPatternConstructorParser >> rewindTo: aState [

	self rewind.
	state := aState
]

{ #category : 'states' }
WhatwgPatternConstructorParser >> searchState [

	self isHashPrefix ifTrue: [ self changeTo: #hashState skipping: 1 ]
]

{ #category : 'initialization' }
WhatwgPatternConstructorParser >> setInput: aString [

	input := aString.
	tokens := WhatwgPatternTokenizer tokensOf: aString.
	index := 1.
	start := 1.
	state := #initState.
	groupDepth := 0.
	bracketDepth := 0.
	isSpecial := false.
	init := WhatwgPatternInit new
]

{ #category : 'states' }
WhatwgPatternConstructorParser >> usernameState [

	(self isNext: ':') ifTrue: [ ^ self changeTo: #passwordState skipping: 1 ].
	self passwordState
]
