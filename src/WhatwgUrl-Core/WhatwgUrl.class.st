"
I am an address of the web, read and written as the URL Standard of the WHATWG says: as browsers and Node do.

```
(WhatwgUrl fromString: 'HTTP://User@EXAMPLE.com:80/a/../b c?q#f') asString >>> 'http://User@example.com/b%20c?q#f'
```
```
(WhatwgUrl fromString: '../c' base: 'https://example.org/a/b/') asString >>> 'https://example.org/a/c'
```

A string that is no address:

```
WhatwgUrl fromString: 'http://1.2.3.4.5/' ifError: [ :error | error name ] >>> #'IPv4-too-many-parts'
```
```
WhatwgUrl parse: 'no address' >>> nil
```

- #fromString: and #fromString:base: signal WhatwgUrlParseError.
- #fromString:ifError: and #fromString:base:ifError: evaluate a block.
- #parse: and #parse:base: answer nil.
- #canParse: and #canParse:base: answer a boolean.
- #validationErrorsIn: answers all that is not well written, even in an address that is accepted.

Each part can be read and set under the name that it has in the class URL of browsers: href, protocol, username, password, host, hostname, port, pathname, search, searchParams and origin. The fragment is #hashPart, because #hash is a message of every object. These setters ignore a value that is not possible, as the standard says; only #href: signals.

```
(WhatwgUrl fromString: 'https://example.org/a') port: '8080'; pathname: 'x y'; asString >>> 'https://example.org:8080/x%20y'
```

The parts as objects are #scheme, #parsedHost, #portNumber, #segments, #opaquePath, #query and #fragment.

Two addresses are equal when they are written in the same way. I can change, so use a copy as the key of a Dictionary.

I open no connection, and I look up no name.
"
Class {
	#name : 'WhatwgUrl',
	#superclass : 'Object',
	#instVars : [
		'scheme',
		'username',
		'password',
		'host',
		'port',
		'segments',
		'opaquePath',
		'query',
		'fragment',
		'searchParams'
	],
	#classVars : [
		'DefaultPorts'
	],
	#category : 'WhatwgUrl-Core-Url',
	#package : 'WhatwgUrl-Core',
	#tag : 'Url'
}

