"
I succeed between a character of a word and one that is not, or anywhere else when I am negative.
"
Class {
	#name : 'WhatwgRegExpWordBoundary',
	#superclass : 'WhatwgRegExpInstruction',
	#instVars : [
		'isNegative'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpWordBoundary class >> flag: aBoolean next: anInstruction [

	^ (self next: anInstruction) setFlag: aBoolean
]

{ #category : 'matching' }
WhatwgRegExpWordBoundary >> executeOn: aMatcher [

	^ ((self isWordAt: aMatcher position - 1 on: aMatcher) = (self isWordAt: aMatcher position on: aMatcher)) = isNegative
		  ifTrue: [ next ]
]

{ #category : 'private' }
WhatwgRegExpWordBoundary >> isWordAt: aPosition on: aMatcher [

	| character |
	(aPosition between: 1 and: aMatcher size) ifFalse: [ ^ false ].
	character := aMatcher input at: aPosition.
	^ character isAlphaNumeric or: [ character = $_ ]
]

{ #category : 'initialization' }
WhatwgRegExpWordBoundary >> setFlag: aBoolean [

	isNegative := aBoolean
]
