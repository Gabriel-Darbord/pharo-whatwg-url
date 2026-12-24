"
I am the end of a regular expression, or of what a look looks for.
"
Class {
	#name : 'WhatwgRegExpAccept',
	#superclass : 'WhatwgRegExpInstruction',
	#classInstVars : [
		'uniqueInstance'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'accessing' }
WhatwgRegExpAccept class >> uniqueInstance [

	^ uniqueInstance ifNil: [ uniqueInstance := self new ]
]

{ #category : 'matching' }
WhatwgRegExpAccept >> executeOn: aMatcher [
	"The matcher stops when it comes to me."

	^ self
]

{ #category : 'accessing' }
WhatwgRegExpAccept >> followers [
	"Whatever comes, I succeed."

	^ (1 bitShift: 129) - 1
]
