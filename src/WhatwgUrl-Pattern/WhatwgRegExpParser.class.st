"
I read a regular expression of ECMAScript with the flag `v`, and answer its nodes.

I accept the syntax of the standard and nothing else. Anything that it refuses signals a `WhatwgRegExpSyntaxError` with a position.

`names` has the named groups with the alternatives around each of them, because two groups can have the same name only when they can never both take part.
"
Class {
	#name : 'WhatwgRegExpParser',
	#superclass : 'WhatwgRegExpSetParser',
	#instVars : [
		'isMultiline',
		'isDotAll',
		'node',
		'groupCount',
		'names',
		'references',
		'alternatives',
		'disjunctionCount'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'parsing' }
WhatwgRegExpParser class >> parse: aString ignoringCase: aBoolean [
	"Answer a parser that has read aString."

	^ self new
		  setSource: aString isIgnoringCase: aBoolean;
		  parse
]

{ #category : 'groups' }
WhatwgRegExpParser >> addName: aName at: aPosition [
	"Two groups can have the same name when they are in different alternatives of one disjunction: both can never take part."

	names do: [ :each |
		(each first = aName and: [ self canTakePartWith: each third ]) ifTrue: [
			self fail: 'two groups have the name ' , aName at: aPosition ] ].
	names add: {
			aName.
			(groupCount + 1).
			alternatives }
]

{ #category : 'groups' }
WhatwgRegExpParser >> addReferenceTo: aNumberOrName at: aPosition [

	^ references add: (WhatwgRegExpBackreferenceNode to: aNumberOrName at: aPosition ignoringCase: isIgnoringCase)
]

{ #category : 'reading' }
WhatwgRegExpParser >> anyCharacter [

	^ isDotAll
		  ifTrue: [ WhatwgRegExpCharacterSet all ]
		  ifFalse: [ WhatwgRegExpCharacterSet all without: WhatwgRegExpCharacterSet lineTerminators ]
]

{ #category : 'groups' }
WhatwgRegExpParser >> canTakePartWith: otherAlternatives [

	^ alternatives noneSatisfy: [ :mine |
		  otherAlternatives anySatisfy: [ :other | mine key = other key and: [ mine value ~= other value ] ] ]
]

{ #category : 'groups' }
WhatwgRegExpParser >> flag: aCharacter was: aBoolean added: added removed: removed [

	^ (added includes: aCharacter) or: [ aBoolean and: [ (removed includes: aCharacter) not ] ]
]

{ #category : 'accessing' }
WhatwgRegExpParser >> groupCount [

	^ groupCount
]

{ #category : 'testing' }
WhatwgRegExpParser >> hasReferences [

	^ references isNotEmpty
]

{ #category : 'groups' }
WhatwgRegExpParser >> isNameCodePoint: aCodePoint atStart: aBoolean [

	^ aBoolean
		  ifTrue: [ WhatwgPatternUnicodeData current isIdentifierStart: aCodePoint ]
		  ifFalse: [ WhatwgPatternUnicodeData current isIdentifierPart: aCodePoint ]
]

{ #category : 'accessing' }
WhatwgRegExpParser >> node [

	^ node
]

{ #category : 'nodes' }
WhatwgRegExpParser >> nodeOf: aSet [
	"Longer strings come first, then the characters, then the empty string: ECMAScript, CompileAtom."

	| set nodes characters |
	set := isIgnoringCase
		       ifTrue: [ aSet withBothCases ]
		       ifFalse: [ aSet ].
	characters := WhatwgRegExpSetNode mask: set asciiMask.
	set strings ifEmpty: [ ^ characters ].
	nodes := ((set strings copyWithout: '') asArray sort: [ :a :b | a size > b size ])
		         collect: [ :each | self nodeOfString: each ]
		         as: OrderedCollection.
	nodes add: characters.
	(set strings includes: '') ifTrue: [ nodes add: (WhatwgRegExpSequenceNode nodes: #(  )) ].
	^ WhatwgRegExpChoiceNode nodes: nodes asArray
]

{ #category : 'nodes' }
WhatwgRegExpParser >> nodeOfString: aString [

	^ WhatwgRegExpSequenceNode nodes: (aString collect: [ :each | self nodeOf: (WhatwgRegExpCharacterSet code: each asInteger) ] as: Array)
]

{ #category : 'parsing' }
WhatwgRegExpParser >> parse [

	node := self readDisjunction.
	self atEnd ifFalse: [ self fail: 'this ) has no ( before it' ].
	references do: [ :each | self resolve: each ]
]

{ #category : 'reading' }
WhatwgRegExpParser >> readAlternative [

	| nodes |
	nodes := OrderedCollection new.
	[ self atEnd or: [ '|)' includes: self peek ] ] whileFalse: [ nodes add: self readTerm ].
	^ nodes size = 1
		  ifTrue: [ nodes first ]
		  ifFalse: [ WhatwgRegExpSequenceNode nodes: nodes asArray ]
]

{ #category : 'reading' }
WhatwgRegExpParser >> readAssertion [
	"Answer nil when something else comes next. I read a quantifier after an assertion as an atom, which it is not, so it is refused."

	(self peekFor: '^') ifTrue: [ ^ WhatwgRegExpAssertionNode startWhenMultiline: isMultiline ].
	(self peekFor: '$') ifTrue: [ ^ WhatwgRegExpAssertionNode endWhenMultiline: isMultiline ].
	(self peekFor: '\b') ifTrue: [ ^ WhatwgRegExpAssertionNode wordBoundaryNegated: false ].
	(self peekFor: '\B') ifTrue: [ ^ WhatwgRegExpAssertionNode wordBoundaryNegated: true ].
	(self peekFor: '(?=') ifTrue: [ ^ self readLookBackward: false negative: false ].
	(self peekFor: '(?!') ifTrue: [ ^ self readLookBackward: false negative: true ].
	(self peekFor: '(?<=') ifTrue: [ ^ self readLookBackward: true negative: false ].
	(self peekFor: '(?<!') ifTrue: [ ^ self readLookBackward: true negative: true ].
	^ nil
]

{ #category : 'reading' }
WhatwgRegExpParser >> readAtom [

	| character |
	character := self peek.
	character = $( ifTrue: [ ^ self readGroup ].
	character = $\ ifTrue: [ ^ self readAtomEscape ].
	character = $[ ifTrue: [ ^ self nodeOf: self readClass ].
	(self peekFor: '.') ifTrue: [ ^ self nodeOf: self anyCharacter ].
	('*+?' includes: character) ifTrue: [ self fail: 'there is nothing to repeat before ' , character asString ].
	('{}]' includes: character) ifTrue: [ self fail: 'a \ must come before ' , character asString ].
	^ self nodeOf: (WhatwgRegExpCharacterSet code: self next asInteger)
]

{ #category : 'groups' }
WhatwgRegExpParser >> readAtomEscape [

	| start |
	start := position.
	position := position + 1.
	(self atEnd not and: [ self peek between: $1 and: $9 ]) ifTrue: [ ^ self addReferenceTo: self readNumber at: start ].
	(self peekFor: 'k') ifTrue: [
		self expect: '<' otherwise: '\k needs the name of a group between < and >'.
		^ self addReferenceTo: self readName at: start ].
	^ self nodeOf: (self readClassEscape ifNil: [ WhatwgRegExpCharacterSet code: self readCharacterEscape ])
]

{ #category : 'quantifiers' }
WhatwgRegExpParser >> readBounds [
	"Answer the minimum and the maximum of the quantifier that comes next, or nil when there is none."

	| start minimum maximum |
	(self peekFor: '*') ifTrue: [ ^ #( 0 nil ) ].
	(self peekFor: '+') ifTrue: [ ^ #( 1 nil ) ].
	(self peekFor: '?') ifTrue: [ ^ #( 0 1 ) ].
	start := position.
	(self peekFor: '{') ifFalse: [ ^ nil ].
	minimum := self readNumber ifNil: [ self fail: 'a number must follow { in a quantifier' at: start ].
	maximum := (self peekFor: ',')
		           ifTrue: [ self readNumber ]
		           ifFalse: [ minimum ].
	self expect: '}' otherwise: 'the quantifier has no } after it'.
	(maximum isNotNil and: [ maximum < minimum ]) ifTrue: [
		self fail: 'the maximum of the quantifier is below its minimum' at: start ].
	^ {
		  minimum.
		  maximum }
]

{ #category : 'groups' }
WhatwgRegExpParser >> readCapture [
	"Groups have the numbers of their ( from left to right."

	| number |
	groupCount := groupCount + 1.
	number := groupCount.
	^ WhatwgRegExpGroupNode number: number node: self readDisjunctionInGroup
]

{ #category : 'reading' }
WhatwgRegExpParser >> readDisjunction [

	| nodes outer number |
	disjunctionCount := disjunctionCount + 1.
	number := disjunctionCount.
	outer := alternatives.
	nodes := OrderedCollection new.
	[
	alternatives := outer copyWith: number -> nodes size.
	nodes add: self readAlternative.
	self peekFor: '|' ] whileTrue.
	alternatives := outer.
	^ nodes size = 1
		  ifTrue: [ nodes first ]
		  ifFalse: [ WhatwgRegExpChoiceNode nodes: nodes asArray ]
]

{ #category : 'reading' }
WhatwgRegExpParser >> readDisjunctionInGroup [

	| disjunction |
	disjunction := self readDisjunction.
	self expect: ')' otherwise: 'a ) is missing here'.
	^ disjunction
]

{ #category : 'groups' }
WhatwgRegExpParser >> readGroup [

	| start |
	start := position.
	position := position + 1.
	(self isNext: '?') ifFalse: [ ^ self readCapture ].
	(self peekFor: '?:') ifTrue: [ ^ self readDisjunctionInGroup ].
	(self peekFor: '?<') ifTrue: [
		self addName: self readName at: start.
		^ self readCapture ].
	position := position + 1.
	^ self readModifiedGroup
]

{ #category : 'reading' }
WhatwgRegExpParser >> readLookBackward: backwardBoolean negative: negativeBoolean [

	^ WhatwgRegExpLookNode node: self readDisjunctionInGroup isNegative: negativeBoolean isBackward: backwardBoolean
]

{ #category : 'groups' }
WhatwgRegExpParser >> readModifiedGroup [
	"Read (?ims-ims:…), which changes the flags inside the group."

	| start added removed outer |
	start := position.
	added := self readModifiers.
	removed := (self peekFor: '-')
		           ifTrue: [ self readModifiers ]
		           ifFalse: [ '' ].
	(added isEmpty and: [ removed isEmpty ]) ifTrue: [ self fail: 'this group is of no known kind' at: start ].
	(added , removed) asSet size = (added size + removed size) ifFalse: [ self fail: 'a flag is there twice' at: start ].
	self expect: ':' otherwise: 'a : must follow the flags of a group, which are i, m and s'.
	outer := {
		         isIgnoringCase.
		         isMultiline.
		         isDotAll }.
	isIgnoringCase := self flag: $i was: isIgnoringCase added: added removed: removed.
	isMultiline := self flag: $m was: isMultiline added: added removed: removed.
	isDotAll := self flag: $s was: isDotAll added: added removed: removed.
	^ [ self readDisjunctionInGroup ] ensure: [
		  isIgnoringCase := outer first.
		  isMultiline := outer second.
		  isDotAll := outer third ]
]

{ #category : 'groups' }
WhatwgRegExpParser >> readModifiers [

	^ String streamContents: [ :stream | [ self atEnd not and: [ 'ims' includes: self peek ] ] whileTrue: [ stream nextPut: self next ] ]
]

{ #category : 'groups' }
WhatwgRegExpParser >> readName [
	"Read the name of a group and the > after it."

	| start code |
	start := position.
	^ String streamContents: [ :stream |
		  [ self peekFor: '>' ] whileFalse: [
			  self atEnd ifTrue: [ self fail: 'the name of the group has no > after it' at: start ].
			  code := self readNameCodePoint.
			  (self isNameCodePoint: code atStart: stream position = 0) ifFalse: [
				  self fail: 'this character cannot be in the name of a group' at: position - 1 ].
			  stream nextPut: (Character value: code) ].
		  stream position = 0 ifTrue: [ self fail: 'the name of the group is empty' at: start ] ]
]

{ #category : 'groups' }
WhatwgRegExpParser >> readNameCodePoint [

	(self peekFor: '\') ifFalse: [ ^ self next asInteger ].
	self expect: 'u' otherwise: 'only \u can be in the name of a group'.
	^ self readUnicodeEscape
]

{ #category : 'quantifiers' }
WhatwgRegExpParser >> readNumber [
	"Answer nil when no digit comes next."

	| start |
	start := position.
	[ self atEnd not and: [ '0123456789' includes: self peek ] ] whileTrue: [ position := position + 1 ].
	^ position > start ifTrue: [ (source copyFrom: start to: position - 1) asInteger ]
]

{ #category : 'quantifiers' }
WhatwgRegExpParser >> readQuantifierOf: aNode firstGroup: aNumber [

	| bounds isLazy |
	bounds := self readBounds ifNil: [ ^ aNode ].
	isLazy := self peekFor: '?'.
	^ WhatwgRegExpLoopNode
		  node: aNode
		  minimum: bounds first
		  maximum: bounds last
		  isGreedy: isLazy not
		  firstGroup: aNumber
		  lastGroup: groupCount
]

{ #category : 'reading' }
WhatwgRegExpParser >> readTerm [

	| firstGroup |
	self readAssertion ifNotNil: [ :assertion | ^ assertion ].
	firstGroup := groupCount + 1.
	^ self readQuantifierOf: self readAtom firstGroup: firstGroup
]

{ #category : 'parsing' }
WhatwgRegExpParser >> resolve: aReference [
	"A reference can come before its group, so I find the groups when all is read."

	| numbers |
	aReference reference isString
		ifTrue: [
			numbers := names select: [ :each | each first = aReference reference ] thenCollect: [ :each | each second ].
			numbers ifEmpty: [ self fail: 'no group has the name ' , aReference reference at: aReference position ] ]
		ifFalse: [
			aReference reference > groupCount ifTrue: [
				self fail: 'there is no group ' , aReference reference printString at: aReference position ].
			numbers := { aReference reference } ].
	aReference numbers: numbers
]

{ #category : 'initialization' }
WhatwgRegExpParser >> setSource: aString isIgnoringCase: aBoolean [

	super setSource: aString isIgnoringCase: aBoolean.
	isMultiline := false.
	isDotAll := false.
	groupCount := 0.
	names := OrderedCollection new.
	references := OrderedCollection new.
	alternatives := #(  ).
	disjunctionCount := 0
]
