"
I say how one component of an address matched.

`input` is the component in its canonical form. My groups have the names of the pattern, or numbers from 0 for those without a name. A group that took no part is nil, and one that matched the empty string is an empty string.

```
((WhatwgUrlPattern from: 'https://example.com/a/:id?') exec: 'https://example.com/a') pathname at: 'id' >>> nil
```
"
Class {
	#name : 'WhatwgUrlPatternComponentMatch',
	#superclass : 'Object',
	#instVars : [
		'name',
		'input',
		'groups'
	],
	#category : 'WhatwgUrl-Pattern-Pattern',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Pattern'
}

{ #category : 'instance creation' }
WhatwgUrlPatternComponentMatch class >> name: aSymbol input: aString groups: aDictionary [

	^ self new setName: aSymbol input: aString groups: aDictionary
]

{ #category : 'accessing' }
WhatwgUrlPatternComponentMatch >> at: aNameOrNumber [
	"Answer the text of a group, or nil when the group took no part. Signal a KeyNotFound when the pattern has no such group."

	^ self at: aNameOrNumber ifAbsent: [ KeyNotFound signalFor: aNameOrNumber ]
]

{ #category : 'accessing' }
WhatwgUrlPatternComponentMatch >> at: aNameOrNumber ifAbsent: aBlock [
	"aBlock is for a pattern without such a group. A group that took no part is there, and is nil."

	^ groups at: aNameOrNumber asString ifAbsent: aBlock
]

{ #category : 'accessing' }
WhatwgUrlPatternComponentMatch >> groups [
	"Answer a dictionary with the text of each group by name, in the order of the pattern. A group without a name has its number as a string."

	^ groups
]

{ #category : 'accessing' }
WhatwgUrlPatternComponentMatch >> input [
	"Answer this component of the address, in its canonical form."

	^ input
]

{ #category : 'accessing' }
WhatwgUrlPatternComponentMatch >> name [

	^ name
]

{ #category : 'printing' }
WhatwgUrlPatternComponentMatch >> printOn: aStream [

	aStream nextPutAll: name.
	groups keysAndValuesDo: [ :key :value |
		aStream
			space;
			nextPutAll: key;
			nextPut: $=;
			print: value ]
]

{ #category : 'initialization' }
WhatwgUrlPatternComponentMatch >> setName: aSymbol input: aString groups: aDictionary [

	name := aSymbol.
	input := aString.
	groups := aDictionary
]
