"
I succeed at the end of the text, or at the end of a line.
"
Class {
	#name : 'WhatwgRegExpEnd',
	#superclass : 'WhatwgRegExpInstruction',
	#instVars : [
		'isMultiline'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpEnd class >> flag: aBoolean next: anInstruction [

	^ (self next: anInstruction) setFlag: aBoolean
]

{ #category : 'matching' }
WhatwgRegExpEnd >> executeOn: aMatcher [

	aMatcher position > aMatcher size ifTrue: [ ^ next ].
	^ (isMultiline and: [ aMatcher isLineTerminatorAt: aMatcher position ]) ifTrue: [ next ]
]

{ #category : 'accessing' }
WhatwgRegExpEnd >> followers [

	| end |
	end := next followers bitAnd: (1 bitShift: 128).
	^ isMultiline
		  ifTrue: [ end bitOr: (next followers bitAnd: ((1 bitShift: 10) bitOr: (1 bitShift: 13))) ]
		  ifFalse: [ end ]
]

{ #category : 'initialization' }
WhatwgRegExpEnd >> setFlag: aBoolean [

	isMultiline := aBoolean
]
