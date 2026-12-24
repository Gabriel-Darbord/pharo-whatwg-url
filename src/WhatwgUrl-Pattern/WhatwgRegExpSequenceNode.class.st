"
I am parts that follow each other. Without any part I read nothing and always succeed.
"
Class {
	#name : 'WhatwgRegExpSequenceNode',
	#superclass : 'WhatwgRegExpNode',
	#instVars : [
		'nodes'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpSequenceNode class >> nodes: someNodes [

	^ self new setNodes: someNodes
]

{ #category : 'testing' }
WhatwgRegExpSequenceNode >> canBeEmpty [

	^ nodes allSatisfy: [ :each | each canBeEmpty ]
]

{ #category : 'compiling' }
WhatwgRegExpSequenceNode >> compileBefore: anInstruction on: aCompiler [
	"When the text is read backward, my last part is read first."

	aCompiler isBackward ifTrue: [
		^ nodes inject: anInstruction into: [ :next :each | each compileBefore: next on: aCompiler ] ].
	^ self compileForwardBefore: anInstruction on: aCompiler
]

{ #category : 'compiling' }
WhatwgRegExpSequenceNode >> compileForwardBefore: anInstruction on: aCompiler [
	"Characters that follow each other are read by one instruction."

	| instruction index first |
	instruction := anInstruction.
	index := nodes size.
	[ index > 0 ] whileTrue: [
		first := self startOfTextEndingAt: index.
		instruction := first < index
			               ifTrue: [
				               WhatwgRegExpText
					               string: ((nodes copyFrom: first to: index) collect: [ :each | each literal ] as: String)
					               next: instruction ]
			               ifFalse: [ (nodes at: index) compileBefore: instruction on: aCompiler ].
		index := first - 1 ].
	^ instruction
]

{ #category : 'initialization' }
WhatwgRegExpSequenceNode >> setNodes: someNodes [

	nodes := someNodes
]

{ #category : 'private' }
WhatwgRegExpSequenceNode >> startOfTextEndingAt: anIndex [

	| index |
	(nodes at: anIndex) literal ifNil: [ ^ anIndex ].
	index := anIndex.
	[ index > 1 and: [ (nodes at: index - 1) literal isNotNil ] ] whileTrue: [ index := index - 1 ].
	^ index
]
