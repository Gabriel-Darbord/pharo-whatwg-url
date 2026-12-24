"
I am the alternatives between `|`. The first one that lets the rest succeed is taken.
"
Class {
	#name : 'WhatwgRegExpChoiceNode',
	#superclass : 'WhatwgRegExpNode',
	#instVars : [
		'nodes'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpChoiceNode class >> nodes: someNodes [

	^ self new setNodes: someNodes
]

{ #category : 'testing' }
WhatwgRegExpChoiceNode >> canBeEmpty [

	^ nodes anySatisfy: [ :each | each canBeEmpty ]
]

{ #category : 'compiling' }
WhatwgRegExpChoiceNode >> compileBefore: anInstruction on: aCompiler [

	| instruction |
	instruction := nodes last compileBefore: anInstruction on: aCompiler.
	nodes allButLast reverseDo: [ :each |
		instruction := aCompiler placeBranch:
			               (WhatwgRegExpChoice first: (each compileBefore: anInstruction on: aCompiler) second: instruction) ].
	^ instruction
]

{ #category : 'initialization' }
WhatwgRegExpChoiceNode >> setNodes: someNodes [

	nodes := someNodes
]
