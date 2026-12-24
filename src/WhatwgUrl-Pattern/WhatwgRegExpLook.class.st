"
I run `body` from the place of the matcher, and then come back to this place.
"
Class {
	#name : 'WhatwgRegExpLook',
	#superclass : 'WhatwgRegExpInstruction',
	#instVars : [
		'body',
		'isNegative'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpLook class >> body: aBody isNegative: aBoolean next: anInstruction [

	^ (self next: anInstruction) setBody: aBody isNegative: aBoolean
]

{ #category : 'matching' }
WhatwgRegExpLook >> executeOn: aMatcher [
	"What the groups inside me keep stays when I am positive. When I am negative and succeed, body failed and kept nothing."

	^ (aMatcher look: body) = isNegative ifFalse: [ next ]
]

{ #category : 'initialization' }
WhatwgRegExpLook >> setBody: aBody isNegative: aBoolean [

	body := aBody.
	isNegative := aBoolean
]
