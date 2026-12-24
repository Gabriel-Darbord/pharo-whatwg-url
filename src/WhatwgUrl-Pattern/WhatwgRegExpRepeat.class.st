"
I read a character of a set several times. It is what most patterns do, so I do it without a loop.

`followers` says which characters can come after me, and whether the end can. I do not try the places where the rest must fail.
"
Class {
	#name : 'WhatwgRegExpRepeat',
	#superclass : 'WhatwgRegExpBranch',
	#instVars : [
		'mask',
		'table',
		'minimum',
		'maximum',
		'followers',
		'followerTable'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpRepeat class >> mask: anInteger minimum: aMinimum maximum: aMaximumOrNil next: anInstruction [

	^ (self next: anInstruction) setMask: anInteger minimum: aMinimum maximum: aMaximumOrNil
]

{ #category : 'private' }
WhatwgRegExpRepeat >> canGoOnAt: aPosition on: aMatcher [

	^ followerTable at: (aPosition > aMatcher size
			   ifTrue: [ 129 ]
			   ifFalse: [ (aMatcher input byteAt: aPosition) + 1 ])
]

{ #category : 'accessing' }
WhatwgRegExpRepeat >> followers [

	^ followers
]

{ #category : 'private' }
WhatwgRegExpRepeat >> isTried: aPosition on: aMatcher [
	"When there is a maximum, how far I can go depends on where I started. Then isTriedFrom:on: is the one to ask."

	^ maximum isNil and: [ self isTriedAt: aPosition on: aMatcher ]
]

{ #category : 'private' }
WhatwgRegExpRepeat >> isTriedFrom: aPosition on: aMatcher [
	"Did I already start from this place, in vain? Without a maximum I remember each place that I come to instead."

	^ maximum isNotNil and: [ self isTriedAt: aPosition on: aMatcher ]
]

{ #category : 'private' }
WhatwgRegExpRepeat >> lastFrom: aPosition on: aMatcher [
	"Answer the last place that I can come to from aPosition."

	| end |
	end := aMatcher size + 1.
	^ maximum
		  ifNil: [ end ]
		  ifNotNil: [ aPosition + maximum min: end ]
]

{ #category : 'private' }
WhatwgRegExpRepeat >> readFrom: aPosition upTo: lastPosition on: aMatcher [
	"Answer the place of the first character that I do not accept."

	| input position |
	input := aMatcher input.
	position := aPosition.
	[ position < lastPosition and: [ table at: (input byteAt: position) + 1 ] ] whileTrue: [ position := position + 1 ].
	aMatcher countSteps: position - aPosition.
	^ position
]

{ #category : 'initialization' }
WhatwgRegExpRepeat >> setMask: anInteger minimum: aMinimum maximum: aMaximumOrNil [

	mask := anInteger.
	minimum := aMinimum.
	maximum := aMaximumOrNil.
	table := self tableOf: mask.
	followerTable := self tableOf: next followers.
	followers := minimum = 0
		             ifTrue: [ mask bitOr: next followers ]
		             ifFalse: [ mask ]
]
