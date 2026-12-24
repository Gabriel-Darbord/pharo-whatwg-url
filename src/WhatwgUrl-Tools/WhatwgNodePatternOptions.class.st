"
I choose the braces of a canonical pattern as Node 26 does.

```
WhatwgNodePatternOptions default needsBracesFor: 'a' >>> false
```
"
Class {
	#name : 'WhatwgNodePatternOptions',
	#superclass : 'WhatwgPatternOptions',
	#category : 'WhatwgUrl-Tools',
	#package : 'WhatwgUrl-Tools'
}

{ #category : 'instance creation' }
WhatwgNodePatternOptions class >> from: aPatternOptions [

	^ (self delimiter: aPatternOptions delimiter prefix: aPatternOptions prefix) ignoresCase: aPatternOptions ignoresCase
]

{ #category : 'testing' }
WhatwgNodePatternOptions >> needsBracesFor: aPrefix [
	"Node looks at the first character only, and never uses braces when the component has no prefix of its own."

	^ aPrefix isNotEmpty and: [ prefix isNotEmpty and: [ aPrefix first ~= prefix first ] ]
]
