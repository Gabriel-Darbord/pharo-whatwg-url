"
I am a group of a pattern: what I match has a name. A group without a name has a number, from 0 on.

```
(WhatwgPatternParser partsOf: '{a:id.txt}?') first suffix >>> '.txt'
```

The prefix and the suffix are plain text that is there only when I match. My subclasses say which text the group takes: see #writeValueOn:.
"
Class {
	#name : 'WhatwgPatternGroupPart',
	#superclass : 'WhatwgPatternPart',
	#instVars : [
		'name',
		'prefix',
		'suffix'
	],
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'testing' }
WhatwgPatternGroupPart >> hasNumber [
	"Did the parser give me my name? A name from the pattern never begins with a digit."

	^ name first isDigit
]

{ #category : 'testing' }
WhatwgPatternGroupPart >> isBare [

	^ prefix isEmpty and: [ suffix isEmpty ]
]

{ #category : 'testing' }
WhatwgPatternGroupPart >> isRepeated [

	^ modifier = '*' or: [ modifier = '+' ]
]

{ #category : 'testing' }
WhatwgPatternGroupPart >> looksLikeEndOfName [
	"I can be written as a parenthesis, which the group before me would take for its own."

	^ self isBare and: [ self hasNumber ]
]

{ #category : 'accessing' }
WhatwgPatternGroupPart >> name [

	^ name
]

{ #category : 'accessing' }
WhatwgPatternGroupPart >> name: aString [

	name := aString
]

{ #category : 'testing' }
WhatwgPatternGroupPart >> needsBracesAfter: previous before: next options: options [
	"Would I be read in another way without braces?"

	suffix ifNotEmpty: [ ^ true ].
	(prefix isNotEmpty and: [ (options isPrefix: prefix) not ]) ifTrue: [ ^ true ].
	(self takesTextAfterIt and: [ next isNotNil and: [ next looksLikeEndOfName ] ]) ifTrue: [ ^ true ].
	^ prefix isEmpty and: [ previous isNotNil and: [ previous endsWithPrefixOf: options ] ]
]

{ #category : 'accessing' }
WhatwgPatternGroupPart >> prefix [

	^ prefix
]

{ #category : 'initialization' }
WhatwgPatternGroupPart >> prefix: aString suffix: aSuffix [

	prefix := aString.
	suffix := aSuffix
]

{ #category : 'accessing' }
WhatwgPatternGroupPart >> suffix [

	^ suffix
]

{ #category : 'testing' }
WhatwgPatternGroupPart >> takesTextAfterIt [
	"Is my name the last thing that I write?"

	^ false
]

{ #category : 'writing' }
WhatwgPatternGroupPart >> writeMatcherOn: aStream after: previous inBraces: aBoolean options: options [
	"Write what comes after my name in the canonical pattern."

	^ self subclassResponsibility
]

{ #category : 'writing' }
WhatwgPatternGroupPart >> writePatternOn: aStream after: previous before: next options: options [

	| needsBraces |
	needsBraces := self needsBracesAfter: previous before: next options: options.
	needsBraces ifTrue: [ aStream nextPut: ${ ].
	aStream nextPutAll: (WhatwgPatternParser escape: prefix).
	self hasNumber ifFalse: [
			aStream
				nextPut: $:;
				nextPutAll: name ].
	self
		writeMatcherOn: aStream
		after: previous
		inBraces: needsBraces
		options: options.
	aStream nextPutAll: (WhatwgPatternParser escape: suffix).
	needsBraces ifTrue: [ aStream nextPut: $} ].
	aStream nextPutAll: modifier
]

{ #category : 'writing' }
WhatwgPatternGroupPart >> writeRegExpOn: aWriter [

	aWriter addName: name.
	self isRepeated ifTrue: [ ^ self writeRepeatedRegExpOn: aWriter ].
	self isBare ifFalse: [
			aWriter
				nextPutAll: '(?:';
				nextPutText: prefix ].
	aWriter nextPutAll: '('.
	self writeValueOn: aWriter.
	aWriter nextPutAll: ')'.
	self isBare ifFalse: [
			aWriter
				nextPutText: suffix;
				nextPutAll: ')' ].
	aWriter nextPutAll: modifier
]

{ #category : 'writing' }
WhatwgPatternGroupPart >> writeRepeatedRegExpOn: aWriter [
	"With a prefix or a suffix, these are between two repetitions too, and so they are in the text of the group. The first prefix and the last suffix are not."

	self isBare ifTrue: [
			aWriter nextPutAll: '((?:'.
			self writeValueOn: aWriter.
			^ aWriter
				  nextPutAll: ')';
				  nextPutAll: modifier;
				  nextPutAll: ')' ].
	aWriter
		nextPutAll: '(?:';
		nextPutText: prefix;
		nextPutAll: '((?:'.
	self writeValueOn: aWriter.
	aWriter
		nextPutAll: ')(?:';
		nextPutText: suffix;
		nextPutText: prefix;
		nextPutAll: '(?:'.
	self writeValueOn: aWriter.
	aWriter
		nextPutAll: '))*)';
		nextPutText: suffix;
		nextPutAll: ')'.
	modifier = '*' ifTrue: [ aWriter nextPutAll: '?' ]
]

{ #category : 'writing' }
WhatwgPatternGroupPart >> writeValueOn: aWriter [
	"Write the regular expression for the text that I take."

	^ self subclassResponsibility
]
