"
I match the text up to the next delimiter: a slash in a path, a dot in a host. I am what :name means.

```
(WhatwgPatternParser partsOf: '/:id') last name >>> 'id'
```
"
Class {
	#name : 'WhatwgPatternSegmentPart',
	#superclass : 'WhatwgPatternGroupPart',
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'testing' }
WhatwgPatternSegmentPart >> takesTextAfterIt [

	^ self hasNumber not and: [ self hasModifier not ]
]

{ #category : 'writing' }
WhatwgPatternSegmentPart >> writeMatcherOn: aStream after: previous inBraces: aBoolean options: options [
	"A suffix that could be a part of the name begins with a \."

	self hasNumber ifTrue: [
			^ aStream
				  nextPut: $(;
				  nextPutAll: options segmentRegExp;
				  nextPut: $) ].
	(suffix isNotEmpty and: [ WhatwgPatternUnicodeData current isIdentifierPart: suffix first asInteger ]) ifTrue: [
		aStream nextPut: $\ ]
]

{ #category : 'writing' }
WhatwgPatternSegmentPart >> writeValueOn: aWriter [

	aWriter nextPutSegment
]
