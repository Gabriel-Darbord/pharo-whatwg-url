"
I have several ways to go on.

Without a back reference, what comes after me depends only on the place in the text and on the turns of the loops around me. So when I was already tried with the same ones and failed, I fail again without trying: this keeps the time in proportion to the length of the text. `firstState` and the state of the `loops` make the number under which the matcher remembers it.
"
Class {
	#name : 'WhatwgRegExpBranch',
	#superclass : 'WhatwgRegExpInstruction',
	#instVars : [
		'loops',
		'firstState'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'states' }
WhatwgRegExpBranch >> isTriedAt: aPosition on: aMatcher [
	"Was I already tried at this place, in vain? Remember that I am now."

	^ aMatcher remembers and: [ aMatcher rememberState: (self stateAt: aPosition on: aMatcher) at: aPosition ]
]

{ #category : 'initialization' }
WhatwgRegExpBranch >> loops: someLoops firstState: anInteger [

	loops := someLoops.
	firstState := anInteger
]

{ #category : 'states' }
WhatwgRegExpBranch >> stateAt: aPosition on: aMatcher [
	"I am sent for each step, so there is no block here: it would fill the memory with garbage."

	| state |
	state := 0.
	1 to: loops size do: [ :index |
			| loop |
			loop := loops at: index.
			state := state * loop turnStateCount + (loop turnStateAt: aPosition on: aMatcher) ].
	^ firstState + state
]

{ #category : 'states' }
WhatwgRegExpBranch >> stateCount [
	"Answer how many states I have at one place of the text."

	^ loops inject: 1 into: [ :count :each | count * each turnStateCount ]
]
