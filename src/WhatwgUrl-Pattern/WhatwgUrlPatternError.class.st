"
I am signalled when a string or a dictionary is no URL pattern. The standard throws a TypeError there. I know the text that is wrong, the place in it, and the reason.

```
[ WhatwgUrlPattern from: 'https://example.com/:a/:a' ] on: WhatwgUrlPatternError do: [ :error | error position ] >>> 24
```

#position counts from 1, in the string that the caller gave. It is nil when the pattern is wrong as a whole, or when the wrong text comes from the base address. #component is the name of the part of the address, or nil.
"
Class {
	#name : 'WhatwgUrlPatternError',
	#superclass : 'Error',
	#instVars : [
		'component',
		'input',
		'position',
		'reason'
	],
	#category : 'WhatwgUrl-Pattern-Pattern',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Pattern'
}

{ #category : 'signalling' }
WhatwgUrlPatternError class >> signal: aReason [
	"For what is wrong as a whole."

	^ self new
		  component: nil
		  input: nil
		  position: nil
		  reason: aReason;
		  signal
]

{ #category : 'accessing' }
WhatwgUrlPatternError >> component [
	"Answer the name of the part of the address whose pattern is wrong, such as #pathname, or nil."

	^ component
]

{ #category : 'initialization' }
WhatwgUrlPatternError >> component: aSymbol input: aString position: anInteger reason: aReason [

	component := aSymbol.
	input := aString.
	position := anInteger.
	reason := aReason
]

{ #category : 'accessing' }
WhatwgUrlPatternError >> input [
	"Answer the text that is wrong: the pattern string, or one value of the dictionary."

	^ input
]

{ #category : 'accessing' }
WhatwgUrlPatternError >> messageText [

	^ messageText ifNil: [
			  messageText := String streamContents: [ :out |
					                 out nextPutAll: 'Not a valid URL pattern'.
					                 input ifNotNil: [
							                 out
								                 nextPutAll: ': ';
								                 print: (input contractTo: 100) ].
					                 component ifNotNil: [
							                 out
								                 nextPutAll: ', in the ';
								                 nextPutAll: component ].
					                 position ifNotNil: [
							                 out
								                 nextPutAll: ', at position ';
								                 print: position ].
					                 out
						                 nextPutAll: '. The reason: ';
						                 nextPutAll: reason;
						                 nextPut: $. ] ]
]

{ #category : 'accessing' }
WhatwgUrlPatternError >> position [
	"Answer the index in the input of the first character that cannot be read, or nil."

	^ position
]

{ #category : 'accessing' }
WhatwgUrlPatternError >> reason [
	"Answer a sentence without a capital letter nor a full stop."

	^ reason
]
