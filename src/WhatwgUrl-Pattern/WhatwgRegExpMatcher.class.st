"
I am one match of a regular expression against a text. I hold all that changes during it.

I try the ways one after the other, as ECMAScript says. After a number of steps I begin to remember which states failed, so that no state is tried twice. When a match still takes more steps than my limit, I signal a `WhatwgRegExpLimitError`.
"
Class {
	#name : 'WhatwgRegExpMatcher',
	#superclass : 'Object',
	#instVars : [
		'input',
		'size',
		'position',
		'registers',
		'stack',
		'top',
		'visited',
		'remembers',
		'isSparse',
		'stateCount',
		'steps',
		'memoryStart',
		'limit',
		'furthest'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'constants' }
WhatwgRegExpMatcher class >> largestTable [
	"Answer how many bytes the memory of the states can have with one byte for each of them."

	^ 16000000
]

{ #category : 'instance creation' }
WhatwgRegExpMatcher class >> on: aString registers: aRegisterCount states: aStateCountOrNil [

	^ self new setInput: aString registerCount: aRegisterCount stateCount: aStateCountOrNil
]

{ #category : 'constants' }
WhatwgRegExpMatcher class >> stepLimitFor: aSize states: aStateCountOrNil [
	"Answer how many steps a match against a text of aSize characters can take. When the memory has a place for each state, no state is tried twice, and a pattern without a regular expression takes about 5 steps for each: 10 are enough. When it has not, or when there is no memory, the steps could go on without an end."

	| stepsForEachCharacter |
	stepsForEachCharacter := (aStateCountOrNil isNotNil and: [ aStateCountOrNil * (aSize + 1) <= self largestTable ])
		                         ifTrue: [ 100 max: 10 * aStateCountOrNil ]
		                         ifFalse: [ 100 ].
	^ 1000000 + (stepsForEachCharacter * aSize)
]

{ #category : 'constants' }
WhatwgRegExpMatcher class >> stepsBeforeMemoryFor: aSize [
	"Most matches read the text once: they need no memory. Answer after how many steps a match against a text of aSize characters begins to remember."

	^ 1000 + (4 * aSize)
]

{ #category : 'matching' }
WhatwgRegExpMatcher >> countSteps: anInteger [

	steps := steps + anInteger.
	steps > limit ifTrue: [ self signalLimit ]
]

{ #category : 'private' }
WhatwgRegExpMatcher >> fail [

	furthest := furthest max: position.
	(steps > memoryStart and: [ remembers not and: [ stateCount isNotNil ] ]) ifTrue: [ self startMemory ]
]

{ #category : 'private' }
WhatwgRegExpMatcher >> forgetChoicesAbove: bottom [
	"A look that succeeded is not tried in another way. The former values of the registers stay on the stack."

	| restore kept |
	restore := WhatwgRegExpRestore uniqueInstance.
	kept := bottom.
	bottom + 1 to: top by: 3 do: [ :index |
		(stack at: index) == restore ifTrue: [
			stack replaceFrom: kept + 1 to: kept + 3 with: stack startingAt: index.
			kept := kept + 3 ] ].
	top := kept
]

{ #category : 'accessing' }
WhatwgRegExpMatcher >> furthest [
	"Answer the last place that I came to."

	^ furthest
]

{ #category : 'accessing' }
WhatwgRegExpMatcher >> groupAt: aNumber [
	"Answer what the group aNumber kept, or nil when it kept nothing."

	| start end |
	start := registers at: aNumber * 2 - 1.
	end := registers at: aNumber * 2.
	^ (start isNotNil and: [ end isNotNil ]) ifTrue: [ input copyFrom: start to: end - 1 ]
]

{ #category : 'accessing' }
WhatwgRegExpMatcher >> input [

	^ input
]

{ #category : 'testing' }
WhatwgRegExpMatcher >> isLineTerminatorAt: aPosition [
	"The other line terminators of ECMAScript are not in ASCII."

	| code |
	code := input byteAt: aPosition.
	^ code = 10 or: [ code = 13 ]
]

{ #category : 'matching' }
WhatwgRegExpMatcher >> look: anInstruction [
	"Answer whether anInstruction fits from here, and stay here. A state that failed inside a look did not fail outside of it, nor in another look, so the memory is put aside."

	| start bottom outerFurthest outerVisited outerRemembers outerSparse outerMemoryStart isFound |
	start := position.
	bottom := top.
	outerFurthest := furthest.
	outerVisited := visited.
	outerRemembers := remembers.
	outerSparse := isSparse.
	outerMemoryStart := memoryStart.
	remembers := false.
	memoryStart := steps + (self class stepsBeforeMemoryFor: size).
	isFound := self run: anInstruction.
	isFound ifTrue: [ self forgetChoicesAbove: bottom ].
	position := start.
	furthest := outerFurthest.
	visited := outerVisited.
	remembers := outerRemembers.
	isSparse := outerSparse.
	memoryStart := outerMemoryStart.
	^ isFound
]

{ #category : 'accessing' }
WhatwgRegExpMatcher >> position [

	^ position
]

{ #category : 'accessing' }
WhatwgRegExpMatcher >> position: anInteger [

	position := anInteger
]

{ #category : 'matching' }
WhatwgRegExpMatcher >> push: anInstruction with: anObject with: anotherObject [

	top + 3 > stack size ifTrue: [ stack := stack grownBy: stack size ].
	stack at: top + 1 put: anInstruction.
	stack at: top + 2 put: anObject.
	stack at: top + 3 put: anotherObject.
	top := top + 3
]

{ #category : 'accessing' }
WhatwgRegExpMatcher >> registerAt: anIndex [

	^ registers at: anIndex
]

{ #category : 'matching' }
WhatwgRegExpMatcher >> registerAt: anIndex put: aValue [
	"Change the register, and leave its former value on the stack for the way back."

	self push: WhatwgRegExpRestore uniqueInstance with: anIndex with: (registers at: anIndex).
	registers at: anIndex put: aValue
]

{ #category : 'matching' }
WhatwgRegExpMatcher >> rememberState: aState at: aPosition [
	"Answer whether I already remembered this state."

	| index |
	index := aState * (size + 1) + aPosition.
	isSparse ifTrue: [
		(visited includes: index) ifTrue: [ ^ true ].
		visited add: index.
		^ false ].
	(visited at: index) = 1 ifTrue: [ ^ true ].
	visited at: index put: 1.
	^ false
]

{ #category : 'accessing' }
WhatwgRegExpMatcher >> remembers [
	"Do I remember the states that failed?"

	^ remembers
]

{ #category : 'matching' }
WhatwgRegExpMatcher >> restoreRegister: anIndex to: aValue [

	registers at: anIndex put: aValue
]

{ #category : 'matching' }
WhatwgRegExpMatcher >> run: anInstruction [
	"Answer whether anInstruction and those after it fit the text from my position."

	| accept bottom instruction |
	accept := WhatwgRegExpAccept uniqueInstance.
	bottom := top.
	instruction := anInstruction.
	[ instruction == accept ] whileFalse: [
		self countSteps: 1.
		instruction := instruction executeOn: self.
		[ instruction isNil ] whileTrue: [
			self fail.
			top = bottom ifTrue: [ ^ false ].
			top := top - 3.
			instruction := (stack at: top + 1) resumeOn: self with: (stack at: top + 2) with: (stack at: top + 3) ] ].
	^ true
]

{ #category : 'initialization' }
WhatwgRegExpMatcher >> setInput: aString registerCount: aRegisterCount stateCount: aStateCountOrNil [

	input := aString.
	size := aString size.
	position := 1.
	furthest := 1.
	registers := Array new: aRegisterCount.
	stack := Array new: 48.
	top := 0.
	steps := 0.
	stateCount := aStateCountOrNil.
	remembers := false.
	memoryStart := self class stepsBeforeMemoryFor: size.
	limit := self class stepLimitFor: size states: stateCount
]

{ #category : 'private' }
WhatwgRegExpMatcher >> signalLimit [

	WhatwgRegExpLimitError signal:
		('The match was given up after {1} steps: it is not known whether the text of {2} characters matches.' format: {
				 limit.
				 size })
]

{ #category : 'accessing' }
WhatwgRegExpMatcher >> size [

	^ size
]

{ #category : 'private' }
WhatwgRegExpMatcher >> startMemory [
	"One byte for each state is the fastest. When there are too many of them, only those that I come to have a place. A look starts a memory each time, so the time to make the bytes counts as steps too."

	| count |
	count := stateCount * (size + 1).
	isSparse := count > self class largestTable.
	visited := isSparse
		           ifTrue: [ Set new ]
		           ifFalse: [
				           self countSteps: count // 16.
				           ByteArray new: count ].
	remembers := true
]
