"
I test the way from a WhatwgUrl to a ZnUrl and back, with what is lost.
"
Class {
	#name : 'WhatwgZnUrlConverterTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Zinc-Tests',
	#package : 'WhatwgUrl-Zinc-Tests'
}

{ #category : 'tests' }
WhatwgZnUrlConverterTest >> assert: aString comesBackAs: expected [

	self assert: (WhatwgUrl fromZnUrl: (self znUrl: aString)) asString equals: expected
]

{ #category : 'tests' }
WhatwgZnUrlConverterTest >> testAHostCannotChangeTheOtherParts [

	#( 'a/b' 'a@b' 'a?b' 'a#b' 'a:1' '[::1]/b' '[::1]@b' ) do: [ :each |
			| url |
			url := ZnUrl new
				       scheme: #http;
				       host: each;
				       yourself.
			self assert: (WhatwgUrl fromZnUrl: url ifError: [ nil ]) isNil ]
]

{ #category : 'tests' }
WhatwgZnUrlConverterTest >> testFromZnUrl [
	"A ZnUrl can have a host that ZnUrl did not understand."

	self assert: (WhatwgUrl fromZnUrl: (ZnUrl fromString: 'http://0x7f.1/')) asString equals: 'http://127.0.0.1/'.
	self
		assert: (WhatwgUrl fromZnUrl: (ZnUrl new
					  scheme: #http;
					  host: (self unicode: 'fa\u00DF.example');
					  yourself)) asString
		equals: 'http://xn--fa-hia.example/'.
	self assert: (WhatwgUrl fromZnUrl: (ZnUrl fromString: 'http://x/a/%2E%2E/b')) asString equals: 'http://x/b'
]

{ #category : 'tests' }
WhatwgZnUrlConverterTest >> testFromZnUrlThatIsNoAddress [

	self should: [ WhatwgUrl fromZnUrl: (ZnUrl fromString: 'http://1.2.3.4.5/') ] raise: WhatwgUrlParseError.
	self
		assert: (WhatwgUrl fromZnUrl: (ZnUrl fromString: '/a/b') ifError: [ :error | error name ])
		equals: #'missing-scheme-non-relative-URL'
]

{ #category : 'tests' }
WhatwgZnUrlConverterTest >> testNothingIsLost [

	#( 'https://example.org/' 'https://example.org/a//b//' 'https://example.org//' 'https://example.org/a%2Fb/%2F'
	   'https://me:p%3Aw@example.org:81/?a=b&c=d&e#f' 'https://xn--fa-hia.example/%C3%A9' 'https://[::1]:81/' 'https://a@[::1]/'
	   'ws://example.org/a' 'https://example.org/%25zz' ) do: [ :each | self assert: each comesBackAs: each ]
]

{ #category : 'tests' }
WhatwgZnUrlConverterTest >> testOpaquePath [

	#( 'data:,x' 'mailto:/a' ) do: [ :each |
			self
				should: [ self znUrl: each ]
				raise: Error
				whoseDescriptionIncludes: 'cannot have the path'
				description: each ].
	self assert: (self znUrl: 'mailto:a@b?subject=c') mailToAddress equals: 'a@b'
]

{ #category : 'tests' }
WhatwgZnUrlConverterTest >> testParts [

	| url |
	url := self znUrl: 'https://me%40:p%3Aw@Example.org:8080/a%2Fb/c%20d?e=f+g&h#i%20j'.
	self assert: url scheme equals: #https.
	self assert: url username equals: 'me@'.
	self assert: url password equals: 'p:w'.
	self assert: url host equals: 'example.org'.
	self assert: url port equals: 8080.
	self assert: url pathSegments asArray equals: #( 'a/b' 'c d' ).
	self assert: (url queryAt: 'e') equals: 'f g'.
	self assert: (url query includesKey: 'h').
	self assert: url fragment equals: 'i j'
]

{ #category : 'tests' }
WhatwgZnUrlConverterTest >> testPartsThatAreNotThere [

	| url |
	url := self znUrl: 'https://example.org'.
	self deny: url hasUsername.
	self deny: url hasPassword.
	self deny: url hasPort.
	self deny: url hasPath.
	self deny: url hasQuery.
	self deny: url hasFragment.
	self assert: url equals: (ZnUrl fromString: 'https://example.org/')
]

{ #category : 'tests' }
WhatwgZnUrlConverterTest >> testSameAsZnUrlForSimpleAddresses [

	#( 'https://example.org/' 'https://example.org/a/b' 'https://example.org/a/b/' 'http://example.org:81/a?b=c&d=e#f'
	   'https://me:pw@example.org/' 'file:///etc/hosts' 'mailto:a@example.org' ) do: [ :each |
		self assert: (self znUrl: each) equals: (ZnUrl fromString: each) ]
]

{ #category : 'tests' }
WhatwgZnUrlConverterTest >> testWhatIsLost [
	"The list in the comment of WhatwgZnUrlConverter."

	{
		('https://x/%7E?a+b=%7E' -> 'https://x/~?a%20b=~').
		('https://x/%FF' -> 'https://x/%EF%BF%BD').
		('https://x/?a=1&b=2&a=3' -> 'https://x/?a=1&a=3&b=2').
		('https://x/?a&a=1' -> 'https://x/?a=1').
		('https://x/?a=1&&b=2' -> 'https://x/?a=1&b=2').
		('https://x/?' -> 'https://x/').
		('https://:pw@x/' -> 'https://x/').
		('git://GitHub.com' -> 'git://github.com/').
		('foo:/a' -> 'foo:///a') } do: [ :each | self assert: each key comesBackAs: each value ]
]

{ #category : 'tests' }
WhatwgZnUrlConverterTest >> testZincClientTakesAnAddress [

	| client |
	client := ZnClient new.
	client url: (WhatwgUrl fromString: 'http://0x7f.1/a b').
	self assert: client request url host equals: '127.0.0.1'.
	self assert: client request url pathPrintString equals: '/a%20b'.
	client close
]

{ #category : 'tests' }
WhatwgZnUrlConverterTest >> znUrl: aString [

	^ (WhatwgUrl fromString: (self unicode: aString)) asZnUrl
]
