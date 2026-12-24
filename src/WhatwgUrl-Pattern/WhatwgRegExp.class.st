"
I am a regular expression of ECMAScript with the flag `v`, and `i` when the case is ignored. This is the language that the URL Pattern Standard asks for.

I am made for the components of an address. The text must be in ASCII, and it must match from its first character.

A group that took no part in the match is nil:

```
((WhatwgRegExp on: '^\/(\d+)(?:-(\w+))?$') groupsOf: '/12') >>> #( '12' nil )
```

When the text does not match at all, the answer is nil:

```
((WhatwgRegExp on: '^\/(\d+)(?:-(\w+))?$') groupsOf: '/ab') >>> nil
```
"
Class {
	#name : 'WhatwgRegExp',
	#superclass : 'Object',
	#instVars : [
		'source',
		'start',
		'groupCount',
		'registerCount',
		'stateCount'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExp class >> on: aString [

	^ self on: aString ignoringCase: false
]

{ #category : 'instance creation' }
WhatwgRegExp class >> on: aString ignoringCase: aBoolean [
	"Signal a WhatwgRegExpSyntaxError when aString is not a regular expression of ECMAScript."

	^ self new setSource: aString ignoringCase: aBoolean
]

{ #category : 'private' }
WhatwgRegExp >> asciiOf: aString [
	"I know ASCII only. Another text would get a wrong answer, so I refuse it."

	(aString isByteString and: [ aString isAsciiString ]) ifTrue: [ ^ aString ].
	(aString allSatisfy: [ :each | each asInteger < 128 ]) ifTrue: [ ^ aString as: ByteString ].
	^ self error: 'The text of a match must be ASCII, as each component of a canonical address is'
]

{ #category : 'accessing' }
WhatwgRegExp >> groupCount [

	^ groupCount
]

{ #category : 'matching' }
WhatwgRegExp >> groupsOf: aString [
	"Answer what each group kept, with nil for a group that did not take part. Answer nil when I do not match aString."

	| matcher |
	matcher := self matcherOn: aString.
	^ (matcher run: start) ifTrue: [ (1 to: groupCount) collect: [ :number | matcher groupAt: number ] as: Array ]
]

{ #category : 'private' }
WhatwgRegExp >> matcherOn: aString [

	^ WhatwgRegExpMatcher on: (self asciiOf: aString) registers: registerCount states: stateCount
]

{ #category : 'matching' }
WhatwgRegExp >> matches: aString [
	"Answer whether I match aString from its first character."

	^ (self matcherOn: aString) run: start
]

{ #category : 'printing' }
WhatwgRegExp >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: source;
		nextPut: $)
]

{ #category : 'initialization' }
WhatwgRegExp >> setSource: aString ignoringCase: aBoolean [
	"What follows a back reference depends on what the groups kept. Then the matcher cannot remember the states that failed."

	| parser compiler |
	source := aString.
	parser := WhatwgRegExpParser parse: aString ignoringCase: aBoolean.
	groupCount := parser groupCount.
	compiler := WhatwgRegExpCompiler groupCount: groupCount.
	start := parser node compileBefore: WhatwgRegExpAccept uniqueInstance on: compiler.
	registerCount := compiler registerCount.
	parser hasReferences ifFalse: [ stateCount := compiler stateCount ]
]

{ #category : 'accessing' }
WhatwgRegExp >> source [

	^ source
]

{ #category : 'matching' }
WhatwgRegExp >> startReadIn: aString [
	"Answer the longest start of aString that I can read. When I do not match, this shows where the trouble is."

	| matcher |
	matcher := self matcherOn: aString.
	^ (matcher run: start)
		  ifTrue: [ aString ]
		  ifFalse: [ aString copyFrom: 1 to: matcher furthest - 1 ]
]
