"
I keep the place where a group starts or ends.
"
Class {
	#name : 'WhatwgRegExpSave',
	#superclass : 'WhatwgRegExpInstruction',
	#instVars : [
		'register'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpSave class >> register: anInteger next: anInstruction [

	^ (self next: anInstruction) setRegister: anInteger
]

{ #category : 'matching' }
WhatwgRegExpSave >> executeOn: aMatcher [

	aMatcher registerAt: register put: aMatcher position.
	^ next
]

{ #category : 'initialization' }
WhatwgRegExpSave >> setRegister: anInteger [

	register := anInteger
]
