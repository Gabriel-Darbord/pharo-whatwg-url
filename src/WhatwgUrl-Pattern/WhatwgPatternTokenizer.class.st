"
I cut a pattern string into tokens, as the section Tokenizing of the URL Pattern Standard says.

```
(WhatwgPatternTokenizer tokensOf: '/a(\d+)*') collect: [ :each | each type ] as: Array
	>>> #( #char #char #regexp #asterisk #end )
```

I have the two policies of the standard. With #tokensOf:, what I cannot read becomes a token #invalidChar: that is for a string that has a whole address, in which a colon can come before a port. With #tokensOf:location:, it is an error.
"
Class {
	#name : 'WhatwgPatternTokenizer',
	#superclass : 'Object',
	#instVars : [
		'input',
		'position',
		'tokens',
		'location'
	],
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'tokenizing' }
WhatwgPatternTokenizer class >> tokensOf: aString [
	"The policy lenient of the standard."

	^ self new
		  input: aString;
		  tokenize
]

{ #category : 'tokenizing' }
WhatwgPatternTokenizer class >> tokensOf: aString location: aLocation [
	"The policy strict of the standard."

	^ self new
		  input: aString;
		  location: aLocation;
		  tokenize
]

{ #category : 'private' }
WhatwgPatternTokenizer >> add: aSymbol from: start next: next [
	"Add the token that begins at position. Its value begins at start, and the next token at next."

	tokens add: (WhatwgPatternToken type: aSymbol index: position value: (input copyFrom: start to: next - 1)).
	position := next
]

{ #category : 'tokenizing' }
WhatwgPatternTokenizer >> closingParenthesis [
	"Answer the index of the parenthesis that closes the one at position. When the standard refuses what is between, fail and answer nil."

	| index depth character |
	index := position + 1.
	depth := 1.
	[ index <= input size ] whileTrue: [
			character := input at: index.
			character = $\ ifTrue: [
					index := index + 1.
					index > input size ifTrue: [ ^ self fail: 'a character must follow the last \' at: index - 1 ] ].
			(input at: index) asInteger > 127 ifTrue: [ ^ self fail: 'a regular expression can only have ASCII characters' at: index ].
			character = $) ifTrue: [
					depth := depth - 1.
					depth = 0 ifTrue: [ ^ index ] ].
			(character = $? and: [ index = (position + 1) ]) ifTrue: [ ^ self fail: 'a regular expression cannot begin with ?' at: index ].
			character = $( ifTrue: [
					depth := depth + 1.
					(input at: index + 1 ifAbsent: [ nil ]) = $? ifFalse: [
						^ self fail: 'a group in a regular expression must begin with (?' at: index ] ].
			index := index + 1 ].
	^ self fail: 'there is no ) for this (' at: position
]

{ #category : 'private' }
WhatwgPatternTokenizer >> fail: aReason at: anInteger [
	"Standard, process a tokenizing error: the character at position is then a token of its own. Answer nil."

	location ifNotNil: [ location fail: aReason at: anInteger ].
	self add: #invalidChar from: position next: position + 1.
	^ nil
]

{ #category : 'initialization' }
WhatwgPatternTokenizer >> input: aString [

	input := aString.
	position := 1.
	tokens := OrderedCollection new
]

{ #category : 'initialization' }
WhatwgPatternTokenizer >> location: aLocation [
	"With a location, what I cannot read is an error."

	location := aLocation
]

{ #category : 'tokenizing' }
WhatwgPatternTokenizer >> readEscape [

	position = input size ifTrue: [ ^ self fail: 'a character must follow the last \' at: position ].
	self add: #escapedChar from: position + 1 next: position + 2
]

{ #category : 'tokenizing' }
WhatwgPatternTokenizer >> readName [

	| stop data |
	data := WhatwgPatternUnicodeData current.
	stop := position + 1.
	(stop <= input size and: [ data isIdentifierStart: (input at: stop) asInteger ]) ifFalse: [
		^ self fail: 'the name of a group must follow :' at: position ].
	[ stop <= input size and: [ data isIdentifierPart: (input at: stop) asInteger ] ] whileTrue: [ stop := stop + 1 ].
	self add: #name from: position + 1 next: stop
]

{ #category : 'tokenizing' }
WhatwgPatternTokenizer >> readRegexp [

	| stop |
	stop := self closingParenthesis ifNil: [ ^ self ].
	stop = (position + 1) ifTrue: [ ^ self fail: 'there is no regular expression between ( and )' at: position ].
	tokens add: (WhatwgPatternToken type: #regexp index: position value: (input copyFrom: position + 1 to: stop - 1)).
	position := stop + 1
]

{ #category : 'tokenizing' }
WhatwgPatternTokenizer >> readToken [

	| character |
	character := input at: position.
	character = $: ifTrue: [ ^ self readName ].
	character = $( ifTrue: [ ^ self readRegexp ].
	character = $\ ifTrue: [ ^ self readEscape ].
	self add: (self typeOf: character) from: position next: position + 1
]

{ #category : 'tokenizing' }
WhatwgPatternTokenizer >> tokenize [

	[ position <= input size ] whileTrue: [ self readToken ].
	self add: #end from: position next: position.
	^ tokens
]

{ #category : 'tokenizing' }
WhatwgPatternTokenizer >> typeOf: aCharacter [

	aCharacter = $* ifTrue: [ ^ #asterisk ].
	aCharacter = ${ ifTrue: [ ^ #open ].
	aCharacter = $} ifTrue: [ ^ #close ].
	^ (aCharacter = $? or: [ aCharacter = $+ ])
		  ifTrue: [ #otherModifier ]
		  ifFalse: [ #char ]
]
