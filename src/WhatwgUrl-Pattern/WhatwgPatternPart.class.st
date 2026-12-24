"
I am a piece of the pattern of a component: some text or a group. My modifier is an empty string, '?', '*' or '+'.

```
(WhatwgPatternParser partsOf: '/books/:id?') collect: [ :each | each modifier ] as: Array >>> #( '' '?' )
```

A subclass knows how to write itself in the regular expression, with #writeRegExpOn:, and in the canonical pattern, with #writePatternOn:after:before:options:.
"
Class {
	#name : 'WhatwgPatternPart',
	#superclass : 'Object',
	#instVars : [
		'modifier'
	],
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'testing' }
WhatwgPatternPart >> endsWithPrefixOf: aPatternOptions [
	"Would a group after me take my last character as its prefix?"

	^ false
]

{ #category : 'testing' }
WhatwgPatternPart >> hasModifier [

	^ modifier isNotEmpty
]

{ #category : 'testing' }
WhatwgPatternPart >> isRegExp [

	^ false
]

{ #category : 'testing' }
WhatwgPatternPart >> isText [

	^ false
]

{ #category : 'testing' }
WhatwgPatternPart >> looksLikeEndOfName [
	"Would a reader take my beginning for a part of the name that is right before me?"

	^ self subclassResponsibility
]

{ #category : 'accessing' }
WhatwgPatternPart >> modifier [

	^ modifier
]

{ #category : 'accessing' }
WhatwgPatternPart >> modifier: aString [

	modifier := aString
]

{ #category : 'printing' }
WhatwgPatternPart >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	self
		writePatternOn: aStream
		after: nil
		before: nil
		options: WhatwgPatternOptions default.
	aStream nextPut: $)
]

{ #category : 'writing' }
WhatwgPatternPart >> writePatternOn: aStream after: previous before: next options: options [
	"Standard, generate a pattern string. The parts around me are nil at the ends."

	^ self subclassResponsibility
]

{ #category : 'writing' }
WhatwgPatternPart >> writeRegExpOn: aWriter [
	"Standard, generate a regular expression and name list."

	^ self subclassResponsibility
]
