"
I am a set of code points that finds its members in a string fast. The parsers use me to jump to the next delimiter.

I know each code point below 256 one by one. All the others are in me together, or out of me together: see #includeBeyond.

```
(WhatwgCodePointSet with: '/?#') indexIn: 'a/b?c' from: 3 >>> 4
```

"
Class {
	#name : 'WhatwgCodePointSet',
	#superclass : 'Object',
	#instVars : [
		'map',
		'beyond'
	],
	#classVars : [
		'NonAscii'
	],
	#category : 'WhatwgUrl-Core-Encoding',
	#package : 'WhatwgUrl-Core',
	#tag : 'Encoding'
}

{ #category : 'instance creation' }
WhatwgCodePointSet class >> allExcept: aString [
	"Answer the set of every code point that is not in aString."

	^ self new
		  includeAllExcept: aString;
		  yourself
]

{ #category : 'class initialization' }
WhatwgCodePointSet class >> initialize [

	NonAscii := self new
		            includeBeyond;
		            yourself
]

{ #category : 'testing' }
WhatwgCodePointSet class >> isAscii: aString [

	^ (NonAscii isFoundIn: aString) not
]

{ #category : 'instance creation' }
WhatwgCodePointSet class >> with: aString [
	"Answer the set of the characters of aString, which are all below 256."

	^ self new
		  includeAll: aString;
		  yourself
]

{ #category : 'initialization' }
WhatwgCodePointSet >> includeAll: aString [

	aString do: [ :each | map at: each asInteger + 1 put: 1 ]
]

{ #category : 'initialization' }
WhatwgCodePointSet >> includeAllExcept: aString [

	self includeFrom: 0 to: 16rFF.
	beyond := true.
	aString do: [ :each | map at: each asInteger + 1 put: 0 ]
]

{ #category : 'initialization' }
WhatwgCodePointSet >> includeBeyond [
	"Every code point above U+007F is in me."

	self includeFrom: 16r80 to: 16rFF.
	beyond := true
]

{ #category : 'initialization' }
WhatwgCodePointSet >> includeFrom: firstCodePoint to: lastCodePoint [

	firstCodePoint to: lastCodePoint do: [ :each | map at: each + 1 put: 1 ]
]

{ #category : 'testing' }
WhatwgCodePointSet >> includes: aCodePoint [

	^ aCodePoint > 255
		  ifTrue: [ beyond ]
		  ifFalse: [ (map at: aCodePoint + 1) = 1 ]
]

{ #category : 'searching' }
WhatwgCodePointSet >> indexIn: aString from: start [
	"Answer the index of the first character of aString, from start on, that is in me. Without one, answer the index after the last character."

	| index |
	aString isByteString ifTrue: [
			index := ByteString findFirstInString: aString inSet: map startingAt: start.
			^ index = 0
				  ifTrue: [ aString size + 1 max: start ]
				  ifFalse: [ index ] ].
	index := start.
	[ index > aString size or: [ self includes: (aString at: index) asInteger ] ] whileFalse: [ index := index + 1 ].
	^ index
]

{ #category : 'initialization' }
WhatwgCodePointSet >> initialize [

	super initialize.
	map := ByteArray new: 256.
	beyond := false
]

{ #category : 'searching' }
WhatwgCodePointSet >> isFoundIn: aString [

	^ (self indexIn: aString from: 1) <= aString size
]

{ #category : 'copying' }
WhatwgCodePointSet >> postCopy [

	super postCopy.
	map := map copy
]
