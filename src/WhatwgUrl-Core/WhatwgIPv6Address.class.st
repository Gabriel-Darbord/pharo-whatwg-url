"
I am an IPv6 address: eight pieces of 16 bits. I am written in brackets, in the shortest way.

```
(WhatwgHost fromString: '[2001:DB8:0:0:1:0:0:1]') serialized >>> '[2001:db8::1:0:0:1]'
```

"
Class {
	#name : 'WhatwgIPv6Address',
	#superclass : 'WhatwgHost',
	#instVars : [
		'pieces'
	],
	#category : 'WhatwgUrl-Core-Hosts',
	#package : 'WhatwgUrl-Core',
	#tag : 'Hosts'
}

{ #category : 'instance creation' }
WhatwgIPv6Address class >> pieces: anArray [
	"anArray has eight integers of 16 bits."

	^ self new
		  setPieces: anArray;
		  yourself
]

{ #category : 'converting' }
WhatwgIPv6Address >> compressedInterval [
	"Standard, find the IPv6 address compressed piece index: answer the interval of the first longest run of zeros that has two pieces or more. Without one, answer an interval that no index is in."

	| longest start |
	longest := 0 to: 0.
	start := nil.
	pieces withIndexDo: [ :piece :index |
			piece = 0
				ifFalse: [ start := nil ]
				ifTrue: [
						start ifNil: [ start := index ].
						index - start + 1 > longest size ifTrue: [ longest := start to: index ] ] ].
	^ longest
]

{ #category : 'testing' }
WhatwgIPv6Address >> isIPv6Address [

	^ true
]

{ #category : 'accessing' }
WhatwgIPv6Address >> pieces [

	^ pieces copy
]

{ #category : 'converting' }
WhatwgIPv6Address >> serialized [
	"Standard, IPv6 serializer, with the brackets that the host serializer adds."

	| compressed index |
	compressed := self compressedInterval.
	^ String streamContents: [ :out |
			  out nextPut: $[.
			  index := 1.
			  [ index <= 8 ] whileTrue: [
					  index = compressed first
						  ifTrue: [
								  out nextPutAll: (index = 1
										   ifTrue: [ '::' ]
										   ifFalse: [ ':' ]).
								  index := compressed last + 1 ]
						  ifFalse: [
								  out nextPutAll: ((pieces at: index) printStringBase: 16) asLowercase.
								  index = 8 ifFalse: [ out nextPut: $: ].
								  index := index + 1 ] ].
			  out nextPut: $] ]
]

{ #category : 'initialization' }
WhatwgIPv6Address >> setPieces: anArray [

	pieces := anArray
]
