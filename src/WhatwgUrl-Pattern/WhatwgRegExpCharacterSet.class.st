"
I am the set of characters, and for some classes of strings, that a part of a regular expression accepts.

A component of a URL holds ASCII only, so I know 130 characters and no more: ASCII, and the two others that become an ASCII letter when the case is ignored, U+017F and U+212A. `members` is an integer with one bit for each of them. The result is exact for every ASCII text.

`mayContainStrings` is a question of the syntax: the standard refuses `[^\q{ab}]` for what is written in it, not for what it holds.

```smalltalk
((WhatwgRegExpCharacterSet from: 97 to: 99) without: (WhatwgRegExpCharacterSet code: 98)) asciiCharacters >>> 'ac'
```
"
Class {
	#name : 'WhatwgRegExpCharacterSet',
	#superclass : 'Object',
	#instVars : [
		'members',
		'strings',
		'mayContainStrings'
	],
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'instance creation' }
WhatwgRegExpCharacterSet class >> all [

	^ self members: (1 bitShift: 130) - 1
]

{ #category : 'constants' }
WhatwgRegExpCharacterSet class >> asciiMask [

	^ (1 bitShift: 128) - 1
]

{ #category : 'instance creation' }
WhatwgRegExpCharacterSet class >> characters: aString [

	^ self members: (aString inject: 0 into: [ :members :each | members bitOr: (1 bitShift: each asInteger) ])
]

{ #category : 'instance creation' }
WhatwgRegExpCharacterSet class >> code: aCodePoint [

	^ self from: aCodePoint to: aCodePoint
]

{ #category : 'constants' }
WhatwgRegExpCharacterSet class >> digits [

	^ self from: $0 asInteger to: $9 asInteger
]

{ #category : 'instance creation' }
WhatwgRegExpCharacterSet class >> empty [

	^ self members: 0
]

{ #category : 'instance creation' }
WhatwgRegExpCharacterSet class >> from: firstCodePoint to: lastCodePoint [
	"The characters that I do not know are left out: no text that I am used for has them."

	| members |
	members := firstCodePoint < 128
		           ifTrue: [ (1 bitShift: (lastCodePoint min: 127) + 1) - (1 bitShift: firstCodePoint) ]
		           ifFalse: [ 0 ].
	#( 16r17F 16r212A ) withIndexDo: [ :codePoint :index |
		(codePoint between: firstCodePoint and: lastCodePoint) ifTrue: [ members := members bitOr: (1 bitShift: 127 + index) ] ].
	^ self members: members
]

{ #category : 'constants' }
WhatwgRegExpCharacterSet class >> lineTerminators [

	^ self members: ((1 bitShift: 10) bitOr: (1 bitShift: 13))
]

{ #category : 'instance creation' }
WhatwgRegExpCharacterSet class >> members: anInteger [

	^ self new setMembers: anInteger strings: #(  ) mayContainStrings: false
]

{ #category : 'instance creation' }
WhatwgRegExpCharacterSet class >> members: anInteger strings: someStrings mayContainStrings: aBoolean [

	^ self new setMembers: anInteger strings: someStrings mayContainStrings: aBoolean
]

{ #category : 'instance creation' }
WhatwgRegExpCharacterSet class >> string: aString [
	"A string of one character is this character."

	aString size = 1 ifTrue: [ ^ self code: aString first asInteger ].
	^ self members: 0 strings: { aString } mayContainStrings: true
]

{ #category : 'constants' }
WhatwgRegExpCharacterSet class >> whiteSpace [

	^ (self from: 9 to: 13) with: (self code: 32)
]

{ #category : 'constants' }
WhatwgRegExpCharacterSet class >> wordCharacters [

	^ ((self digits with: (self code: $_ asInteger)) with: (self from: $a asInteger to: $z asInteger)) with:
		  (self from: $A asInteger to: $Z asInteger)
]

{ #category : 'accessing' }
WhatwgRegExpCharacterSet >> asciiCharacters [

	^ String streamContents: [ :stream |
		  0 to: 127 do: [ :code | (members bitAnd: (1 bitShift: code)) = 0 ifFalse: [ stream nextPut: (Character value: code) ] ] ]
]

{ #category : 'accessing' }
WhatwgRegExpCharacterSet >> asciiMask [
	"Answer one bit for each ASCII character that I have."

	^ members bitAnd: self class asciiMask
]

{ #category : 'operations' }
WhatwgRegExpCharacterSet >> commonWith: aSet [

	^ self class
		  members: (members bitAnd: aSet members)
		  strings: (strings intersection: aSet strings) asArray
		  mayContainStrings: (mayContainStrings and: [ aSet mayContainStrings ])
]

{ #category : 'operations' }
WhatwgRegExpCharacterSet >> complementIgnoringCase: aBoolean [
	"When the case is ignored, all characters are those that stay the same when they are folded: ECMAScript, AllCharacters."

	| all |
	all := self class all.
	^ (aBoolean
		   ifTrue: [ all without: (self class members: self foldedAway) ]
		   ifFalse: [ all ]) without: (self class members: members)
]

{ #category : 'private' }
WhatwgRegExpCharacterSet >> fold: aCharacter [
	"Other characters than those that become ASCII do not matter: a string that has one matches no text of mine."

	aCharacter asInteger = 16r17F ifTrue: [ ^ $s ].
	aCharacter asInteger = 16r212A ifTrue: [ ^ $k ].
	^ aCharacter asInteger < 128
		  ifTrue: [ aCharacter asLowercase ]
		  ifFalse: [ aCharacter ]
]

{ #category : 'operations' }
WhatwgRegExpCharacterSet >> folded [
	"Replace each character by the one that stands for it when the case is ignored: ECMAScript, MaybeSimpleCaseFolding."

	^ self class
		  members: self foldedMembers
		  strings: (strings collect: [ :each | each collect: [ :character | self fold: character ] ] as: Set) asArray
		  mayContainStrings: mayContainStrings
]

{ #category : 'private' }
WhatwgRegExpCharacterSet >> foldedAway [

	^ self upperCaseMembers bitOr: (3 bitShift: 128)
]

{ #category : 'private' }
WhatwgRegExpCharacterSet >> foldedMembers [

	| lower |
	lower := members bitClear: self foldedAway.
	lower := lower bitOr: ((members bitAnd: self upperCaseMembers) bitShift: 32).
	(members bitAnd: (1 bitShift: 128)) = 0 ifFalse: [ lower := lower bitOr: (1 bitShift: $s asInteger) ].
	(members bitAnd: (1 bitShift: 129)) = 0 ifFalse: [ lower := lower bitOr: (1 bitShift: $k asInteger) ].
	^ lower
]

{ #category : 'testing' }
WhatwgRegExpCharacterSet >> mayContainStrings [

	^ mayContainStrings
]

{ #category : 'accessing' }
WhatwgRegExpCharacterSet >> members [

	^ members
]

{ #category : 'initialization' }
WhatwgRegExpCharacterSet >> setMembers: anInteger strings: someStrings mayContainStrings: aBoolean [

	members := anInteger.
	strings := someStrings.
	mayContainStrings := aBoolean
]

{ #category : 'accessing' }
WhatwgRegExpCharacterSet >> strings [

	^ strings
]

{ #category : 'private' }
WhatwgRegExpCharacterSet >> upperCaseMembers [

	^ (1 bitShift: 91) - (1 bitShift: 65)
]

{ #category : 'operations' }
WhatwgRegExpCharacterSet >> with: aSet [

	^ self class
		  members: (members bitOr: aSet members)
		  strings: (strings union: aSet strings) asArray
		  mayContainStrings: (mayContainStrings or: [ aSet mayContainStrings ])
]

{ #category : 'operations' }
WhatwgRegExpCharacterSet >> withBothCases [
	"Add each character that is the same as one of mine when the case is ignored."

	| lower |
	lower := self foldedMembers.
	^ self class
		  members: (lower bitOr: ((lower bitShift: -32) bitAnd: self upperCaseMembers))
		  strings: strings
		  mayContainStrings: mayContainStrings
]

{ #category : 'operations' }
WhatwgRegExpCharacterSet >> without: aSet [

	^ self class
		  members: (members bitClear: aSet members)
		  strings: (strings difference: aSet strings) asArray
		  mayContainStrings: mayContainStrings
]
