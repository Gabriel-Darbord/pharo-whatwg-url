"
I am a group between parentheses that keeps what it reads, as `(a)` or `(?<name>a)`.
"
Class {
	#name : 'WhatwgRegExpGroupNode',
	#superclass : 'WhatwgRegExpNode',
	#instVars : [
		'node',
		'number'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpGroupNode class >> number: anInteger node: aNode [

	^ self new setNumber: anInteger node: aNode
]

{ #category : 'testing' }
WhatwgRegExpGroupNode >> canBeEmpty [

	^ node canBeEmpty
]

{ #category : 'compiling' }
WhatwgRegExpGroupNode >> compileBefore: anInstruction on: aCompiler [
	"The registers 2n - 1 and 2n have the start and the end of the group n."

	| first last |
	first := number * 2 - 1.
	last := number * 2.
	aCompiler isBackward ifTrue: [
		first := last.
		last := number * 2 - 1 ].
	^ WhatwgRegExpSave
		  register: first
		  next: (node compileBefore: (WhatwgRegExpSave register: last next: anInstruction) on: aCompiler)
]

{ #category : 'initialization' }
WhatwgRegExpGroupNode >> setNumber: anInteger node: aNode [

	number := anInteger.
	node := aNode
]
