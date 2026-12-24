"
I match any text, and as much as I can. I am what * means.

```
(WhatwgPatternParser partsOf: '/*') last name >>> '0'
```
"
Class {
	#name : 'WhatwgPatternWildcardPart',
	#superclass : 'WhatwgPatternGroupPart',
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'accessing' }
WhatwgPatternWildcardPart class >> regExp [
	"Standard, the full wildcard regexp value."

	^ '.*'
]

{ #category : 'writing' }
WhatwgPatternWildcardPart >> writeMatcherOn: aStream after: previous inBraces: aBoolean options: options [
	"A star right after another group would be the modifier of this group."

	| canBeStar |
	canBeStar := self hasNumber and: [
		             aBoolean or: [ prefix isNotEmpty or: [ previous isNil or: [ previous isText or: [ previous hasModifier ] ] ] ] ].
	canBeStar ifTrue: [ ^ aStream nextPut: $* ].
	aStream
		nextPut: $(;
		nextPutAll: self class regExp;
		nextPut: $)
]

{ #category : 'writing' }
WhatwgPatternWildcardPart >> writeValueOn: aWriter [

	aWriter nextPutAll: self class regExp
]
