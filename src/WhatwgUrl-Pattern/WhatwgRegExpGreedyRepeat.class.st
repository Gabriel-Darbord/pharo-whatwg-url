"
I read as many characters as I can, and give them back one by one.
"
Class {
	#name : 'WhatwgRegExpGreedyRepeat',
	#superclass : 'WhatwgRegExpRepeat',
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'matching' }
WhatwgRegExpGreedyRepeat >> executeOn: aMatcher [

	| start lowest highest |
	start := aMatcher position.
	lowest := start + minimum.
	(maximum isNil and: [ aMatcher remembers ]) ifTrue: [ ^ self executeRememberingFrom: start on: aMatcher ].
	(self isTriedFrom: start on: aMatcher) ifTrue: [ ^ nil ].
	highest := self readFrom: start upTo: (self lastFrom: start on: aMatcher) on: aMatcher.
	aMatcher position: highest.
	highest < lowest ifTrue: [ ^ nil ].
	^ self goOnFrom: highest downTo: lowest on: aMatcher
]

{ #category : 'private' }
WhatwgRegExpGreedyRepeat >> executeRememberingFrom: aPosition on: aMatcher [
	"From the first place where I was already, all the following ones were tried too. So I stop reading there."

	| lowest position end |
	lowest := aPosition + minimum.
	end := aMatcher size + 1.
	position := self readFrom: aPosition upTo: (lowest min: end) on: aMatcher.
	aMatcher position: position.
	position < lowest ifTrue: [ ^ nil ].
	[ self isTriedAt: position on: aMatcher ] whileFalse: [
		(position < end and: [ table at: (aMatcher input byteAt: position) + 1 ]) ifFalse: [
			aMatcher position: position.
			^ self goOnFrom: position downTo: lowest on: aMatcher ].
		position := position + 1 ].
	aMatcher countSteps: position - lowest.
	^ self goOnFrom: position - 1 downTo: lowest on: aMatcher
]

{ #category : 'private' }
WhatwgRegExpGreedyRepeat >> goOnFrom: highest downTo: lowest on: aMatcher [

	| position |
	position := highest.
	[ position >= lowest and: [ (self canGoOnAt: position on: aMatcher) not ] ] whileTrue: [ position := position - 1 ].
	aMatcher countSteps: highest - position.
	position < lowest ifTrue: [ ^ nil ].
	position > lowest ifTrue: [ aMatcher push: self with: lowest with: position - 1 ].
	aMatcher position: position.
	^ next
]

{ #category : 'matching' }
WhatwgRegExpGreedyRepeat >> resumeOn: aMatcher with: lowest with: highest [

	^ self goOnFrom: highest downTo: lowest on: aMatcher
]
