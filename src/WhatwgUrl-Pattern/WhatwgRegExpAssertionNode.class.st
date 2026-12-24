"
I look at a place in the text and read nothing: `^`, `$`, `\b` or `\B`.
"
Class {
	#name : 'WhatwgRegExpAssertionNode',
	#superclass : 'WhatwgRegExpNode',
	#instVars : [
		'instructionClass',
		'flag'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpAssertionNode class >> endWhenMultiline: aBoolean [

	^ self new setInstructionClass: WhatwgRegExpEnd flag: aBoolean
]

{ #category : 'instance creation' }
WhatwgRegExpAssertionNode class >> startWhenMultiline: aBoolean [

	^ self new setInstructionClass: WhatwgRegExpStart flag: aBoolean
]

{ #category : 'instance creation' }
WhatwgRegExpAssertionNode class >> wordBoundaryNegated: aBoolean [

	^ self new setInstructionClass: WhatwgRegExpWordBoundary flag: aBoolean
]

{ #category : 'testing' }
WhatwgRegExpAssertionNode >> canBeEmpty [

	^ true
]

{ #category : 'compiling' }
WhatwgRegExpAssertionNode >> compileBefore: anInstruction on: aCompiler [

	^ instructionClass flag: flag next: anInstruction
]

{ #category : 'initialization' }
WhatwgRegExpAssertionNode >> setInstructionClass: aClass flag: aBoolean [

	instructionClass := aClass.
	flag := aBoolean
]
