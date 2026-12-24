"
I am the host of an address, as the host parser of the URL Standard answers it. Each kind of host is a subclass of me: a domain, an IPv4 or IPv6 address, an opaque host, or the empty host.

```
(WhatwgHost fromString: '0x7f.1') serialized >>> '127.0.0.1'
```
```
(WhatwgHost fromString: '0x7f.1') isIPv4Address >>> true
```

Two hosts are equal when they are of one kind and have the same value. I never change after my creation.
"
Class {
	#name : 'WhatwgHost',
	#superclass : 'Object',
	#category : 'WhatwgUrl-Core-Hosts',
	#package : 'WhatwgUrl-Core',
	#tag : 'Hosts'
}

{ #category : 'instance creation' }
WhatwgHost class >> fromString: aString [
	"Answer the host that aString gives in an address with a special scheme, such as https. Signal WhatwgUrlParseError when it gives none."

	^ self fromString: aString ifError: [ :error |
			  WhatwgUrlParseError new
				  input: aString validationError: error;
				  signal ]
]

{ #category : 'instance creation' }
WhatwgHost class >> fromString: aString ifError: aBlock [
	"The same as #fromString:, but answer the value of aBlock, which can take the validation error, when aString gives no host."

	| parser |
	parser := WhatwgHostParser new.
	^ (parser parse: (WhatwgUtf8Encoding scalarValueString: aString) isOpaque: false) ifNil: [ aBlock cull: parser failure ]
]

{ #category : 'instance creation' }
WhatwgHost class >> parse: aString [
	"The same as #fromString:, but answer nil when aString gives no host."

	^ self fromString: aString ifError: [ nil ]
]

{ #category : 'comparing' }
WhatwgHost >> = anObject [
	"Standard, host equivalence."

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ self serialized = anObject serialized ]
]

{ #category : 'converting' }
WhatwgHost >> asString [

	^ self serialized
]

{ #category : 'comparing' }
WhatwgHost >> hash [

	^ self serialized hash
]

{ #category : 'testing' }
WhatwgHost >> isDomain [

	^ false
]

{ #category : 'testing' }
WhatwgHost >> isEmpty [
	"Answer true for the empty host."

	^ false
]

{ #category : 'testing' }
WhatwgHost >> isIPv4Address [

	^ false
]

{ #category : 'testing' }
WhatwgHost >> isIPv6Address [

	^ false
]

{ #category : 'testing' }
WhatwgHost >> isOpaque [

	^ false
]

{ #category : 'printing' }
WhatwgHost >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		nextPutAll: self serialized
]

{ #category : 'converting' }
WhatwgHost >> serialized [
	"Standard, host serializer: answer me as I am written in an address, in ASCII."

	^ self subclassResponsibility
]

{ #category : 'converting' }
WhatwgHost >> unicode [
	"Standard, domain to Unicode: answer me as a person reads me. Only a domain can differ from #serialized."

	^ self serialized
]
