"
I match what a regular expression in the pattern says.

```
(WhatwgPatternParser partsOf: '/:id(\d+)') last source >>> '\d+'
```

#position is where the regular expression begins in the pattern, for an error in it.
"
Class {
	#name : 'WhatwgPatternRegExpPart',
	#superclass : 'WhatwgPatternGroupPart',
	#instVars : [
		'source',
		'position'
	],
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'instance creation' }
WhatwgPatternRegExpPart class >> source: aString position: anInteger [

	^ self new
		  source: aString position: anInteger;
		  yourself
]

{ #category : 'testing' }
WhatwgPatternRegExpPart >> isRegExp [

	^ true
]

{ #category : 'accessing' }
WhatwgPatternRegExpPart >> source [

	^ source
]

{ #category : 'initialization' }
WhatwgPatternRegExpPart >> source: aString position: anInteger [

	source := aString.
	position := anInteger
]

{ #category : 'writing' }
WhatwgPatternRegExpPart >> writeMatcherOn: aStream after: previous inBraces: aBoolean options: options [

	aStream
		nextPut: $(;
		nextPutAll: source;
		nextPut: $)
]

{ #category : 'writing' }
WhatwgPatternRegExpPart >> writeValueOn: aWriter [

	aWriter nextPutRegExp: source from: position
]
