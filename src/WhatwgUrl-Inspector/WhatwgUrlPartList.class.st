"
I am the list of parts that the inspector shows for an address: associations from the name of a part to its text. A part that the address does not have is not in the list.

```
(WhatwgUrlPartList on: (WhatwgUrl fromString: 'mailto:a@b')) rows asArray >>> { 'Scheme' -> 'mailto'. 'Path' -> 'a@b'. 'Origin' -> 'null' }
```
"
Class {
	#name : 'WhatwgUrlPartList',
	#superclass : 'Object',
	#instVars : [
		'url',
		'rows'
	],
	#category : 'WhatwgUrl-Inspector',
	#package : 'WhatwgUrl-Inspector'
}

{ #category : 'instance creation' }
WhatwgUrlPartList class >> on: aUrl [

	^ self new
		  url: aUrl;
		  yourself
]

{ #category : 'private' }
WhatwgUrlPartList >> add: aName value: aString [

	rows add: aName -> aString
]

{ #category : 'private' }
WhatwgUrlPartList >> addAuthority [
	"The two arguments of the port have different names on purpose: with one name, Pharo 14 and 15 compile the second block to read the variable of the first."

	self add: 'Scheme' value: url scheme.
	url username ifNotEmpty: [ :username | self add: 'User name' value: (WhatwgPercentEncodeSet decode: username) ].
	url password ifNotEmpty: [ :password | self add: 'Password' value: (WhatwgPercentEncodeSet decode: password) ].
	url parsedHost ifNotNil: [ self addHost ].
	url portNumber
		ifNil: [ url portOrDefault ifNotNil: [ :default | self add: 'Port' value: default asString , ' (default)' ] ]
		ifNotNil: [ :port | self add: 'Port' value: port asString ]
]

{ #category : 'private' }
WhatwgUrlPartList >> addHost [

	self add: 'Host' value: url hostname.
	url unicodeHostname = url hostname ifFalse: [ self add: 'Host in Unicode' value: url unicodeHostname ]
]

{ #category : 'private' }
WhatwgUrlPartList >> addPath [
	"The segments are decoded, so they have a line each only when the path has more than one."

	self add: 'Path' value: url pathname.
	url segments size > 1 ifTrue: [
		url decodedSegments doWithIndex: [ :each :index | self add: '    Segment ' , index asString value: each ] ]
]

{ #category : 'private' }
WhatwgUrlPartList >> addQuery [

	url query ifNil: [ ^ self ].
	self add: 'Query' value: url query.
	(WhatwgFormUrlencoded parse: url query) do: [ :each | self add: '    ' , each key value: each value ]
]

{ #category : 'accessing' }
WhatwgUrlPartList >> rows [

	rows ifNil: [
			rows := OrderedCollection new.
			self addAuthority.
			self addPath.
			self addQuery.
			url fragment ifNotNil: [ :fragment | self add: 'Fragment' value: fragment ].
			self add: 'Origin' value: url origin asString ].
	^ rows
]

{ #category : 'initialization' }
WhatwgUrlPartList >> url: aUrl [

	url := aUrl
]
