"
I read again what a group kept: `\1` or `\k<name>`.

`reference` is the number or the name as written. A reference can come before its group, so the parser gives me the `numbers` of the groups at the end. A name can have several groups, in different alternatives.
"
Class {
	#name : 'WhatwgRegExpBackreferenceNode',
	#superclass : 'WhatwgRegExpNode',
	#instVars : [
		'reference',
		'position',
		'numbers',
		'isIgnoringCase'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpBackreferenceNode class >> to: aNumberOrName at: aPosition ignoringCase: aBoolean [

	^ self new setReference: aNumberOrName position: aPosition ignoringCase: aBoolean
]

{ #category : 'testing' }
WhatwgRegExpBackreferenceNode >> canBeEmpty [

	^ true
]

{ #category : 'compiling' }
WhatwgRegExpBackreferenceNode >> compileBefore: anInstruction on: aCompiler [

	^ WhatwgRegExpBackreference
		  numbers: numbers
		  isIgnoringCase: isIgnoringCase
		  isBackward: aCompiler isBackward
		  next: anInstruction
]

{ #category : 'accessing' }
WhatwgRegExpBackreferenceNode >> numbers: someIntegers [

	numbers := someIntegers
]

{ #category : 'accessing' }
WhatwgRegExpBackreferenceNode >> position [

	^ position
]

{ #category : 'accessing' }
WhatwgRegExpBackreferenceNode >> reference [

	^ reference
]

{ #category : 'initialization' }
WhatwgRegExpBackreferenceNode >> setReference: aNumberOrName position: aPosition ignoringCase: aBoolean [

	reference := aNumberOrName.
	position := aPosition.
	isIgnoringCase := aBoolean
]
