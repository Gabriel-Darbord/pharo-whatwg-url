"
I am an IPv4 address: a number of 32 bits.

```
(WhatwgHost fromString: '2130706433') serialized >>> '127.0.0.1'
```
```
(WhatwgHost fromString: '127.0.0.1') value >>> 16r7F000001
```
"
Class {
	#name : 'WhatwgIPv4Address',
	#superclass : 'WhatwgHost',
	#instVars : [
		'value'
	],
	#category : 'WhatwgUrl-Core-Hosts',
	#package : 'WhatwgUrl-Core',
	#tag : 'Hosts'
}

{ #category : 'instance creation' }
WhatwgIPv4Address class >> value: anInteger [

	^ self new
		  setValue: anInteger;
		  yourself
]

{ #category : 'accessing' }
WhatwgIPv4Address >> bytes [
	"Answer the four bytes, as SocketAddress takes them."

	^ ByteArray
		  with: value >> 24
		  with: (value >> 16 bitAnd: 255)
		  with: (value >> 8 bitAnd: 255)
		  with: (value bitAnd: 255)
]

{ #category : 'testing' }
WhatwgIPv4Address >> isIPv4Address [

	^ true
]

{ #category : 'converting' }
WhatwgIPv4Address >> serialized [
	"Standard, IPv4 serializer."

	^ String streamContents: [ :out | self bytes do: [ :each | out print: each ] separatedBy: [ out nextPut: $. ] ]
]

{ #category : 'initialization' }
WhatwgIPv4Address >> setValue: anInteger [

	value := anInteger
]

{ #category : 'accessing' }
WhatwgIPv4Address >> value [
	"Answer the address as a number of 32 bits."

	^ value
]
