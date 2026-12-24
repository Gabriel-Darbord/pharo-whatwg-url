"
I know where the pattern of one component comes from: the text that the caller gave, and how far the pattern begins in it. So an error in the pattern has its place in the text of the caller.

```
[ (WhatwgPatternLocation component: #hash text: 'https://example.com/#(' offset: 21) fail: 'there is no )' at: 1 ]
	on: WhatwgUrlPatternError
	do: [ :error | error position ] >>> 22
```
"
Class {
	#name : 'WhatwgPatternLocation',
	#superclass : 'Object',
	#instVars : [
		'component',
		'text',
		'offset'
	],
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'instance creation' }
WhatwgPatternLocation class >> component: aSymbol text: aString offset: anInteger [

	^ self new
		  component: aSymbol text: aString offset: anInteger;
		  yourself
]

{ #category : 'accessing' }
WhatwgPatternLocation >> component [

	^ component
]

{ #category : 'initialization' }
WhatwgPatternLocation >> component: aSymbol text: aString offset: anInteger [

	component := aSymbol.
	text := aString.
	offset := anInteger
]

{ #category : 'signalling' }
WhatwgPatternLocation >> fail: aReason at: anInteger [
	"Signal that the pattern cannot be read at its character anInteger. What comes from the base has no text."

	| position |
	position := offset + anInteger.
	^ WhatwgUrlPatternError new
		  component: component
		  input: text
		  position: ((text isNotNil and: [ position between: 1 and: text size + 1 ]) ifTrue: [ position ])
		  reason: aReason;
		  signal
]

{ #category : 'converting' }
WhatwgPatternLocation >> movedBy: anInteger [
	"Answer the location of a pattern that begins later in the same text, or before it when anInteger is negative."

	^ self class component: component text: text offset: offset + anInteger
]
