"
I succeed at the start of the text, or at the start of a line.
"
Class {
	#name : 'WhatwgRegExpStart',
	#superclass : 'WhatwgRegExpInstruction',
	#instVars : [
		'isMultiline'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpStart class >> flag: aBoolean next: anInstruction [

	^ (self next: anInstruction) setFlag: aBoolean
]

{ #category : 'matching' }
WhatwgRegExpStart >> executeOn: aMatcher [

	aMatcher position = 1 ifTrue: [ ^ next ].
	^ (isMultiline and: [ aMatcher isLineTerminatorAt: aMatcher position - 1 ]) ifTrue: [ next ]
]

{ #category : 'initialization' }
WhatwgRegExpStart >> setFlag: aBoolean [

	isMultiline := aBoolean
]
