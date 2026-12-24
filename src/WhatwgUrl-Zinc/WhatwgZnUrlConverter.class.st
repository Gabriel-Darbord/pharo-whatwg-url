"
I turn a WhatwgUrl into a ZnUrl for the client of Zinc, and back. Use me through WhatwgUrl>>#asZnUrl and WhatwgUrl class>>#fromZnUrl:.

```
(WhatwgUrl fromString: 'http://0x7f.1:80/a%20b?c=d') asZnUrl asString >>> 'http://127.0.0.1/a%20b?c=d'
```
```
(WhatwgUrl fromZnUrl: (ZnUrl fromString: 'http://0x7f.1/a b')) asString >>> 'http://127.0.0.1/a%20b'
```

ZnUrl keeps each part decoded and writes it again in its own way. So this is lost:

- which characters had a percent sign: %7E becomes ~, and + in the query becomes %20.
- bytes that are not UTF-8: %FF becomes %EF%BF%BD, the character U+FFFD.
- in the query, the place of a name that comes several times: its values are written together. An empty query, and an empty part between two &, are left out. When a name has a value and also comes without an equals sign, only the values stay.
- a password without a user name.
- when the scheme is not special, the uppercase letters of the host, and the difference between no host and an empty host, or between no path and the path /.

ZnUrl writes the brackets of an IPv6 host as %5B and %5D. #fromZnUrl: reads such a host well.

An address with an opaque path, such as data:,x, does not fit into a ZnUrl: I signal an error. The exceptions are mailto: and telnet:, which ZnUrl knows.

Zinc limits how many different names a query can have. For more, ZnUrl signals ZnTooManyDictionaryEntries, and so do I.
"
Class {
	#name : 'WhatwgZnUrlConverter',
	#superclass : 'Object',
	#category : 'WhatwgUrl-Zinc',
	#package : 'WhatwgUrl-Zinc'
}

{ #category : 'private' }
WhatwgZnUrlConverter >> decodeIfNotEmpty: aString [

	^ aString ifNotEmpty: [ WhatwgPercentEncodeSet decode: aString ] ifEmpty: [ nil ]
]

{ #category : 'private' }
WhatwgZnUrlConverter >> hostNameOf: aUrl [
	"A domain has no percent sign. The host of a scheme that is not special can have some."

	^ self decodeIfNotEmpty: aUrl hostname
]

{ #category : 'private' }
WhatwgZnUrlConverter >> isIPv6Host: aStringOrNil [

	^ aStringOrNil isNotNil and: [
		  (aStringOrNil beginsWith: '[') and: [
			  (WhatwgHost parse: aStringOrNil) ifNil: [ false ] ifNotNil: [ :host | host isIPv6Address ] ] ]
]

{ #category : 'private' }
WhatwgZnUrlConverter >> textFrom: aZnUrl [
	"Answer the address as text for the parser of the standard. It is what aZnUrl writes, but for an IPv6 host, whose brackets must not be encoded."

	^ String streamContents: [ :out |
			  aZnUrl scheme ifNotNil: [ :scheme |
					  out
						  nextPutAll: scheme;
						  nextPut: $: ].
			  aZnUrl isSchemeUsingDoubleSlash ifTrue: [ out nextPutAll: '//' ].
			  self writeAuthorityOf: aZnUrl on: out.
			  aZnUrl printPathQueryFragmentOn: out ]
]

{ #category : 'private' }
WhatwgZnUrlConverter >> writeAuthorityOf: aZnUrl on: aStream [

	(self isIPv6Host: aZnUrl host) ifFalse: [ ^ aZnUrl printAuthorityOn: aStream ].
	aZnUrl copy
		host: nil;
		port: nil;
		printAuthorityOn: aStream.
	aStream nextPutAll: aZnUrl host.
	aZnUrl port ifNotNil: [ :port |
			aStream
				nextPut: $:;
				print: port ]
]

{ #category : 'private' }
WhatwgZnUrlConverter >> znQueryOf: aUrl [

	| dictionary |
	aUrl query ifNil: [ ^ nil ].
	dictionary := ZnMultiValueDictionary new.
	aUrl query splitOn: $& do: [ :pair |
			pair ifNotEmpty: [
					| association |
					association := (WhatwgFormUrlencoded parse: pair) first.
					(pair includes: $=)
						ifTrue: [ dictionary at: association key add: association value ]
						ifFalse: [ dictionary at: association key ifAbsentPut: [ nil ] ] ] ].
	^ dictionary
]

{ #category : 'private' }
WhatwgZnUrlConverter >> znSegmentsOf: aUrl [
	"In a ZnUrl, the character / after the last segment says that the path ends with a slash, and the path / has no segment."

	| segments |
	segments := aUrl decodedSegments asOrderedCollection.
	(segments isNotEmpty and: [ segments last isEmpty ]) ifTrue: [
			segments removeLast.
			segments ifNotEmpty: [ segments add: $/ ] ].
	^ segments ifEmpty: [ nil ]
]

{ #category : 'private' }
WhatwgZnUrlConverter >> znUrlFrom: aUrl [

	(ZnUrl schemesNotUsingDoubleSlash includes: aUrl scheme) = aUrl hasOpaquePath ifFalse: [
		self error: 'A ZnUrl cannot have the path of ' , aUrl asString ].
	aUrl hasOpaquePath ifTrue: [ ^ ZnUrl fromString: aUrl asString ].
	^ ZnUrl new
		  scheme: aUrl scheme;
		  username: (self decodeIfNotEmpty: aUrl username);
		  password: (self decodeIfNotEmpty: aUrl password);
		  host: (self hostNameOf: aUrl);
		  port: aUrl portNumber;
		  segments: (self znSegmentsOf: aUrl);
		  query: (self znQueryOf: aUrl);
		  fragment: (aUrl fragment ifNotNil: [ :fragment | WhatwgPercentEncodeSet decode: fragment ]);
		  yourself
]
