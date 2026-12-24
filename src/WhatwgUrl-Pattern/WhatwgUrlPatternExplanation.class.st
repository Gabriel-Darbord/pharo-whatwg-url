"
I say why an address matches a pattern or not, one component after the other. I have one WhatwgUrlPatternTrial for each, or none when the address itself is wrong.

```
((WhatwgUrlPattern from: 'https://example.com/a/:id') explain: 'https://example.com/b/1') failures first component >>> #pathname
```
"
Class {
	#name : 'WhatwgUrlPatternExplanation',
	#superclass : 'Object',
	#instVars : [
		'inputs',
		'trials'
	],
	#category : 'WhatwgUrl-Pattern-Pattern',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Pattern'
}

{ #category : 'instance creation' }
WhatwgUrlPatternExplanation class >> inputs: anArray trials: someTrialsOrNil [

	^ self new setInputs: anArray trials: someTrialsOrNil
]

{ #category : 'accessing' }
WhatwgUrlPatternExplanation >> failures [
	"Answer the trials that failed."

	^ self trials reject: [ :each | each isMatch ]
]

{ #category : 'accessing' }
WhatwgUrlPatternExplanation >> inputs [

	^ inputs
]

{ #category : 'testing' }
WhatwgUrlPatternExplanation >> isMatch [

	^ self isValidAddress and: [ self failures isEmpty ]
]

{ #category : 'testing' }
WhatwgUrlPatternExplanation >> isValidAddress [
	"Could the address be read? One that cannot matches no pattern."

	^ trials isNotNil
]

{ #category : 'printing' }
WhatwgUrlPatternExplanation >> printOn: aStream [
	"Write a sentence for each component that fails."

	self isValidAddress ifFalse: [ ^ aStream nextPutAll: 'The address is not valid, so it matches no pattern.' ].
	self isMatch ifTrue: [ ^ aStream nextPutAll: 'The address matches.' ].
	self failures do: [ :each | aStream print: each ] separatedBy: [ aStream space ]
]

{ #category : 'initialization' }
WhatwgUrlPatternExplanation >> setInputs: anArray trials: someTrialsOrNil [

	inputs := anArray.
	trials := someTrialsOrNil
]

{ #category : 'accessing' }
WhatwgUrlPatternExplanation >> trials [
	"One for each component. There is none when the address is not valid."

	^ trials ifNil: [ #(  ) ]
]
