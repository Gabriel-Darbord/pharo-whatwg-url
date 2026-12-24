"
I read one character of a set. `mask` has one bit for each ASCII character that I accept.
"
Class {
	#name : 'WhatwgRegExpSetNode',
	#superclass : 'WhatwgRegExpNode',
	#instVars : [
		'mask'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpSetNode class >> mask: anInteger [

	^ self new setMask: anInteger
]

{ #category : 'testing' }
WhatwgRegExpSetNode >> canBeEmpty [

	^ false
]

{ #category : 'compiling' }
WhatwgRegExpSetNode >> compileBefore: anInstruction on: aCompiler [

	^ WhatwgRegExpSet mask: mask isBackward: aCompiler isBackward next: anInstruction
]

{ #category : 'compiling' }
WhatwgRegExpSetNode >> compileLoop: aLoopNode before: anInstruction on: aCompiler [

	aCompiler isBackward ifTrue: [ ^ super compileLoop: aLoopNode before: anInstruction on: aCompiler ].
	^ aCompiler placeBranch: ((aLoopNode isGreedy
			   ifTrue: [ WhatwgRegExpGreedyRepeat ]
			   ifFalse: [ WhatwgRegExpLazyRepeat ])
			   mask: mask
			   minimum: aLoopNode minimum
			   maximum: aLoopNode maximum
			   next: anInstruction)
]

{ #category : 'accessing' }
WhatwgRegExpSetNode >> literal [

	^ (mask > 0 and: [ (mask bitAnd: mask - 1) = 0 ]) ifTrue: [ Character value: mask highBit - 1 ]
]

{ #category : 'accessing' }
WhatwgRegExpSetNode >> mask [

	^ mask
]

{ #category : 'initialization' }
WhatwgRegExpSetNode >> setMask: anInteger [

	mask := anInteger
]
