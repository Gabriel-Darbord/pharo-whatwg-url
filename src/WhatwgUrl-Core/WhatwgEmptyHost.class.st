"
I am the empty host, as in file:///etc. It is another thing than no host, as in mailto:a@b.

```
(WhatwgUrl fromString: 'file:///etc') parsedHost isEmpty >>> true
```
"
Class {
	#name : 'WhatwgEmptyHost',
	#superclass : 'WhatwgHost',
	#classInstVars : [
		'default'
	],
	#category : 'WhatwgUrl-Core-Hosts',
	#package : 'WhatwgUrl-Core',
	#tag : 'Hosts'
}

{ #category : 'accessing' }
WhatwgEmptyHost class >> default [
	"Answer my only instance."

	^ default ifNil: [ default := self new ]
]

{ #category : 'testing' }
WhatwgEmptyHost >> isEmpty [

	^ true
]

{ #category : 'converting' }
WhatwgEmptyHost >> serialized [

	^ ''
]
