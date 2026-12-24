"
I read the pattern string of one component into parts, as the section Parts of the URL Pattern Standard says.

```
(WhatwgPatternParser partsOf: '/books/:id') size >>> 2
```

The encoder is a block that writes plain text in its canonical form, or answers nil when the URL Standard refuses it: see WhatwgPatternCanonicalizer. The location gives the place of an error: see WhatwgPatternLocation.
"
Class {
	#name : 'WhatwgPatternParser',
	#superclass : 'Object',
	#instVars : [
		'tokens',
		'index',
		'parts',
		'names',
		'nextNumber',
		'pending',
		'pendingIndex',
		'options',
		'encoder',
		'location'
	],
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'converting' }
WhatwgPatternParser class >> escape: aString [
	"Standard, escape a pattern string: answer the pattern that matches aString and nothing else."

	^ String streamContents: [ :out |
			  aString do: [ :each |
					  ('+*?:{}()\' includes: each) ifTrue: [ out nextPut: $\ ].
					  out nextPut: each ] ]
]

{ #category : 'parsing' }
WhatwgPatternParser class >> partsOf: aString [
	"Read a pattern of a path, whose text is not changed. This is to look at the parts of a pattern."

	^ self
		  partsOf: aString
		  options: WhatwgPatternOptions pathname
		  encoder: [ :text | text ]
		  location: (WhatwgPatternLocation component: nil text: aString offset: 0)
]

{ #category : 'parsing' }
WhatwgPatternParser class >> partsOf: aString options: options encoder: aBlock location: aLocation [
	"Standard, parse a pattern string."

	^ self new
		  tokens: (WhatwgPatternTokenizer tokensOf: aString location: aLocation);
		  options: options;
		  encoder: aBlock;
		  location: aLocation;
		  parse
]

{ #category : 'adding' }
WhatwgPatternParser >> addGroup: aNameToken matcher: aToken prefix: prefix suffix: suffix modifier: modifier at: anInteger [
	"Standard, add a part. Braces without a group and without a modifier are only text."

	(aNameToken isNil and: [ aToken isNil ]) ifTrue: [
			modifier ifEmpty: [ ^ self addPending: prefix at: anInteger ].
			self addPendingPart.
			prefix ifNotEmpty: [ parts add: (WhatwgPatternTextPart text: (self encode: prefix at: anInteger) modifier: modifier) ].
			^ self ].
	self addPendingPart.
	parts add: ((self partFor: aToken)
			 name: (self nameFrom: aNameToken orNumberAt: aToken);
			 prefix: (self encode: prefix at: anInteger) suffix: (self encode: suffix at: anInteger);
			 modifier: modifier;
			 yourself)
]

{ #category : 'adding' }
WhatwgPatternParser >> addPending: aString at: anInteger [
	"Keep text until the next group: the parser of addresses must see it in one piece."

	aString ifEmpty: [ ^ self ].
	pendingIndex ifNil: [ pendingIndex := anInteger ].
	pending nextPutAll: aString
]

{ #category : 'adding' }
WhatwgPatternParser >> addPendingPart [
	"Standard, maybe add a part from the pending fixed value."

	pendingIndex ifNil: [ ^ self ].
	parts add: (WhatwgPatternTextPart text: (self encode: pending contents at: pendingIndex) modifier: '').
	self forgetPending
]

{ #category : 'tokens' }
WhatwgPatternParser >> consume: aSymbol [
	"Answer the next token and go after it when it has this type. Else answer nil."

	| token |
	token := self current.
	(token is: aSymbol) ifFalse: [ ^ nil ].
	index := index + 1.
	^ token
]

{ #category : 'tokens' }
WhatwgPatternParser >> consumeMatcherAfter: aNameOrNil [
	"Answer the token that says what a group matches, or nil. A star after a name is not one, but the modifier of the name."

	| token |
	token := self consume: #regexp.
	(token isNil and: [ aNameOrNil isNil ]) ifTrue: [ token := self consume: #asterisk ].
	^ token
]

{ #category : 'tokens' }
WhatwgPatternParser >> consumeModifier [

	| token |
	token := (self consume: #otherModifier) ifNil: [ self consume: #asterisk ].
	^ token ifNil: [ '' ] ifNotNil: [ token value ]
]

{ #category : 'tokens' }
WhatwgPatternParser >> consumeText [

	^ String streamContents: [ :out |
			  | token |
			  [ (token := (self consume: #char) ifNil: [ self consume: #escapedChar ]) isNil ] whileFalse: [ out nextPutAll: token value ] ]
]

{ #category : 'tokens' }
WhatwgPatternParser >> current [

	^ tokens at: index
]

{ #category : 'adding' }
WhatwgPatternParser >> encode: aString at: anInteger [

	aString ifEmpty: [ ^ '' ].
	^ (encoder value: aString) ifNil: [ location fail: 'the URL Standard refuses the text ' , aString printString at: anInteger ]
]

{ #category : 'initialization' }
WhatwgPatternParser >> encoder: aBlock [

	encoder := aBlock
]

{ #category : 'adding' }
WhatwgPatternParser >> forgetPending [

	pending := String new writeStream.
	pendingIndex := nil
]

{ #category : 'initialization' }
WhatwgPatternParser >> initialize [

	super initialize.
	index := 1.
	nextNumber := 0.
	names := Set new.
	parts := OrderedCollection new.
	self forgetPending
]

{ #category : 'initialization' }
WhatwgPatternParser >> location: aLocation [

	location := aLocation
]

{ #category : 'adding' }
WhatwgPatternParser >> nameFrom: aNameToken orNumberAt: aToken [

	| name |
	aNameToken
		ifNil: [
				name := nextNumber printString.
				nextNumber := nextNumber + 1 ]
		ifNotNil: [ name := aNameToken value ].
	(names includes: name) ifTrue: [
		location fail: 'another group already has the name ' , name at: (aNameToken ifNil: [ aToken ]) index ].
	^ names add: name
]

{ #category : 'initialization' }
WhatwgPatternParser >> options: aPatternOptions [

	options := aPatternOptions
]

{ #category : 'parsing' }
WhatwgPatternParser >> parse [

	[ index <= tokens size ] whileTrue: [ self readPart ].
	^ parts asArray
]

{ #category : 'adding' }
WhatwgPatternParser >> partFor: aToken [
	"A regular expression that says the same as :name or * is this group."

	aToken ifNil: [ ^ WhatwgPatternSegmentPart new ].
	(aToken is: #asterisk) ifTrue: [ ^ WhatwgPatternWildcardPart new ].
	aToken value = options segmentRegExp ifTrue: [ ^ WhatwgPatternSegmentPart new ].
	aToken value = WhatwgPatternWildcardPart regExp ifTrue: [ ^ WhatwgPatternWildcardPart new ].
	^ WhatwgPatternRegExpPart source: aToken value position: aToken index + 1
]

{ #category : 'parsing' }
WhatwgPatternParser >> readBraces [
	"What is between braces: text, a group and text, where each can be missing."

	| start prefix name matcher suffix |
	start := self current index.
	prefix := self consumeText.
	name := self consume: #name.
	matcher := self consumeMatcherAfter: name.
	suffix := self consumeText.
	self require: #close otherwise: 'braces must have a } at their end, and can have one group but no other braces'.
	self
		addGroup: name
		matcher: matcher
		prefix: prefix
		suffix: suffix
		modifier: self consumeModifier
		at: start
]

{ #category : 'parsing' }
WhatwgPatternParser >> readPart [
	"A character right before a group can be the prefix of this group: in a path, a slash is."

	| character name matcher prefix |
	character := self consume: #char.
	name := self consume: #name.
	matcher := self consumeMatcherAfter: name.
	(name isNil and: [ matcher isNil ]) ifTrue: [ ^ self readTextFrom: character ].
	prefix := ''.
	character ifNotNil: [
			(options isPrefix: character value)
				ifTrue: [ prefix := character value ]
				ifFalse: [ self addPending: character value at: character index ] ].
	self
		addGroup: name
		matcher: matcher
		prefix: prefix
		suffix: ''
		modifier: self consumeModifier
		at: (character ifNil: [ name ifNil: [ matcher ] ]) index
]

{ #category : 'parsing' }
WhatwgPatternParser >> readTextFrom: aToken [
	"aToken is the character that is already consumed, or nil."

	| token |
	token := aToken ifNil: [ self consume: #escapedChar ].
	token ifNotNil: [ ^ self addPending: token value at: token index ].
	token := self consume: #open.
	token ifNotNil: [ ^ self readBraces ].
	self addPendingPart.
	self
		require: #end
		otherwise: 'this character has a meaning of its own, and nothing before it to work on: write \ before it to match it'
]

{ #category : 'tokens' }
WhatwgPatternParser >> require: aSymbol otherwise: aReason [

	(self consume: aSymbol) ifNil: [ location fail: aReason at: self current index ]
]

{ #category : 'initialization' }
WhatwgPatternParser >> tokens: aCollection [

	tokens := aCollection
]
