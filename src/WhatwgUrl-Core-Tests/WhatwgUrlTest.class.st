"
I test WhatwgUrl: reading, resolving, comparing and writing an address.
"
Class {
	#name : 'WhatwgUrlTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'tests' }
WhatwgUrlTest >> testAddressesThatZnUrlReadsInAnotherWay [

	self assert: 'http://0x7f.1/' parsesTo: 'http://127.0.0.1/'.
	self assertRefused: 'http://1.2.3.4.5/'.
	self assert: (self unicode: 'https://fa\u00DF.ExAmPlE/') parsesTo: 'https://xn--fa-hia.example/'.
	self assert: 'http:\\x\y' parsesTo: 'http://x/y'.
	self assert: 'http://example.com:80/' parsesTo: 'http://example.com/'
]

{ #category : 'tests' }
WhatwgUrlTest >> testAsKey [

	| dictionary url |
	url := self url: 'https://x/a'.
	dictionary := Dictionary new.
	dictionary at: url copy put: 1.
	url pathname: 'b'.
	self assert: (dictionary at: (self url: 'https://X/a')) equals: 1.
	self deny: (dictionary includesKey: url)
]

{ #category : 'tests' }
WhatwgUrlTest >> testAsStringWithoutScheme [

	self assert: (self url: 'data:text/plain,a?b#c') asStringWithoutScheme equals: 'text/plain,a?b#c'.
	self assert: (self url: 'https://x/#c') asStringWithoutFragment equals: 'https://x/'
]

{ #category : 'tests' }
WhatwgUrlTest >> testBaseCanBeAnAddress [

	| base |
	base := self url: 'https://x/a/b?c#d'.
	self assert: (WhatwgUrl fromString: 'e' base: base) asString equals: 'https://x/a/e'.
	self assert: base asString equals: 'https://x/a/b?c#d'
]

{ #category : 'tests' }
WhatwgUrlTest >> testCanParse [

	self assert: (WhatwgUrl canParse: 'https://x').
	self deny: (WhatwgUrl canParse: 'x').
	self assert: (WhatwgUrl canParse: 'x' base: 'https://x')
]

{ #category : 'tests' }
WhatwgUrlTest >> testCopyIsIndependent [

	| url copy |
	url := self url: 'https://x/a?b=1'.
	url searchParams.
	copy := url copy.
	copy pathname: 'c'.
	copy searchParams append: 'd' value: 2.
	self assert: url asString equals: 'https://x/a?b=1'.
	self assert: copy asString equals: 'https://x/c?b=1&d=2'.
	self deny: url searchParams identicalTo: copy searchParams
]

{ #category : 'tests' }
WhatwgUrlTest >> testEmptyQueryIsNotNoQuery [

	self assert: (self url: 'https://x/?') query equals: ''.
	self assert: (self url: 'https://x/?') search equals: ''.
	self assert: (self url: 'https://x/') query isNil.
	self deny: (self url: 'https://x/?') equals: (self url: 'https://x/')
]

{ #category : 'tests' }
WhatwgUrlTest >> testEncodingOfTheQuery [
	"The standard uses another encoding in the query of a special scheme only, and never in a web socket."

	| latin |
	latin := WhatwgFakeEncoding new.
	{
		('https://x/' -> 'https://x/%C3%A9?%E9#%C3%A9').
		('ws://x/' -> 'ws://x/%C3%A9?%C3%A9#%C3%A9').
		('foo://x/' -> 'foo://x/%C3%A9?%C3%A9#%C3%A9') } do: [ :each |
			| input |
			input := self unicode: each key , '\u00E9?\u00E9#\u00E9'.
			self
				assert: (WhatwgUrl
						 fromString: input
						 base: nil
						 encoding: latin
						 ifError: [ self fail ]) asString
				equals: each value ]
]

{ #category : 'tests' }
WhatwgUrlTest >> testEquality [

	self assert: (self url: 'HTTPS://EXAMPLE.org:443/a/../b') equals: (self url: 'https://example.org/b').
	self assert: (self url: 'HTTPS://EXAMPLE.org:443') hash equals: (self url: 'https://example.org/') hash.
	self deny: (self url: 'https://x/a') equals: (self url: 'https://x/a#b').
	self assert: ((self url: 'https://x/a') equalsWithoutFragment: (self url: 'https://x/a#b')).
	self deny: (self url: 'https://x/') equals: 'https://x/'
]

{ #category : 'tests' }
WhatwgUrlTest >> testErrorOfAVeryLongInputIsShort [

	[
		WhatwgUrl fromString: (String new: 100000 withAll: $a).
		self fail ]
		on: WhatwgUrlParseError
		do: [ :error | self assert: error messageText size < 500 ]
]

{ #category : 'tests' }
WhatwgUrlTest >> testFromStringIfError [

	self assert: (WhatwgUrl fromString: 'x' ifError: [ 'nothing' ]) equals: 'nothing'.
	self assert: (WhatwgUrl fromString: 'https://x' ifError: [ self fail ]) asString equals: 'https://x/'.
	self assert: (WhatwgUrl fromString: 'https://x:y' ifError: [ :error | error name ]) equals: #'port-invalid'.
	self
		assert: (WhatwgUrl fromString: 'a' base: 'no base' ifError: [ :error | error name ])
		equals: #'missing-scheme-non-relative-URL'
]

{ #category : 'tests' }
WhatwgUrlTest >> testFromStringSignals [

	[
		WhatwgUrl fromString: 'http://1.2.3.4.5/'.
		self fail ]
		on: WhatwgUrlParseError
		do: [ :error |
				self assert: error input equals: 'http://1.2.3.4.5/'.
				self assert: error reason equals: #'IPv4-too-many-parts'.
				self assert: error validationError isFailure.
				self assert: (error messageText includesSubstring: 'http://1.2.3.4.5/') ]
]

{ #category : 'tests' }
WhatwgUrlTest >> testFromStringWithARefusedBaseBlamesTheBase [

	[
		WhatwgUrl fromString: 'https://ok.example/' base: 'nonsense'.
		self fail ]
		on: WhatwgUrlParseError
		do: [ :error |
				self assert: error input equals: 'nonsense'.
				self assert: (error messageText includesSubstring: 'nonsense') ]
]

{ #category : 'tests' }
WhatwgUrlTest >> testFromStringWithBaseSignals [

	self should: [ WhatwgUrl fromString: 'a' base: 'mailto:a@b' ] raise: WhatwgUrlParseError.
	[
		WhatwgUrl fromString: 'a' base: 'b'.
		self fail ]
		on: WhatwgUrlParseError
		do: [ :error | self assert: error reason equals: #'missing-scheme-non-relative-URL' ]
]

{ #category : 'tests - speed' }
WhatwgUrlTest >> testManySegmentsTakeATimeThatGrowsWithTheLength [
	"With a time that grows with its square, this takes minutes and passes the time limit of a test."

	self assert: (WhatwgUrl parse: 'http://a/' , ('a/' repeat: 400000)) segments size equals: 400001
]

{ #category : 'tests' }
WhatwgUrlTest >> testParseAnswersNil [

	self assert: (WhatwgUrl parse: '/a') isNil.
	self assert: (WhatwgUrl parse: '/a' base: 'https://x/b/c') asString equals: 'https://x/a'.
	self assert: (WhatwgUrl parse: '/a' base: 'no base') isNil
]

{ #category : 'tests' }
WhatwgUrlTest >> testParts [

	| url |
	url := self url: 'https://user:pass@example.org:8080/a%2Fb/c?q=1#f'.
	self assert: url scheme equals: 'https'.
	self assert: url username equals: 'user'.
	self assert: url password equals: 'pass'.
	self assert: url parsedHost isDomain.
	self assert: url portNumber equals: 8080.
	self assert: url segments asArray equals: #( 'a%2Fb' 'c' ).
	self assert: url decodedSegments asArray equals: #( 'a/b' 'c' ).
	self assert: url opaquePath isNil.
	self assert: url query equals: 'q=1'.
	self assert: url fragment equals: 'f'
]

{ #category : 'tests' }
WhatwgUrlTest >> testPartsThatAreNotThere [

	| url |
	url := self url: 'mailto:a@b'.
	self assert: url hasOpaquePath.
	self assert: url opaquePath equals: 'a@b'.
	self assertEmpty: url segments.
	self assert: url parsedHost isNil.
	self assert: url hostname equals: ''.
	self assert: url port equals: ''.
	self assert: url portNumber isNil.
	self assert: url portOrDefault isNil.
	self assert: url query isNil.
	self assert: url search equals: ''.
	self assert: url fragment isNil.
	self assert: url hashPart equals: ''
]

{ #category : 'tests' }
WhatwgUrlTest >> testPathStartsWith [

	| url |
	url := self url: 'https://x/foo/bar'.
	self assert: (url pathStartsWithPathOf: (self url: 'https://y/foo')).
	self deny: (url pathStartsWithPathOf: (self url: 'https://x/fo')).
	self deny: (url pathStartsWithPathOf: (self url: 'mailto:a')).
	self deny: ((self url: 'mailto:a') pathStartsWithPathOf: url)
]

{ #category : 'tests' }
WhatwgUrlTest >> testPathThatLooksLikeAHost [
	"Standard, URL serializer: without the /. the path would become a host when the text is read again."

	self assert: 'web+demo:/.//not-a-host/' parsesTo: 'web+demo:/.//not-a-host/'.
	self assert: 'web+demo:/a/..//b' parsesTo: 'web+demo:/.//b'.
	self assert: (self url: 'web+demo:/a/..//b') pathname equals: '//b'
]

{ #category : 'tests' }
WhatwgUrlTest >> testPortOrDefault [

	self assert: (self url: 'https://x/') portOrDefault equals: 443.
	self assert: (self url: 'ws://x:8/') portOrDefault equals: 8.
	self assert: (self url: 'git://x/') portOrDefault isNil
]

{ #category : 'tests' }
WhatwgUrlTest >> testPrintString [

	self assert: ((self url: 'https://x') printString includesSubstring: 'https://x/')
]

{ #category : 'tests' }
WhatwgUrlTest >> testResolve [

	| base |
	base := self url: 'https://example.org/a/b?q#f'.
	{
		('c' -> 'https://example.org/a/c').
		('../c' -> 'https://example.org/c').
		('/c' -> 'https://example.org/c').
		('//c' -> 'https://c/').
		('?c' -> 'https://example.org/a/b?c').
		('#c' -> 'https://example.org/a/b?q#c').
		('' -> 'https://example.org/a/b?q').
		('mailto:a@b' -> 'mailto:a@b') } do: [ :each | self assert: (base resolve: each key) asString equals: each value ]
]

{ #category : 'tests' }
WhatwgUrlTest >> testResolveThatFails [

	| base |
	base := self url: 'mailto:a@b'.
	self should: [ base resolve: 'c' ] raise: WhatwgUrlParseError.
	self assert: (base resolve: 'c' ifError: [ :error | error name ]) equals: #'missing-scheme-non-relative-URL'.
	self assert: (base resolve: '#c' ifError: [ self fail ]) asString equals: 'mailto:a@b#c'
]

{ #category : 'tests' }
WhatwgUrlTest >> testResolvingDoesNotShareThePath [

	| base url |
	base := self url: 'https://x/a/b'.
	url := base resolve: '?q'.
	url pathname: '/other'.
	self assert: base asString equals: 'https://x/a/b'
]

{ #category : 'tests' }
WhatwgUrlTest >> testUnicodeHostname [

	self assert: (self url: 'https://xn--fa-hia.example/') unicodeHostname equals: (self unicode: 'fa\u00DF.example').
	self assert: (self url: 'https://[::1]/') unicodeHostname equals: '[::1]'.
	self assert: (self url: 'mailto:a@b') unicodeHostname equals: ''
]

{ #category : 'tests' }
WhatwgUrlTest >> testValuesThatAreNoCodePoint [
	"A character of Pharo can have a value over U+10FFFF."

	self assert: 'https://x/' , (Character value: 16r110000) asString parsesTo: 'https://x/%EF%BF%BD'
]

{ #category : 'tests' }
WhatwgUrlTest >> testWrittenFormIsReadAsTheSame [

	#( 'file:///C|/a' 'x:/..//y' 'https://a/b c?d=e#f g' 'data: x ?a' 'blob:https://a/b' 'https://0x7f.1/' ) do: [ :each |
			| url |
			url := self url: each.
			self assert: url asString parsesTo: url asString ]
]

{ #category : 'tests' }
WhatwgUrlTest >> url: aString [

	^ WhatwgUrl fromString: aString
]
