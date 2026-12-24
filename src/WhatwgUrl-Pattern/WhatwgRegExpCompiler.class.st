"
I know what is common to the instructions of one regular expression while they are made: the direction of reading, the loops around the current part, and how many registers and states there are.
"
Class {
	#name : 'WhatwgRegExpCompiler',
	#superclass : 'Object',
	#instVars : [
		'isBackward',
		'loops',
		'stateCount',
		'registerCount'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpCompiler class >> groupCount: anInteger [

	^ self new setGroupCount: anInteger
]

{ #category : 'compiling' }
WhatwgRegExpCompiler >> inside: aLoop do: aBlock [

	| outer |
	outer := loops.
	loops := outer copyWith: aLoop.
	^ aBlock ensure: [ loops := outer ]
]

{ #category : 'testing' }
WhatwgRegExpCompiler >> isBackward [

	^ isBackward
]

{ #category : 'compiling' }
WhatwgRegExpCompiler >> newRegister [

	^ registerCount := registerCount + 1
]

{ #category : 'compiling' }
WhatwgRegExpCompiler >> placeBranch: aBranch [
	"Give aBranch the numbers of its states."

	aBranch loops: loops firstState: stateCount.
	stateCount := stateCount + aBranch stateCount.
	^ aBranch
]

{ #category : 'compiling' }
WhatwgRegExpCompiler >> reading: aBoolean do: aBlock [
	"Compile with aBlock a part that is read backward when aBoolean is true."

	| outer |
	outer := isBackward.
	isBackward := aBoolean.
	^ aBlock ensure: [ isBackward := outer ]
]

{ #category : 'accessing' }
WhatwgRegExpCompiler >> registerCount [

	^ registerCount
]

{ #category : 'initialization' }
WhatwgRegExpCompiler >> setGroupCount: anInteger [

	registerCount := anInteger * 2.
	stateCount := 0.
	loops := #(  ).
	isBackward := false
]

{ #category : 'accessing' }
WhatwgRegExpCompiler >> stateCount [

	^ stateCount
]
