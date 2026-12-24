"
I read as few characters as I can, and take one more when the rest fails.
"
Class {
	#name : 'WhatwgRegExpLazyRepeat',
	#superclass : 'WhatwgRegExpRepeat',
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'matching' }
WhatwgRegExpLazyRepeat >> executeOn: aMatcher [

	| start lowest |
	start := aMatcher position.
	(self isTriedFrom: start on: aMatcher) ifTrue: [ ^ nil ].
	lowest := start + minimum.
	(self readFrom: start upTo: (lowest min: aMatcher size + 1) on: aMatcher) = lowest ifFalse: [ ^ nil ].
	^ self goOnFrom: lowest upTo: (self lastFrom: start on: aMatcher) on: aMatcher
]

{ #category : 'private' }
WhatwgRegExpLazyRepeat >> failAt: aPosition from: firstPosition on: aMatcher [

	aMatcher countSteps: aPosition - firstPosition.
	aMatcher position: aPosition.
	^ nil
]

{ #category : 'private' }
WhatwgRegExpLazyRepeat >> goOnFrom: aPosition upTo: lastPosition on: aMatcher [
	"What comes after the place where I stop is left for later, when I can read one character more."

	| input position canRead |
	input := aMatcher input.
	position := aPosition.
	[
	(self isTried: position on: aMatcher) ifTrue: [ ^ self failAt: position from: aPosition on: aMatcher ].
	canRead := position < lastPosition and: [ table at: (input byteAt: position) + 1 ].
	self canGoOnAt: position on: aMatcher ] whileFalse: [
		canRead ifFalse: [ ^ self failAt: position from: aPosition on: aMatcher ].
		position := position + 1 ].
	aMatcher countSteps: position - aPosition.
	canRead ifTrue: [ aMatcher push: self with: position + 1 with: lastPosition ].
	aMatcher position: position.
	^ next
]

{ #category : 'matching' }
WhatwgRegExpLazyRepeat >> resumeOn: aMatcher with: aPosition with: lastPosition [

	^ self goOnFrom: aPosition upTo: lastPosition on: aMatcher
]
