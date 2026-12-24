"
I read one character of a set, after the place of the matcher or before it.
"
Class {
	#name : 'WhatwgRegExpSet',
	#superclass : 'WhatwgRegExpInstruction',
	#instVars : [
		'mask',
		'table',
		'isBackward'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpSet class >> mask: anInteger isBackward: aBoolean next: anInstruction [

	^ (self next: anInstruction) setMask: anInteger isBackward: aBoolean
]

{ #category : 'matching' }
WhatwgRegExpSet >> executeOn: aMatcher [

	| position |
	position := aMatcher position.
	isBackward ifTrue: [
		(position > 1 and: [ table at: (aMatcher input byteAt: position - 1) + 1 ]) ifFalse: [ ^ nil ].
		aMatcher position: position - 1.
		^ next ].
	(position <= aMatcher size and: [ table at: (aMatcher input byteAt: position) + 1 ]) ifFalse: [ ^ nil ].
	aMatcher position: position + 1.
	^ next
]

{ #category : 'accessing' }
WhatwgRegExpSet >> followers [

	^ isBackward
		  ifTrue: [ WhatwgRegExpAccept uniqueInstance followers ]
		  ifFalse: [ mask ]
]

{ #category : 'initialization' }
WhatwgRegExpSet >> setMask: anInteger isBackward: aBoolean [

	mask := anInteger.
	isBackward := aBoolean.
	table := self tableOf: mask
]
