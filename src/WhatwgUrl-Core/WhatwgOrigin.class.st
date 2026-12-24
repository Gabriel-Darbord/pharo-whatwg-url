"
I am an origin, as WhatwgUrl>>#origin answers it: the scheme, the host and the port that say whether two addresses belong to the same site. Base security decisions on me, and not on a comparison of strings.

```
(WhatwgUrl fromString: 'https://example.org:443/a') origin asString >>> 'https://example.org'
```
```
(WhatwgUrl fromString: 'https://EXAMPLE.org/a') origin = (WhatwgUrl fromString: 'https://example.org/b') origin >>> true
```

An opaque origin is the one of an address such as data:,x or file:///etc. It is written null, and it is equal to nothing but itself. Each address answers a new one each time.

```
| url | url := WhatwgUrl fromString: 'data:,x'. url origin = url origin >>> false
```
"
Class {
	#name : 'WhatwgOrigin',
	#superclass : 'Object',
	#instVars : [
		'scheme',
		'host',
		'port'
	],
	#category : 'WhatwgUrl-Core-Url',
	#package : 'WhatwgUrl-Core',
	#tag : 'Url'
}

{ #category : 'instance creation' }
WhatwgOrigin class >> opaque [

	^ self new
]

{ #category : 'instance creation' }
WhatwgOrigin class >> scheme: aString host: aHost port: anInteger [

	^ self new
		  setScheme: aString host: aHost port: anInteger;
		  yourself
]

{ #category : 'comparing' }
WhatwgOrigin >> = anObject [
	"HTML Standard, same origin."

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ self isOpaque not and: [ self asString = anObject asString ] ]
]

{ #category : 'converting' }
WhatwgOrigin >> asString [
	"HTML Standard, ASCII serialization of an origin."

	self isOpaque ifTrue: [ ^ 'null' ].
	^ String streamContents: [ :out |
			  out
				  nextPutAll: scheme;
				  nextPutAll: '://';
				  nextPutAll: host serialized.
			  port ifNotNil: [
					  out
						  nextPut: $:;
						  print: port ] ]
]

{ #category : 'comparing' }
WhatwgOrigin >> hash [

	^ self asString hash
]

{ #category : 'accessing' }
WhatwgOrigin >> host [
	"Answer a WhatwgHost, or nil in an opaque origin."

	^ host
]

{ #category : 'testing' }
WhatwgOrigin >> isOpaque [

	^ scheme isNil
]

{ #category : 'accessing' }
WhatwgOrigin >> port [
	"Answer nil for the default port of the scheme."

	^ port
]

{ #category : 'printing' }
WhatwgOrigin >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		nextPutAll: self asString
]

{ #category : 'accessing' }
WhatwgOrigin >> scheme [

	^ scheme
]

{ #category : 'initialization' }
WhatwgOrigin >> setScheme: aString host: aHost port: anInteger [

	scheme := aString.
	host := aHost.
	port := anInteger
]
