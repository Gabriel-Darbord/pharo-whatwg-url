"
I read the parts of a regular expression that say which characters are accepted: the escapes, as `\d` or `\p{L}`, and the classes between `[` and `]`, with their nested classes, `--` and `&&`. Each becomes a `WhatwgRegExpCharacterSet`. WhatwgRegExpParser reads all the rest.

I know my place in `source`. The comments of my methods name the productions of ECMAScript that they read.
"
Class {
	#name : 'WhatwgRegExpSetParser',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position',
		'isIgnoringCase'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'characters' }
WhatwgRegExpSetParser >> atEnd [

	^ position > source size
]

{ #category : 'escapes' }
WhatwgRegExpSetParser >> complementOf: aSet [

	^ aSet complementIgnoringCase: isIgnoringCase
]

{ #category : 'characters' }
WhatwgRegExpSetParser >> expect: aString otherwise: aReason [

	(self peekFor: aString) ifFalse: [ self fail: aReason ]
]

{ #category : 'errors' }
WhatwgRegExpSetParser >> fail: aReason [

	self fail: aReason at: position
]

{ #category : 'errors' }
WhatwgRegExpSetParser >> fail: aReason at: aPosition [

	WhatwgRegExpSyntaxError signal: aReason at: aPosition
]

{ #category : 'escapes' }
WhatwgRegExpSetParser >> fold: aSet [

	^ isIgnoringCase
		  ifTrue: [ aSet folded ]
		  ifFalse: [ aSet ]
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> isAtRange [

	^ (self isNext: '-') and: [ (self isNext: '--') not ]
]

{ #category : 'characters' }
WhatwgRegExpSetParser >> isNext: aString [

	aString withIndexDo: [ :each :index | (source at: position + index - 1 ifAbsent: [ ^ false ]) = each ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'characters' }
WhatwgRegExpSetParser >> next [

	| character |
	character := source at: position.
	position := position + 1.
	^ character
]

{ #category : 'characters' }
WhatwgRegExpSetParser >> peek [
	"Answer the next character, or nil at the end."

	^ source at: position ifAbsent: [ nil ]
]

{ #category : 'characters' }
WhatwgRegExpSetParser >> peekFor: aString [
	"Go after aString when it comes next. Answer whether it did."

	(self isNext: aString) ifFalse: [ ^ false ].
	position := position + aString size.
	^ true
]

{ #category : 'escapes' }
WhatwgRegExpSetParser >> propertyOfStrings [
	"Each of these strings, such as a flag, has a character that no canonical address has. So none of them can match."

	^ WhatwgRegExpCharacterSet members: 0 strings: #(  ) mayContainStrings: true
]

{ #category : 'escapes' }
WhatwgRegExpSetParser >> readCharacterEscape [
	"Read a CharacterEscape after its \, and answer its code point."

	| start character |
	start := position - 1.
	self atEnd ifTrue: [ self fail: 'nothing follows the \' at: start ].
	character := self next.
	'fnrtv' withIndexDo: [ :each :index | each = character ifTrue: [ ^ #( 12 10 13 9 11 ) at: index ] ].
	character = $c ifTrue: [ ^ self readControlAt: start ].
	character = $x ifTrue: [ ^ self readHexadecimal: 2 at: start ].
	character = $u ifTrue: [ ^ self readUnicodeEscape ].
	(character = $0 and: [ self atEnd or: [ ('0123456789' includes: self peek) not ] ]) ifTrue: [ ^ 0 ].
	('^$\.*+?()[]{}|/' includes: character) ifTrue: [ ^ character asInteger ].
	self fail: '\' , character asString , ' has no meaning' at: start
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> readClass [
	"NestedClass"

	| start isNegated set |
	start := position.
	position := position + 1.
	isNegated := self peekFor: '^'.
	set := self readContents.
	(self peekFor: ']') ifFalse: [
		self atEnd ifTrue: [ self fail: 'this [ has no ] after it' at: start ].
		self fail: 'only one of a list, -- and && can be used in a class' ].
	isNegated ifFalse: [ ^ set ].
	set mayContainStrings ifTrue: [ self fail: 'a class with ^ cannot have strings' at: start ].
	^ self complementOf: set
]

{ #category : 'escapes' }
WhatwgRegExpSetParser >> readClassEscape [
	"Read a CharacterClassEscape after its \: d, D, s, S, w, W, p{…} or P{…}. Answer nil when it is something else."

	(self peekFor: 'd') ifTrue: [ ^ WhatwgRegExpCharacterSet digits ].
	(self peekFor: 'D') ifTrue: [ ^ self complementOf: WhatwgRegExpCharacterSet digits ].
	(self peekFor: 's') ifTrue: [ ^ WhatwgRegExpCharacterSet whiteSpace ].
	(self peekFor: 'S') ifTrue: [ ^ self complementOf: WhatwgRegExpCharacterSet whiteSpace ].
	(self peekFor: 'w') ifTrue: [ ^ self wordCharacters ].
	(self peekFor: 'W') ifTrue: [ ^ self complementOf: self wordCharacters ].
	(self peekFor: 'p') ifTrue: [ ^ self readProperty ].
	(self peekFor: 'P') ifTrue: [ ^ self readNegatedProperty ].
	^ nil
]

{ #category : 'escapes' }
WhatwgRegExpSetParser >> readCodePointAt: aPosition [

	| end code |
	end := source indexOf: $} startingAt: position.
	end > position ifFalse: [ self fail: 'hexadecimal digits and a } must follow \u{' at: aPosition ].
	code := self readHexadecimalUpTo: end - 1 at: aPosition.
	code > 16r10FFFF ifTrue: [ self fail: 'Unicode has no character after 10FFFF' at: aPosition ].
	position := end + 1.
	^ code
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> readContents [
	"ClassSetExpression"

	| set code |
	(self isNext: ']') ifTrue: [ ^ WhatwgRegExpCharacterSet empty ].
	set := self readNestedSet ifNil: [
		       code := self readSetCharacter.
		       self isAtRange ifTrue: [ ^ self readUnionWith: (self readRangeFrom: code) ].
		       self setOf: code ].
	(self isNext: '&&') ifTrue: [ ^ self readIntersectionWith: set ].
	(self isNext: '--') ifTrue: [ ^ self readSubtractionFrom: set ].
	^ self readUnionWith: set
]

{ #category : 'escapes' }
WhatwgRegExpSetParser >> readControlAt: aPosition [

	| code |
	code := self atEnd
		        ifTrue: [ 0 ]
		        ifFalse: [ self next asInteger ].
	((code between: 65 and: 90) or: [ code between: 97 and: 122 ]) ifFalse: [ self fail: 'a letter must follow \c' at: aPosition ].
	^ code \\ 32
]

{ #category : 'escapes' }
WhatwgRegExpSetParser >> readHexadecimal: aCount at: aPosition [

	^ self readHexadecimalUpTo: position + aCount - 1 at: aPosition
]

{ #category : 'escapes' }
WhatwgRegExpSetParser >> readHexadecimalUpTo: lastPosition at: aPosition [
	"Read the digits from here to lastPosition. aPosition is the place of an error."

	| value |
	value := 0.
	position to: lastPosition do: [ :index |
		| digit |
		digit := '0123456789abcdef' indexOf: (source at: index ifAbsent: [ $  ]) asLowercase.
		digit = 0 ifTrue: [ self fail: 'hexadecimal digits are missing' at: aPosition ].
		value := value * 16 + digit - 1 ].
	position := lastPosition + 1.
	^ value
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> readIntersectionWith: aSet [
	"ClassIntersection"

	| intersection |
	intersection := aSet.
	[ self peekFor: '&&' ] whileTrue: [
		(self isNext: '&') ifTrue: [ self fail: '& cannot follow &&' ].
		intersection := intersection commonWith: self readOperand ].
	^ intersection
]

{ #category : 'escapes' }
WhatwgRegExpSetParser >> readNegatedProperty [

	| start set |
	start := position - 2.
	set := self readProperty.
	set mayContainStrings ifTrue: [ self fail: '\P cannot have a property of strings' at: start ].
	^ self complementOf: set
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> readNestedSet [
	"Read the kinds of ClassSetOperand that are more than one character. Answer nil when a character comes next."

	| set start |
	(self isNext: '[') ifTrue: [ ^ self readClass ].
	(self peekFor: '\q{') ifTrue: [ ^ self readStrings ].
	start := position.
	(self peekFor: '\') ifFalse: [ ^ nil ].
	set := self readClassEscape.
	set ifNil: [ position := start ].
	^ set
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> readOperand [
	"ClassSetOperand"

	^ self readNestedSet ifNil: [ self setOf: self readSetCharacter ]
]

{ #category : 'escapes' }
WhatwgRegExpSetParser >> readProperty [
	"Read a UnicodePropertyValueExpression in its { and }. The standard folds the case of a property with a value and of a property alone, but not of a General_Category alone."

	| start end text parts data |
	start := position - 2.
	end := source indexOf: $} startingAt: position.
	((self isNext: '{') and: [ end > 0 ]) ifFalse: [ self fail: 'a property between { and } must follow \p' at: start ].
	text := source copyFrom: position + 1 to: end - 1.
	position := end + 1.
	data := WhatwgPatternUnicodeData current.
	(data class propertiesOfStrings includes: text) ifTrue: [ ^ self propertyOfStrings ].
	(data membersOfGeneralCategory: text) ifNotNil: [ :members | ^ WhatwgRegExpCharacterSet members: members ].
	parts := $= split: text.
	^ self fold: (WhatwgRegExpCharacterSet members: ((parts size = 2
				    ifTrue: [ data membersOf: parts first value: parts second ]
				    ifFalse: [ data membersOfBinaryProperty: text ]) ifNil: [
				   self fail: 'Unicode has no property ' , text at: start ]))
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> readRangeFrom: aCodePoint [
	"ClassSetRange, after its first character"

	| start last |
	start := position.
	position := position + 1.
	self atEnd ifTrue: [ self fail: 'nothing follows the - of this range' at: start ].
	last := self readSetCharacter.
	last < aCodePoint ifTrue: [ self fail: 'the end of this range comes before its start' at: start ].
	^ self fold: (WhatwgRegExpCharacterSet from: aCodePoint to: last)
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> readSetCharacter [
	"Read a ClassSetCharacter and answer its code point."

	| character |
	self atEnd ifTrue: [ self fail: 'a class has no ] after it' ].
	(self peekFor: '\') ifTrue: [ ^ self readSetCharacterEscape ].
	character := self next.
	('()[]{}/-|' includes: character) ifTrue: [ self fail: 'a \ must come before ' , character asString , ' in a class' at: position - 1 ].
	(self peek = character and: [ '&!#$%*+,.:;<=>?@^`~' includes: character ]) ifTrue: [
		self fail: ('a \ must come before one of the characters in {1}{1}' format: { character }) at: position - 1 ].
	^ character asInteger
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> readSetCharacterEscape [

	(self peekFor: 'b') ifTrue: [ ^ 8 ].
	^ (self atEnd not and: [ '&-!#%,:;<=>@`~' includes: self peek ])
		  ifTrue: [ self next asInteger ]
		  ifFalse: [ self readCharacterEscape ]
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> readString [
	"ClassString"

	^ String streamContents: [ :stream |
		  [ self atEnd or: [ '|}' includes: self peek ] ] whileFalse: [ stream nextPut: (Character value: self readSetCharacter) ] ]
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> readStrings [
	"ClassStringDisjunction"

	| set |
	set := WhatwgRegExpCharacterSet empty.
	[
	set := set with: (WhatwgRegExpCharacterSet string: self readString).
	self peekFor: '|' ] whileTrue.
	self expect: '}' otherwise: '\q{ has no } after it'.
	^ self fold: set
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> readSubtractionFrom: aSet [
	"ClassSubtraction"

	| difference |
	difference := aSet.
	[ self peekFor: '--' ] whileTrue: [ difference := difference without: self readOperand ].
	^ difference
]

{ #category : 'escapes' }
WhatwgRegExpSetParser >> readUnicodeEscape [
	"Read a RegExpUnicodeEscapeSequence after its \u. Two surrogates that follow each other are one character."

	| start lead middle trail |
	start := position - 2.
	(self peekFor: '{') ifTrue: [ ^ self readCodePointAt: start ].
	lead := self readHexadecimal: 4 at: start.
	middle := position.
	((lead between: 16rD800 and: 16rDBFF) and: [ self peekFor: '\u' ]) ifFalse: [ ^ lead ].
	trail := (self isNext: '{')
		         ifTrue: [ 0 ]
		         ifFalse: [ self readHexadecimal: 4 at: middle ].
	(trail between: 16rDC00 and: 16rDFFF) ifTrue: [ ^ (lead - 16rD800 bitShift: 10) + (trail - 16rDC00) + 16r10000 ].
	position := middle.
	^ lead
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> readUnionWith: aSet [
	"ClassUnion"

	| union |
	union := aSet.
	[ self atEnd or: [ self isNext: ']' ] ] whileFalse: [
		union := union with: (self readNestedSet ifNil: [
				          | code |
				          code := self readSetCharacter.
				          self isAtRange
					          ifTrue: [ self readRangeFrom: code ]
					          ifFalse: [ self setOf: code ] ]) ].
	^ union
]

{ #category : 'classes' }
WhatwgRegExpSetParser >> setOf: aCodePoint [

	^ self fold: (WhatwgRegExpCharacterSet code: aCodePoint)
]

{ #category : 'initialization' }
WhatwgRegExpSetParser >> setSource: aString isIgnoringCase: aBoolean [

	source := aString.
	position := 1.
	isIgnoringCase := aBoolean
]

{ #category : 'escapes' }
WhatwgRegExpSetParser >> wordCharacters [
	"When the case is ignored, U+017F and U+212A are the same as s and k, which are there already: ECMAScript, WordCharacters."

	^ self fold: WhatwgRegExpCharacterSet wordCharacters
]
