"
I say how far the pattern of one component could read an address. `readStart` is the longest start of `input` that the pattern can read, or nil when it matches all of it.

```
((WhatwgUrlPattern from: 'https://example.com/a/:id') explain: 'https://example.com/b/1') failures first readStart >>> '/'
```
"
Class {
	#name : 'WhatwgUrlPatternTrial',
	#superclass : 'Object',
	#instVars : [
		'component',
		'pattern',
		'input',
		'readStart'
	],
	#category : 'WhatwgUrl-Pattern-Pattern',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Pattern'
}

{ #category : 'instance creation' }
WhatwgUrlPatternTrial class >> component: aSymbol pattern: aPattern input: aString readStart: aStringOrNil [

	^ self new setComponent: aSymbol pattern: aPattern input: aString readStart: aStringOrNil
]

{ #category : 'accessing' }
WhatwgUrlPatternTrial >> component [

	^ component
]

{ #category : 'accessing' }
WhatwgUrlPatternTrial >> input [

	^ input
]

{ #category : 'testing' }
WhatwgUrlPatternTrial >> isMatch [

	^ readStart isNil
]

{ #category : 'accessing' }
WhatwgUrlPatternTrial >> pattern [

	^ pattern
]

{ #category : 'printing' }
WhatwgUrlPatternTrial >> printOn: aStream [

	aStream
		nextPutAll: 'The ';
		nextPutAll: component;
		space;
		print: input;
		nextPutAll: (self isMatch
				 ifTrue: [ ' matches ' ]
				 ifFalse: [ ' does not match ' ]);
		print: pattern.
	self isMatch ifFalse: [
		aStream
			nextPutAll: ': the pattern reads ';
			print: readStart;
			nextPutAll: ' and no more' ].
	aStream nextPut: $.
]

{ #category : 'accessing' }
WhatwgUrlPatternTrial >> readStart [
	"Answer the longest start of the input that the pattern can read, or nil when the input matches."

	^ readStart
]

{ #category : 'initialization' }
WhatwgUrlPatternTrial >> setComponent: aSymbol pattern: aPattern input: aString readStart: aStringOrNil [

	component := aSymbol.
	pattern := aPattern.
	input := aString.
	readStart := aStringOrNil
]
