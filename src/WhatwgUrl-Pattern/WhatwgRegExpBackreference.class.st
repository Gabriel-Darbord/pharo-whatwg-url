"
I read again what one of the groups `numbers` kept. A group that kept nothing is read as an empty text.
"
Class {
	#name : 'WhatwgRegExpBackreference',
	#superclass : 'WhatwgRegExpInstruction',
	#instVars : [
		'numbers',
		'isIgnoringCase',
		'isBackward'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpBackreference class >> numbers: someIntegers isIgnoringCase: caseBoolean isBackward: backwardBoolean next: anInstruction [

	^ (self next: anInstruction) setNumbers: someIntegers isIgnoringCase: caseBoolean isBackward: backwardBoolean
]

{ #category : 'matching' }
WhatwgRegExpBackreference >> executeOn: aMatcher [
	"Of several groups with the same name, at most one kept something."

	| kept start |
	kept := numbers detect: [ :each | (aMatcher groupAt: each) isNotNil ] ifNone: [ ^ next ].
	kept := aMatcher groupAt: kept.
	aMatcher countSteps: kept size.
	start := isBackward
		         ifTrue: [ aMatcher position - kept size ]
		         ifFalse: [ aMatcher position ].
	(start >= 1 and: [ start + kept size - 1 <= aMatcher size ]) ifFalse: [ ^ nil ].
	kept withIndexDo: [ :character :index |
		(self is: character sameAs: (aMatcher input at: start + index - 1)) ifFalse: [ ^ nil ] ].
	aMatcher position: (isBackward
			 ifTrue: [ start ]
			 ifFalse: [ start + kept size ]).
	^ next
]

{ #category : 'accessing' }
WhatwgRegExpBackreference >> followers [

	^ WhatwgRegExpAccept uniqueInstance followers
]

{ #category : 'private' }
WhatwgRegExpBackreference >> is: aCharacter sameAs: anotherCharacter [

	^ aCharacter = anotherCharacter or: [
		  isIgnoringCase and: [ aCharacter asLowercase = anotherCharacter asLowercase ] ]
]

{ #category : 'initialization' }
WhatwgRegExpBackreference >> setNumbers: someIntegers isIgnoringCase: caseBoolean isBackward: backwardBoolean [

	numbers := someIntegers.
	isIgnoringCase := caseBoolean.
	isBackward := backwardBoolean
]
