"
I decide after each turn of a loop whether to do another one.

The matcher keeps the number of turns in one register and the place where the turn started in another. As ECMAScript says, a turn that reads nothing fails once the minimum is reached.
"
Class {
	#name : 'WhatwgRegExpLoop',
	#superclass : 'WhatwgRegExpBranch',
	#instVars : [
		'body',
		'minimum',
		'maximum',
		'isGreedy',
		'firstRegister',
		'lastRegister',
		'countRegister',
		'startRegister',
		'checksProgress'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpLoop class >> minimum: aMinimum maximum: aMaximumOrNil isGreedy: greedyBoolean checksProgress: progressBoolean next: anInstruction [

	^ (self next: anInstruction)
		  setMinimum: aMinimum
		  maximum: aMaximumOrNil
		  isGreedy: greedyBoolean
		  checksProgress: progressBoolean
]

{ #category : 'initialization' }
WhatwgRegExpLoop >> body: anInstruction [

	body := anInstruction
]

{ #category : 'states' }
WhatwgRegExpLoop >> countLimit [
	"Without a maximum, all counts from the minimum on are the same to me."

	^ maximum ifNil: [ minimum ]
]

{ #category : 'initialization' }
WhatwgRegExpLoop >> countRegister: anInteger startRegister: anotherInteger [

	countRegister := anInteger.
	startRegister := anotherInteger
]

{ #category : 'matching' }
WhatwgRegExpLoop >> decideOn: aMatcher [

	| count |
	(self isTriedAt: aMatcher position on: aMatcher) ifTrue: [ ^ nil ].
	count := aMatcher registerAt: countRegister.
	count < minimum ifTrue: [ ^ self turnOn: aMatcher ].
	(maximum isNotNil and: [ count >= maximum ]) ifTrue: [ ^ next ].
	aMatcher push: self with: aMatcher position with: nil.
	^ isGreedy
		  ifTrue: [ self turnOn: aMatcher ]
		  ifFalse: [ next ]
]

{ #category : 'matching' }
WhatwgRegExpLoop >> executeOn: aMatcher [
	"One of my turns is over."

	| count |
	count := aMatcher registerAt: countRegister.
	(checksProgress and: [ count >= minimum and: [ (aMatcher registerAt: startRegister) = aMatcher position ] ]) ifTrue: [ ^ nil ].
	aMatcher registerAt: countRegister put: (count + 1 min: self countLimit).
	^ self decideOn: aMatcher
]

{ #category : 'initialization' }
WhatwgRegExpLoop >> firstRegister: firstInteger lastRegister: lastInteger [

	firstRegister := firstInteger.
	lastRegister := lastInteger
]

{ #category : 'accessing' }
WhatwgRegExpLoop >> followers [
	"I can come back to myself, so I do not look further."

	^ WhatwgRegExpAccept uniqueInstance followers
]

{ #category : 'matching' }
WhatwgRegExpLoop >> resumeOn: aMatcher with: aPosition with: anObject [

	aMatcher position: aPosition.
	^ isGreedy
		  ifTrue: [ next ]
		  ifFalse: [ self turnOn: aMatcher ]
]

{ #category : 'initialization' }
WhatwgRegExpLoop >> setMinimum: aMinimum maximum: aMaximumOrNil isGreedy: greedyBoolean checksProgress: progressBoolean [

	minimum := aMinimum.
	maximum := aMaximumOrNil.
	isGreedy := greedyBoolean.
	checksProgress := progressBoolean
]

{ #category : 'matching' }
WhatwgRegExpLoop >> startOn: aMatcher [

	aMatcher registerAt: countRegister put: 0.
	^ self decideOn: aMatcher
]

{ #category : 'states' }
WhatwgRegExpLoop >> stateAt: aPosition on: aMatcher [

	^ ((super stateAt: aPosition on: aMatcher) - firstState * (self countLimit + 1)) + firstState
	  + (aMatcher registerAt: countRegister)
]

{ #category : 'states' }
WhatwgRegExpLoop >> stateCount [

	^ super stateCount * (self countLimit + 1)
]

{ #category : 'matching' }
WhatwgRegExpLoop >> turnOn: aMatcher [

	aMatcher registerAt: startRegister put: aMatcher position.
	firstRegister to: lastRegister do: [ :register |
		(aMatcher registerAt: register) ifNotNil: [ aMatcher registerAt: register put: nil ] ].
	^ body
]

{ #category : 'states' }
WhatwgRegExpLoop >> turnStateAt: aPosition on: aMatcher [

	| count |
	count := aMatcher registerAt: countRegister.
	checksProgress ifFalse: [ ^ count ].
	^ count * 2 + ((aMatcher registerAt: startRegister) = aPosition
		   ifTrue: [ 0 ]
		   ifFalse: [ 1 ])
]

{ #category : 'states' }
WhatwgRegExpLoop >> turnStateCount [
	"Answer how many states one of my turns can be in. What is inside me goes on in another way when the turn did not read anything yet, because it must."

	^ checksProgress
		  ifTrue: [ (self countLimit + 1) * 2 ]
		  ifFalse: [ self countLimit + 1 ]
]
