"
I am a row of slots that are marked or not. I say how many of the first slots are marked, and where the marked slot of a given rank is, in a time that grows with the logarithm of my size. I am a Fenwick tree.

```
(WhatwgSlotCounter new: 5) mark: 2; mark: 4; countUpTo: 3 >>> 1
```
```
(WhatwgSlotCounter new: 5) mark: 2; mark: 4; indexOfRank: 2 >>> 4
```
"
Class {
	#name : 'WhatwgSlotCounter',
	#superclass : 'Object',
	#instVars : [
		'counts',
		'highestPower'
	],
	#category : 'WhatwgUrl-Core-IDNA',
	#package : 'WhatwgUrl-Core',
	#tag : 'IDNA'
}

{ #category : 'instance creation' }
WhatwgSlotCounter class >> allMarked: aSize [

	^ self new
		  setSize: aSize;
		  markAll;
		  yourself
]

{ #category : 'instance creation' }
WhatwgSlotCounter class >> new: aSize [
	"Answer a row of aSize slots without a mark."

	^ self new
		  setSize: aSize;
		  yourself
]

{ #category : 'marking' }
WhatwgSlotCounter >> add: anInteger at: anIndex [

	| index |
	index := anIndex.
	[ index <= counts size ] whileTrue: [
			counts at: index put: (counts at: index) + anInteger.
			index := index + (index bitAnd: index negated) ]
]

{ #category : 'counting' }
WhatwgSlotCounter >> countUpTo: anIndex [
	"Answer how many of the slots from 1 to anIndex are marked."

	| index count |
	index := anIndex.
	count := 0.
	[ index > 0 ] whileTrue: [
			count := count + (counts at: index).
			index := index - (index bitAnd: index negated) ].
	^ count
]

{ #category : 'counting' }
WhatwgSlotCounter >> indexOfRank: anInteger [
	"Answer the index of the marked slot that has anInteger - 1 marked slots before it."

	| index rest power |
	index := 0.
	rest := anInteger.
	power := highestPower.
	[ power > 0 ] whileTrue: [
			(index + power <= counts size and: [ (counts at: index + power) < rest ]) ifTrue: [
					index := index + power.
					rest := rest - (counts at: index) ].
			power := power bitShift: -1 ].
	^ index + 1
]

{ #category : 'marking' }
WhatwgSlotCounter >> mark: anIndex [

	self add: 1 at: anIndex
]

{ #category : 'marking' }
WhatwgSlotCounter >> markAll [
	"In a Fenwick tree, the count at an index is about as many slots as the lowest bit of the index says."

	1 to: counts size do: [ :index | counts at: index put: (index bitAnd: index negated) ]
]

{ #category : 'initialization' }
WhatwgSlotCounter >> setSize: aSize [

	counts := Array new: aSize withAll: 0.
	highestPower := 1 bitShift: (aSize max: 1) highBit - 1
]

{ #category : 'marking' }
WhatwgSlotCounter >> unmark: anIndex [

	self add: -1 at: anIndex
]
