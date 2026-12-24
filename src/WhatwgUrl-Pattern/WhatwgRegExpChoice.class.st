"
I try `next`, then `alternative`.
"
Class {
	#name : 'WhatwgRegExpChoice',
	#superclass : 'WhatwgRegExpBranch',
	#instVars : [
		'alternative',
		'followers'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpChoice class >> first: anInstruction second: anotherInstruction [

	^ (self next: anInstruction) setAlternative: anotherInstruction
]

{ #category : 'matching' }
WhatwgRegExpChoice >> executeOn: aMatcher [

	(self isTriedAt: aMatcher position on: aMatcher) ifTrue: [ ^ nil ].
	aMatcher push: self with: aMatcher position with: nil.
	^ next
]

{ #category : 'accessing' }
WhatwgRegExpChoice >> followers [

	^ followers
]

{ #category : 'matching' }
WhatwgRegExpChoice >> resumeOn: aMatcher with: aPosition with: anObject [

	aMatcher position: aPosition.
	^ alternative
]

{ #category : 'initialization' }
WhatwgRegExpChoice >> setAlternative: anInstruction [

	alternative := anInstruction.
	followers := next followers bitOr: alternative followers
]