{ #category : 'private' }
WhatwgUrl class >> baseFrom: aUrlOrString [
	"Answer an address, or nil without a base. Signal WhatwgUrlParseError for a string that is no address."

	^ aUrlOrString isString
		  ifTrue: [ self fromString: aUrlOrString ]
		  ifFalse: [ aUrlOrString ]
]

{ #category : 'testing' }
WhatwgUrl class >> canParse: aString [
	"Standard, the static method canParse(url)."

	^ self canParse: aString base: nil
]

{ #category : 'testing' }
WhatwgUrl class >> canParse: aString base: aUrlOrString [
	"Standard, the static method canParse(url, base)."

	^ (self parse: aString base: aUrlOrString) isNotNil
]

{ #category : 'accessing' }
WhatwgUrl class >> defaultPortOf: aString [
	"Standard, default port: answer nil for a scheme that has none."

	^ DefaultPorts at: aString ifAbsent: [ nil ]
]

{ #category : 'instance creation' }
WhatwgUrl class >> fromString: aString [
	"Answer the address that aString gives. Signal WhatwgUrlParseError when it gives none."

	^ self fromString: aString base: nil
]

{ #category : 'instance creation' }
WhatwgUrl class >> fromString: aString base: aUrlOrString [
	"The same as #fromString:, but aString can be relative to a base address, or nil. When the base is refused, the error is about the base."

	^ self fromString: aString base: (self baseFrom: aUrlOrString) ifError: [ :error | self signalError: error for: aString ]
]

{ #category : 'instance creation' }
WhatwgUrl class >> fromString: aString base: aUrlOrString encoding: anEncoding ifError: aBlock [
	"Standard, URL parser. anEncoding writes the characters of the query that are not ASCII: a browser gives the encoding of the page there."

	| base parser |
	base := aUrlOrString isString
		        ifTrue: [ self fromString: aUrlOrString ifError: [ :error | ^ aBlock cull: error ] ]
		        ifFalse: [ aUrlOrString ].
	parser := WhatwgUrlParser new.
	parser encoding: anEncoding.
	^ (parser parse: aString base: base) ifNil: [ aBlock cull: parser failure ]
]

{ #category : 'instance creation' }
WhatwgUrl class >> fromString: aString base: aUrlOrString ifError: aBlock [
	"The same as #fromString:base:, but answer the value of aBlock, which can take the validation error, when aString or the base gives no address."

	^ self
		  fromString: aString
		  base: aUrlOrString
		  encoding: WhatwgUtf8Encoding default
		  ifError: aBlock
]

{ #category : 'instance creation' }
WhatwgUrl class >> fromString: aString ifError: aBlock [
	"The same as #fromString:, but answer the value of aBlock, which can take the validation error, when aString gives no address."

	^ self fromString: aString base: nil ifError: aBlock
]

{ #category : 'class initialization' }
WhatwgUrl class >> initialize [
	"Standard, special schemes and their default ports."

	DefaultPorts := Dictionary newFromPairs: #( 'ftp' 21 'file' nil 'http' 80 'https' 443 'ws' 80 'wss' 443 )
]

{ #category : 'testing' }
WhatwgUrl class >> isDriveLetter: aString [
	"Standard, Windows drive letter."

	^ aString size = 2 and: [
			  (aString second = $: or: [ aString second = $| ]) and: [
				  (aString first between: $a and: $z) or: [ aString first between: $A and: $Z ] ] ]
]

{ #category : 'testing' }
WhatwgUrl class >> isSpecialScheme: aString [
	"Standard, special scheme."

	^ DefaultPorts includesKey: aString
]

{ #category : 'instance creation' }
WhatwgUrl class >> parse: aString [
	"Standard, the static method parse(url): answer an address, or nil when aString gives none."

	^ self parse: aString base: nil
]

{ #category : 'instance creation' }
WhatwgUrl class >> parse: aString base: aUrlOrString [
	"Standard, the static method parse(url, base)."

	^ self fromString: aString base: aUrlOrString ifError: [ nil ]
]

{ #category : 'private' }
WhatwgUrl class >> signalError: aValidationError for: aString [

	^ WhatwgUrlParseError new
		  input: aString validationError: aValidationError;
		  signal
]

{ #category : 'accessing' }
WhatwgUrl class >> specialSchemes [
	"Standard, special scheme."

	^ DefaultPorts keys
]

{ #category : 'validation' }
WhatwgUrl class >> validationErrorsIn: aString [
	"Answer all the validation errors of the standard that aString has, in the order in which the parser finds them. When the last one is a failure, aString is no address. An empty collection says that aString is a valid URL string."

	^ self validationErrorsIn: aString base: nil
]

{ #category : 'validation' }
WhatwgUrl class >> validationErrorsIn: aString base: aUrlOrString [
	"The errors of the base are not in the answer. Signal WhatwgUrlParseError when it is no address."

	| base errors |
	base := self baseFrom: aUrlOrString.
	errors := OrderedCollection new.
	WhatwgUrlParser new
		recordErrorsIn: errors;
		parse: aString base: base.
	^ errors asArray
]

{ #category : 'comparing' }
WhatwgUrl >> = anObject [
	"Standard, URL equivalence: two addresses are equal when they are written in the same way."

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ self href = anObject href ]
]

{ #category : 'private - parser' }
WhatwgUrl >> addSegment: aString [

	segments add: aString
]

{ #category : 'converting' }
WhatwgUrl >> asString [
	"Answer the whole address, in ASCII."

	^ self href
]

{ #category : 'converting' }
WhatwgUrl >> asStringWithoutFragment [
	"Standard, URL serializer with exclude fragment."

	^ String streamContents: [ :out | self serializeOn: out withFragment: false ]
]

{ #category : 'converting' }
WhatwgUrl >> asStringWithoutScheme [
	"Standard, URL serializer with exclude scheme. A data: or a javascript: address has its data there."

	^ String streamContents: [ :out | self serializeWithoutSchemeOn: out withFragment: true ]
]

{ #category : 'private' }
WhatwgUrl >> blobOrigin [
	"Standard, origin: the address after blob: gives the origin when it is one of the web."

	^ (self class parse: self pathname) ifNil: [ WhatwgOrigin opaque ] ifNotNil: [ :url |
			  (#( 'http' 'https' ) includes: url scheme)
				  ifTrue: [ url origin ]
				  ifFalse: [ WhatwgOrigin opaque ] ]
]

{ #category : 'testing' }
WhatwgUrl >> cannotHaveCredentialsOrPort [
	"Standard, cannot have a username/password/port."

	^ host isNil or: [ host isEmpty or: [ self isFile ] ]
]

{ #category : 'accessing - record' }
WhatwgUrl >> decodedSegments [
	"Answer the parts of the path without percent encoding. A part can then have a / in it."

	^ segments collect: [ :each | WhatwgPercentEncodeSet decode: each ] as: Array
]

{ #category : 'private - parser' }
WhatwgUrl >> emptyPath [

	segments := OrderedCollection new
]

{ #category : 'comparing' }
WhatwgUrl >> equalsWithoutFragment: aUrl [
	"Standard, URL equivalence with exclude fragments."

	^ self asStringWithoutFragment = aUrl asStringWithoutFragment
]

{ #category : 'accessing - record' }
WhatwgUrl >> fragment [
	"Answer what is after the #, or nil without a #."

	^ fragment
]

{ #category : 'private - parser' }
WhatwgUrl >> hasDriveLetter [
	"Standard, normalized Windows drive letter, at the start of my path."

	^ segments isNotEmpty and: [ (self class isDriveLetter: segments first) and: [ segments first second = $: ] ]
]

{ #category : 'testing' }
WhatwgUrl >> hasOpaquePath [
	"Standard, has an opaque path."

	^ opaquePath isNotNil
]

{ #category : 'comparing' }
WhatwgUrl >> hash [
	"An address that is a key of a Dictionary or in a Set must not change. Give a copy of it when it can."

	^ self href hash
]

{ #category : 'accessing - browser' }
WhatwgUrl >> hashPart [
	"Standard, the hash getter: the # and the fragment, or an empty string. Its name is another one here, because #hash is a message of every object."

	^ fragment isEmptyOrNil
		  ifTrue: [ '' ]
		  ifFalse: [ '#' , fragment ]
]

{ #category : 'accessing - browser' }
WhatwgUrl >> hashPart: aString [
	"Standard, the hash setter. aString can begin with a #. The empty string removes the fragment."

	| string |
	string := aString asString.
	string ifEmpty: [ fragment := nil ] ifNotEmpty: [ self set: (string withoutPrefix: '#') from: #fragmentState ]
]

{ #category : 'accessing - browser' }
WhatwgUrl >> host [
	"Standard, the host getter: the host name and the port."

	port ifNil: [ ^ self hostname ].
	^ String streamContents: [ :out |
			  out
				  nextPutAll: self hostname;
				  nextPut: $:;
				  print: port ]
]

{ #category : 'accessing - browser' }
WhatwgUrl >> host: aString [
	"Standard, the host setter: a host name, and a port when there is one. Without one, the port stays."

	self hasOpaquePath ifFalse: [ self set: aString from: #hostState ]
]

{ #category : 'accessing - browser' }
WhatwgUrl >> hostname [
	"Standard, the hostname getter. See #parsedHost for the host as an object, and #unicodeHostname for one to show."

	^ host ifNil: [ '' ] ifNotNil: [ host serialized ]
]

{ #category : 'accessing - browser' }
WhatwgUrl >> hostname: aString [
	"Standard, the hostname setter."

	self hasOpaquePath ifFalse: [ self set: aString from: #hostnameState ]
]

{ #category : 'accessing - browser' }
WhatwgUrl >> href [
	"Standard, the href getter."

	^ String streamContents: [ :out | self serializeOn: out withFragment: true ]
]

{ #category : 'accessing - browser' }
WhatwgUrl >> href: aString [
	"Standard, the href setter: become the address that aString gives. Signal WhatwgUrlParseError when it gives none, and do not change."

	| url |
	url := self class fromString: aString.
	scheme := url scheme.
	self
		setAuthorityFrom: url;
		setPathFrom: url;
		setQuery: url query;
		setFragment: url fragment;
		updateSearchParams
]

{ #category : 'testing' }
WhatwgUrl >> includesCredentials [
	"Standard, includes credentials."

	^ username isNotEmpty or: [ password isNotEmpty ]
]

{ #category : 'initialization' }
WhatwgUrl >> initialize [

	super initialize.
	scheme := username := password := ''.
	segments := OrderedCollection new
]

{ #category : 'testing' }
WhatwgUrl >> isFile [

	^ scheme = 'file'
]

{ #category : 'comparing' }
WhatwgUrl >> isSameOriginAs: aUrl [
	"Answer true if we have the same scheme, host and port. An address with an opaque origin has the same origin as no other, and not as itself."

	^ self origin = aUrl origin
]

{ #category : 'testing' }
WhatwgUrl >> isSpecial [
	"Standard, is special: my scheme is ftp, file, http, https, ws or wss."

	^ self class isSpecialScheme: scheme
]

{ #category : 'testing' }
WhatwgUrl >> isWebSocket [

	^ scheme = 'ws' or: [ scheme = 'wss' ]
]

{ #category : 'accessing - record' }
WhatwgUrl >> opaquePath [
	"Answer the path of an address such as mailto:a@b, which has no parts, or nil."

	^ opaquePath
]

{ #category : 'accessing - browser' }
WhatwgUrl >> origin [
	"Standard, origin: answer a WhatwgOrigin. The standard leaves the origin of a file address open, and recommends an opaque one."

	scheme = 'blob' ifTrue: [ ^ self blobOrigin ].
	^ (self isSpecial and: [ self isFile not ])
		  ifTrue: [ WhatwgOrigin scheme: scheme host: host port: port ]
		  ifFalse: [ WhatwgOrigin opaque ]
]

{ #category : 'accessing - record' }
WhatwgUrl >> parsedHost [
	"Answer a WhatwgHost, or nil when I have none, as mailto:a@b. See #host and #hostname for strings."

	^ host
]

{ #category : 'accessing - browser' }
WhatwgUrl >> password [
	"Standard, the password getter. It is percent-encoded."

	^ password
]

{ #category : 'accessing - browser' }
WhatwgUrl >> password: aString [
	"Standard, the password setter."

	self cannotHaveCredentialsOrPort ifFalse: [ password := WhatwgPercentEncodeSet userinfo encode: aString asString ]
]

{ #category : 'comparing' }
WhatwgUrl >> pathStartsWithPathOf: aUrl [
	"Standard, a URL path starts with another one: only whole parts count, so /foobar does not start with /foo. The standard recommends origins, and not paths, for decisions on security."

	| prefix |
	(self hasOpaquePath or: [ aUrl hasOpaquePath ]) ifTrue: [ ^ false ].
	prefix := aUrl segments.
	^ prefix size <= segments size and: [ (segments first: prefix size) = prefix ]
]

{ #category : 'accessing - browser' }
WhatwgUrl >> pathname [
	"Standard, the pathname getter."

	^ String streamContents: [ :out | self serializePathOn: out ]
]

{ #category : 'accessing - browser' }
WhatwgUrl >> pathname: aString [
	"Standard, the pathname setter."

	self hasOpaquePath ifTrue: [ ^ self ].
	self emptyPath.
	self set: aString from: #pathStartState
]

{ #category : 'accessing - browser' }
WhatwgUrl >> port [
	"Standard, the port getter: a string, empty without a port. See #portNumber and #portOrDefault."

	^ port ifNil: [ '' ] ifNotNil: [ port printString ]
]

{ #category : 'accessing - browser' }
WhatwgUrl >> port: aStringOrInteger [
	"Standard, the port setter. The empty string removes the port."

	| string |
	self cannotHaveCredentialsOrPort ifTrue: [ ^ self ].
	string := aStringOrInteger asString.
	string ifEmpty: [ ^ port := nil ].
	self set: string from: #portState
]

{ #category : 'accessing - record' }
WhatwgUrl >> portNumber [
	"Answer the port, or nil when I have none or the one that my scheme has by default."

	^ port
]

{ #category : 'accessing - record' }
WhatwgUrl >> portOrDefault [
	"Answer the port to connect to, or nil when the scheme has none."

	^ port ifNil: [ self class defaultPortOf: scheme ]
]

{ #category : 'copying' }
WhatwgUrl >> postCopy [
	"The copy has its own path and its own list of parameters."

	super postCopy.
	segments := segments copy.
	searchParams := nil
]

{ #category : 'printing' }
WhatwgUrl >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPut: $(.
	self serializeOn: aStream withFragment: true.
	aStream nextPut: $)
]

{ #category : 'accessing - browser' }
WhatwgUrl >> protocol [
	"Standard, the protocol getter: my scheme and a colon."

	^ scheme , ':'
]

{ #category : 'accessing - browser' }
WhatwgUrl >> protocol: aString [
	"Standard, the protocol setter. A special scheme can only become another special scheme."

	self set: aString asString , ':' from: #schemeStartState
]

{ #category : 'accessing - record' }
WhatwgUrl >> query [
	"Answer what is after the ?, or nil without a ?. #search answers the same for both an empty query and no query."

	^ query
]

{ #category : 'converting' }
WhatwgUrl >> resolve: aString [
	"Answer the address that aString gives in a page that has mine. Signal WhatwgUrlParseError when it gives none."

	^ self class fromString: aString base: self
]

{ #category : 'converting' }
WhatwgUrl >> resolve: aString ifError: aBlock [
	"The same as #resolve:, but answer the value of aBlock, which can take the validation error, when aString gives no address."

	^ self class fromString: aString base: self ifError: aBlock
]

{ #category : 'accessing - record' }
WhatwgUrl >> scheme [
	"Answer the scheme without a colon, such as https."

	^ scheme
]

{ #category : 'accessing - browser' }
WhatwgUrl >> search [
	"Standard, the search getter: the ? and the query, or an empty string."

	^ query isEmptyOrNil
		  ifTrue: [ '' ]
		  ifFalse: [ '?' , query ]
]

{ #category : 'accessing - browser' }
WhatwgUrl >> search: aString [
	"Standard, the search setter. aString can begin with a ?. The empty string removes the query."

	| string |
	string := aString asString.
	string ifEmpty: [ query := nil ] ifNotEmpty: [ self set: (string withoutPrefix: '?') from: #queryState ].
	self updateSearchParams
]

{ #category : 'accessing - browser' }
WhatwgUrl >> searchParams [
	"Standard, the searchParams getter: the query as a list. It is always the same object, and each change of it changes me."

	^ searchParams ifNil: [ searchParams := WhatwgUrlSearchParams on: self ]
]

{ #category : 'accessing - record' }
WhatwgUrl >> segments [
	"Answer the parts of the path, still percent-encoded. It is empty for an opaque path: see #opaquePath."

	^ segments
]

{ #category : 'converting' }
WhatwgUrl >> serializeAuthorityOn: aStream [

	aStream nextPutAll: '//'.
	self includesCredentials ifTrue: [
			aStream nextPutAll: username.
			password ifNotEmpty: [
					aStream
						nextPut: $:;
						nextPutAll: password ].
			aStream nextPut: $@ ].
	aStream nextPutAll: self host
]

{ #category : 'converting' }
WhatwgUrl >> serializeOn: aStream withFragment: aBoolean [
	"Standard, URL serializer."

	aStream
		nextPutAll: scheme;
		nextPut: $:.
	self serializeWithoutSchemeOn: aStream withFragment: aBoolean
]

{ #category : 'converting' }
WhatwgUrl >> serializePathOn: aStream [
	"Standard, URL path serializer."

	opaquePath ifNotNil: [ ^ aStream nextPutAll: opaquePath ].
	segments do: [ :each |
			aStream
				nextPut: $/;
				nextPutAll: each ]
]

{ #category : 'converting' }
WhatwgUrl >> serializeWithoutSchemeOn: aStream withFragment: aBoolean [
	"Standard, URL serializer with exclude scheme."

	host
		ifNotNil: [ self serializeAuthorityOn: aStream ]
		ifNil: [ (segments size > 1 and: [ segments first isEmpty ]) ifTrue: [ aStream nextPutAll: '/.' ] ].
	self serializePathOn: aStream.
	query ifNotNil: [
			aStream
				nextPut: $?;
				nextPutAll: query ].
	(aBoolean and: [ fragment isNotNil ]) ifTrue: [
			aStream
				nextPut: $#;
				nextPutAll: fragment ]
]

{ #category : 'private' }
WhatwgUrl >> set: aString from: aState [
	"Read a part of me again, from a state of the parser. A value that the parser refuses changes nothing."

	WhatwgUrlParser new parse: aString asString into: self state: aState
]

{ #category : 'private - parser' }
WhatwgUrl >> setAuthorityFrom: aUrl [

	username := aUrl username.
	password := aUrl password.
	host := aUrl parsedHost.
	port := aUrl portNumber
]

{ #category : 'private - parser' }
WhatwgUrl >> setDriveLetterFrom: aUrl [
	"The file slash state of the standard: a path from the root stays on the drive of the base."

	aUrl hasDriveLetter ifTrue: [ self addSegment: aUrl segments first ]
]

{ #category : 'private - parser' }
WhatwgUrl >> setFragment: aString [

	fragment := aString
]

{ #category : 'private - parser' }
WhatwgUrl >> setHost: aHost [

	host := aHost
]

{ #category : 'private - parser' }
WhatwgUrl >> setOpaquePath: aString [

	opaquePath := aString
]

{ #category : 'private - parser' }
WhatwgUrl >> setPassword: aString [

	password := aString
]

{ #category : 'private - parser' }
WhatwgUrl >> setPathFrom: aUrl [

	segments := aUrl segments copy.
	opaquePath := aUrl opaquePath
]

{ #category : 'private - parser' }
WhatwgUrl >> setPort: anInteger [
	"The default port of the scheme is not kept."

	port := anInteger = (self class defaultPortOf: scheme) ifFalse: [ anInteger ]
]

{ #category : 'private - parser' }
WhatwgUrl >> setQuery: aString [

	query := aString
]

{ #category : 'private - parser' }
WhatwgUrl >> setScheme: aString [

	scheme := aString
]

{ #category : 'private - parser' }
WhatwgUrl >> setUsername: aString [

	username := aString
]

{ #category : 'private - parser' }
WhatwgUrl >> shortenPath [
	"Standard, shorten a url's path. The drive letter of a file address stays."

	segments ifEmpty: [ ^ self ].
	(segments size = 1 and: [ self isFile and: [ self hasDriveLetter ] ]) ifTrue: [ ^ self ].
	segments removeLast
]

{ #category : 'accessing - browser' }
WhatwgUrl >> unicodeHostname [
	"Answer the host to show to a person, without Punycode. Compare hosts with #hostname, not with this."

	^ host ifNil: [ '' ] ifNotNil: [ host unicode ]
]

{ #category : 'private' }
WhatwgUrl >> updateSearchParams [

	searchParams ifNotNil: [ searchParams updateFromUrl ]
]

{ #category : 'accessing - browser' }
WhatwgUrl >> username [
	"Standard, the username getter. It is percent-encoded."

	^ username
]

{ #category : 'accessing - browser' }
WhatwgUrl >> username: aString [
	"Standard, the username setter."

	self cannotHaveCredentialsOrPort ifFalse: [ username := WhatwgPercentEncodeSet userinfo encode: aString asString ]
]
