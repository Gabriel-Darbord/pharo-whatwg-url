"
I say that a regular expression is not one of ECMAScript with the flag `v`. I know the position of the first character that I cannot accept, and the reason in words.

```smalltalk
[ WhatwgRegExp on: 'a{2,1}' ] on: WhatwgRegExpSyntaxError do: [ :error | error position ] >>> 2
```
"
Class {
	#name : 'WhatwgRegExpSyntaxError',
	#superclass : 'Error',
	#instVars : [
		'position'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'signaling' }
WhatwgRegExpSyntaxError class >> signal: aReason at: aPosition [
	^ self new position: aPosition; signal: aReason
]

{ #category : 'accessing' }
WhatwgRegExpSyntaxError >> position [
	^ position
]

{ #category : 'accessing' }
WhatwgRegExpSyntaxError >> position: anInteger [
	position := anInteger
]
