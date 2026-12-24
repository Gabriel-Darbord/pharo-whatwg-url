"
I read a text as it is.
"
Class {
	#name : 'WhatwgRegExpText',
	#superclass : 'WhatwgRegExpInstruction',
	#instVars : [
		'string'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpText class >> string: aString next: anInstruction [

	^ (self next: anInstruction) setString: aString
]

{ #category : 'matching' }
WhatwgRegExpText >> executeOn: aMatcher [

	| input start size |
	input := aMatcher input.
	start := aMatcher position - 1.
	size := string size min: aMatcher size - start.
	1 to: size do: [ :index |
		(input at: start + index) == (string at: index) ifFalse: [
			aMatcher position: start + index.
			^ nil ] ].
	aMatcher position: start + size + 1.
	^ size = string size ifTrue: [ next ]
]

{ #category : 'accessing' }
WhatwgRegExpText >> followers [

	^ 1 bitShift: string first asInteger
]

{ #category : 'initialization' }
WhatwgRegExpText >> setString: aString [

	string := aString
]
