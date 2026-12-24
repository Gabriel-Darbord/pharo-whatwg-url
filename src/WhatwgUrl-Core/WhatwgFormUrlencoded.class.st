"
I read and write application/x-www-form-urlencoded, the format of the forms of HTML and of most queries. I work with collections of associations from a name to a value. WhatwgUrlSearchParams is easier to use for one list that changes.

```
(WhatwgFormUrlencoded parse: 'a=1&b=x+y&&c') asArray >>> {'a' -> '1'. 'b' -> 'x y'. 'c' -> ''}
```
```
WhatwgFormUrlencoded serialize: {'name' -> 'é ~'} >>> 'name=%C3%A9+%7E'
```
"
Class {
	#name : 'WhatwgFormUrlencoded',
	#superclass : 'Object',
	#category : 'WhatwgUrl-Core-Search params',
	#package : 'WhatwgUrl-Core',
	#tag : 'Search params'
}

{ #category : 'parsing' }
WhatwgFormUrlencoded class >> decode: aByteArray [
	"A plus sign is a space. #copyReplaceAll:with: would take a time that grows with the square of the number of plus signs."

	| bytes |
	bytes := aByteArray copy
		         replaceAll: $+ asInteger with: Character space asInteger;
		         yourself.
	^ WhatwgUtf8Encoding decode: (WhatwgPercentEncodeSet decodeBytes: bytes)
]

{ #category : 'parsing' }
WhatwgFormUrlencoded class >> parse: aString [
	"Standard, application/x-www-form-urlencoded string parser. Answer a collection of associations."

	^ self parseBytes: (WhatwgUtf8Encoding encode: (WhatwgUtf8Encoding scalarValueString: aString))
]

{ #category : 'parsing' }
WhatwgFormUrlencoded class >> parseBytes: aByteArray [
	"Standard, application/x-www-form-urlencoded parser, for the body of a request. Answer a collection of associations."

	| pairs start |
	pairs := OrderedCollection new.
	start := 1.
	[ start <= aByteArray size ] whileTrue: [
			| stop |
			stop := aByteArray indexOf: $& asInteger startingAt: start.
			stop = 0 ifTrue: [ stop := aByteArray size + 1 ].
			stop > start ifTrue: [ pairs add: (self parsePair: (aByteArray copyFrom: start to: stop - 1)) ].
			start := stop + 1 ].
	^ pairs
]

{ #category : 'parsing' }
WhatwgFormUrlencoded class >> parsePair: aByteArray [
	"Answer the name and the value. Without an equals sign, the value is empty."

	| equals |
	equals := aByteArray indexOf: $= asInteger.
	^ equals = 0
		  ifTrue: [ (self decode: aByteArray) -> '' ]
		  ifFalse: [ (self decode: (aByteArray first: equals - 1)) -> (self decode: (aByteArray allButFirst: equals)) ]
]

{ #category : 'serializing' }
WhatwgFormUrlencoded class >> serialize: associations [
	"Standard, application/x-www-form-urlencoded serializer, with UTF-8."

	^ self serialize: associations encoding: WhatwgUtf8Encoding default
]

{ #category : 'serializing' }
WhatwgFormUrlencoded class >> serialize: associations encoding: anEncoding [
	"Standard, application/x-www-form-urlencoded serializer. A form of a page in another encoding uses it."

	| set |
	set := WhatwgPercentEncodeSet formUrlencoded.
	^ String streamContents: [ :out |
			  associations
				  do: [ :each |
						  out
							  nextPutAll: (set encode: each key asString using: anEncoding);
							  nextPut: $=;
							  nextPutAll: (set encode: each value asString using: anEncoding) ]
				  separatedBy: [ out nextPut: $& ] ]
]
