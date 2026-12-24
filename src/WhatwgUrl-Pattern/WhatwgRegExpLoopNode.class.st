"
I am a part with a quantifier, as `a*` or `(?:ab){2,3}?`. `maximum` is nil when there is none.

The groups from `firstGroup` to `lastGroup` are inside me. Each turn starts by forgetting what they kept.
"
Class {
	#name : 'WhatwgRegExpLoopNode',
	#superclass : 'WhatwgRegExpNode',
	#instVars : [
		'node',
		'minimum',
		'maximum',
		'isGreedy',
		'firstGroup',
		'lastGroup'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpLoopNode class >> node: aNode minimum: aMinimum maximum: aMaximumOrNil isGreedy: aBoolean firstGroup: firstNumber lastGroup: lastNumber [

	^ self new
		  setNode: aNode
		  minimum: aMinimum
		  maximum: aMaximumOrNil
		  isGreedy: aBoolean
		  firstGroup: firstNumber
		  lastGroup: lastNumber
]

{ #category : 'testing' }
WhatwgRegExpLoopNode >> canBeEmpty [

	^ minimum = 0 or: [ node canBeEmpty ]
]

{ #category : 'compiling' }
WhatwgRegExpLoopNode >> compileBefore: anInstruction on: aCompiler [

	maximum = 0 ifTrue: [ ^ anInstruction ].
	(maximum = 1 and: [ minimum = 1 ]) ifTrue: [ ^ node compileBefore: anInstruction on: aCompiler ].
	^ node compileLoop: self before: anInstruction on: aCompiler
]

{ #category : 'compiling' }
WhatwgRegExpLoopNode >> compileGeneralBefore: anInstruction on: aCompiler [
	"A part that always reads something and is there once or not at all needs no count."

	| loop body |
	(maximum = 1 and: [ minimum = 0 and: [ node canBeEmpty not ] ]) ifTrue: [
		body := node compileBefore: anInstruction on: aCompiler.
		^ aCompiler placeBranch: (isGreedy
				   ifTrue: [ WhatwgRegExpChoice first: body second: anInstruction ]
				   ifFalse: [ WhatwgRegExpChoice first: anInstruction second: body ]) ].
	loop := WhatwgRegExpLoop
		        minimum: minimum
		        maximum: maximum
		        isGreedy: isGreedy
		        checksProgress: node canBeEmpty
		        next: anInstruction.
	loop firstRegister: firstGroup * 2 - 1 lastRegister: lastGroup * 2.
	loop countRegister: aCompiler newRegister startRegister: aCompiler newRegister.
	aCompiler placeBranch: loop.
	aCompiler inside: loop do: [ loop body: (node compileBefore: loop on: aCompiler) ].
	^ WhatwgRegExpLoopStart next: loop
]

{ #category : 'testing' }
WhatwgRegExpLoopNode >> isGreedy [

	^ isGreedy
]

{ #category : 'accessing' }
WhatwgRegExpLoopNode >> maximum [
	"Answer the largest number of turns, or nil when there is no limit."

	^ maximum
]

{ #category : 'accessing' }
WhatwgRegExpLoopNode >> minimum [

	^ minimum
]

{ #category : 'initialization' }
WhatwgRegExpLoopNode >> setNode: aNode minimum: aMinimum maximum: aMaximumOrNil isGreedy: aBoolean firstGroup: firstNumber lastGroup: lastNumber [

	node := aNode.
	minimum := aMinimum.
	maximum := aMaximumOrNil.
	isGreedy := aBoolean.
	firstGroup := firstNumber.
	lastGroup := lastNumber
]
