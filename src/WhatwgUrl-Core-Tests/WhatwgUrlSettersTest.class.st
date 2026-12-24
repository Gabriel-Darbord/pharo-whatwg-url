"
I test the parts of WhatwgUrl that can be set, beside the cases of web-platform-tests.
"
Class {
	#name : 'WhatwgUrlSettersTest',
	#superclass : 'WhatwgTestCase',
	#instVars : [
		'url'
	],
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'running' }
WhatwgUrlSettersTest >> setUp [

	super setUp.
	url := WhatwgUrl fromString: 'https://user:pass@example.org:8080/a/b?c=d#e'
]

{ #category : 'tests' }
WhatwgUrlSettersTest >> testDefaultPortIsRemoved [

	url port: 443.
	self assert: url port equals: ''.
	url
		port: 80;
		protocol: 'http'.
	self assert: url portNumber isNil
]

{ #category : 'tests' }
WhatwgUrlSettersTest >> testHref [

	| params |
	params := url searchParams.
	url href: 'mailto:a?b=c'.
	self assert: url asString equals: 'mailto:a?b=c'.
	self assert: url searchParams identicalTo: params.
	self assert: (params get: 'b') equals: 'c'.
	url href: 'https://x/'.
	self assert: url asString equals: 'https://x/'
]

{ #category : 'tests' }
WhatwgUrlSettersTest >> testHrefThatIsNoAddress [

	self should: [ url href: 'x' ] raise: WhatwgUrlParseError.
	self assert: url asString equals: 'https://user:pass@example.org:8080/a/b?c=d#e'
]

{ #category : 'tests' }
WhatwgUrlSettersTest >> testOpaquePathCannotChange [

	| mail |
	mail := WhatwgUrl fromString: 'mailto:a@b'.
	mail
		pathname: '/x';
		host: 'x';
		hostname: 'x';
		port: 1;
		username: 'x';
		password: 'x'.
	self assert: mail asString equals: 'mailto:a@b'
]

{ #category : 'tests' }
WhatwgUrlSettersTest >> testRemovingParts [

	url
		username: '';
		password: '';
		port: '';
		pathname: '';
		search: '';
		hashPart: ''.
	self assert: url asString equals: 'https://example.org/'.
	self assert: url query isNil.
	self assert: url fragment isNil
]

{ #category : 'tests' }
WhatwgUrlSettersTest >> testSearchParamsWriteTheQuery [

	url searchParams
		set: 'c' value: 'x y';
		append: 'f' value: 1.
	self assert: url search equals: '?c=x+y&f=1'
]

{ #category : 'tests' }
WhatwgUrlSettersTest >> testSettingEachPart [

	url
		protocol: 'http';
		username: 'me@';
		password: 'p:w';
		hostname: '0x7f.1';
		port: 90;
		pathname: 'x y/../z';
		search: 'q r';
		hashPart: 's t'.
	self assert: url asString equals: 'http://me%40:p%3Aw@127.0.0.1:90/z?q%20r#s%20t'
]

{ #category : 'tests' }
WhatwgUrlSettersTest >> testSettingHost [

	url host: 'x.y:90'.
	self assert: url host equals: 'x.y:90'.
	url host: 'z'.
	self assert: url host equals: 'z:90'
]

{ #category : 'tests' }
WhatwgUrlSettersTest >> testValuesThatAreNotPossibleChangeNothing [

	url
		protocol: 'mailto';
		hostname: 'a b';
		hostname: '';
		host: '1.2.3.4.5';
		port: '65536';
		port: 'x'.
	self assert: url asString equals: 'https://user:pass@example.org:8080/a/b?c=d#e'
]
