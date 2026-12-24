"
I give a register its former value when the matcher goes back. I am only on its stack.
"
Class {
	#name : 'WhatwgRegExpRestore',
	#superclass : 'WhatwgRegExpInstruction',
	#classInstVars : [
		'uniqueInstance'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'accessing' }
WhatwgRegExpRestore class >> uniqueInstance [

	^ uniqueInstance ifNil: [ uniqueInstance := self new ]
]

{ #category : 'matching' }
WhatwgRegExpRestore >> resumeOn: aMatcher with: anIndex with: aValue [

	aMatcher restoreRegister: anIndex to: aValue.
	^ nil
]
