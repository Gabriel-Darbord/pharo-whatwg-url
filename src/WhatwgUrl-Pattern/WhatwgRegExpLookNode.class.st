"
I look at the text after me or before me and read nothing: `(?=a)`, `(?!a)`, `(?<=a)` or `(?<!a)`.
"
Class {
	#name : 'WhatwgRegExpLookNode',
	#superclass : 'WhatwgRegExpNode',
	#instVars : [
		'node',
		'isNegative',
		'isBackward'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpLookNode class >> node: aNode isNegative: negativeBoolean isBackward: backwardBoolean [

	^ self new setNode: aNode isNegative: negativeBoolean isBackward: backwardBoolean
]

{ #category : 'testing' }
WhatwgRegExpLookNode >> canBeEmpty [

	^ true
]

{ #category : 'compiling' }
WhatwgRegExpLookNode >> compileBefore: anInstruction on: aCompiler [

	^ WhatwgRegExpLook
		  body: (aCompiler
				   reading: isBackward
				   do: [ node compileBefore: WhatwgRegExpAccept uniqueInstance on: aCompiler ])
		  isNegative: isNegative
		  next: anInstruction
]

{ #category : 'initialization' }
WhatwgRegExpLookNode >> setNode: aNode isNegative: negativeBoolean isBackward: backwardBoolean [

	node := aNode.
	isNegative := negativeBoolean.
	isBackward := backwardBoolean
]
