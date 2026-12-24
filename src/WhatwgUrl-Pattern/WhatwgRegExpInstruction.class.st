"
I am one step of a compiled regular expression. `next` is the step after me.

`executeOn:` answers the instruction to go on with, or nil when the text does not fit. An instruction that has another way to try leaves itself on the stack of the matcher, which sends it `resumeOn:with:with:` later.

I do not change once the regular expression is compiled, so several processes can use it at the same time. What changes is in the matcher.
"
Class {
	#name : 'WhatwgRegExpInstruction',
	#superclass : 'Object',
	#instVars : [
		'next'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpInstruction class >> next: anInstruction [

	^ self new next: anInstruction
]

{ #category : 'matching' }
WhatwgRegExpInstruction >> executeOn: aMatcher [
	"Answer the instruction that comes after me, or nil when the text does not fit."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
WhatwgRegExpInstruction >> followers [
	"Answer one bit for each ASCII character that the text can go on with when I succeed, and the bit 129 when it can end."

	^ next followers
]

{ #category : 'accessing' }
WhatwgRegExpInstruction >> next [

	^ next
]

{ #category : 'accessing' }
WhatwgRegExpInstruction >> next: anInstruction [

	next := anInstruction
]

{ #category : 'matching' }
WhatwgRegExpInstruction >> resumeOn: aMatcher with: aPosition with: anObject [
	"Try the next way of those that I left on the stack of aMatcher."

	^ self subclassResponsibility
]

{ #category : 'private' }
WhatwgRegExpInstruction >> tableOf: aMask [
	"Answer a table with true for each character of aMask, at its code plus 1."

	^ (1 to: 129) collect: [ :index | (aMask bitAt: index) = 1 ] as: Array
]
