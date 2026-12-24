"
I say how an address matched a pattern. I have one WhatwgUrlPatternComponentMatch for each component of the address.

```
((WhatwgUrlPattern from: 'https://:shop.example.com/*') exec: 'https://Tea.example.com/a') hostname at: 'shop' >>> 'tea'
```

`inputs` has what the caller gave: the address, and the base address when there is one.
"
Class {
	#name : 'WhatwgUrlPatternMatch',
	#superclass : 'Object',
	#instVars : [
		'inputs',
		'components'
	],
	#category : 'WhatwgUrl-Pattern-Pattern',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Pattern'
}

{ #category : 'instance creation' }
WhatwgUrlPatternMatch class >> inputs: anArray components: someMatches [

	^ self new setInputs: anArray components: someMatches
]

{ #category : 'accessing' }
WhatwgUrlPatternMatch >> componentAt: aName [

	^ components detect: [ :each | each name = aName ] ifNone: [ KeyNotFound signalFor: aName ]
]

{ #category : 'accessing' }
WhatwgUrlPatternMatch >> components [

	^ components
]

{ #category : 'accessing' }
WhatwgUrlPatternMatch >> hashPart [
	"Answer the match of the hash. A message named hash would hide the one of Object."

	^ self componentAt: #hash
]

{ #category : 'accessing' }
WhatwgUrlPatternMatch >> hostname [

	^ self componentAt: #hostname
]

{ #category : 'accessing' }
WhatwgUrlPatternMatch >> inputs [
	"Answer an array with the address as the caller gave it, and the base when there was one."

	^ inputs
]

{ #category : 'accessing' }
WhatwgUrlPatternMatch >> password [

	^ self componentAt: #password
]

{ #category : 'accessing' }
WhatwgUrlPatternMatch >> pathname [

	^ self componentAt: #pathname
]

{ #category : 'accessing' }
WhatwgUrlPatternMatch >> port [

	^ self componentAt: #port
]

{ #category : 'printing' }
WhatwgUrlPatternMatch >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	(components reject: [ :each | each groups isEmpty ])
		do: [ :each | aStream print: each ]
		separatedBy: [ aStream nextPutAll: '  ' ].
	aStream nextPut: $)
]

{ #category : 'accessing' }
WhatwgUrlPatternMatch >> protocol [

	^ self componentAt: #protocol
]

{ #category : 'accessing' }
WhatwgUrlPatternMatch >> search [

	^ self componentAt: #search
]

{ #category : 'initialization' }
WhatwgUrlPatternMatch >> setInputs: anArray components: someMatches [

	inputs := anArray.
	components := someMatches
]

{ #category : 'accessing' }
WhatwgUrlPatternMatch >> username [

	^ self componentAt: #username
]
