"
I set the count of a loop to zero and give control to it. The loop is my `next`.
"
Class {
	#name : 'WhatwgRegExpLoopStart',
	#superclass : 'WhatwgRegExpInstruction',
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'matching' }
WhatwgRegExpLoopStart >> executeOn: aMatcher [

	^ next startOn: aMatcher
]
