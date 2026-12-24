"
I test the hosts, with the examples of the URL Standard, 3 Hosts.
"
Class {
	#name : 'WhatwgHostTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'tests' }
WhatwgHostTest >> assert: aString givesHost: expected opaqueHost: expectedOpaque [
	"A nil says that the host parser refuses aString. An opaque host is the one of a scheme that is not special."

	{
		(false -> expected).
		(true -> expectedOpaque) } do: [ :each |
			| host |
			host := WhatwgHostParser new parse: (self unicode: aString) isOpaque: each key.
			self assert: (host ifNotNil: [ host serialized ]) equals: each value ]
]

{ #category : 'tests' }
WhatwgHostTest >> testDomain [

	| host |
	host := WhatwgHost fromString: (self unicode: 'WWW.fa\u00DF.example').
	self assert: host isDomain.
	self assert: host serialized equals: 'www.xn--fa-hia.example'.
	self assert: host unicode equals: (self unicode: 'www.fa\u00DF.example').
	self assert: host labels asArray equals: #( 'www' 'xn--fa-hia' 'example' ).
	self assert: host isStrictlyValid.
	self deny: (WhatwgHost fromString: 'a_b.example') isStrictlyValid
]

{ #category : 'tests' }
WhatwgHostTest >> testDomainsThatLookLikeIPv4 [
	"Standard, ends in a number checker: only the last label decides."

	#( '1.2.0xg' '1.2.3.4..' '1.2.3.a' '1.2.-3' ) do: [ :each |
			self assert: (WhatwgHost fromString: each) isDomain.
			self assert: (WhatwgHost fromString: each) serialized equals: each ]
]

{ #category : 'tests' }
WhatwgHostTest >> testEmptyHost [

	self assert: (WhatwgUrl fromString: 'file:///a') parsedHost isEmpty.
	self assert: (WhatwgHost parse: '') isNil
]

{ #category : 'tests' }
WhatwgHostTest >> testEquality [

	self assert: (WhatwgHost fromString: '0x7f.1') equals: (WhatwgHost fromString: '127.0.0.1').
	self assert: (WhatwgHost fromString: '0x7f.1') hash equals: (WhatwgHost fromString: '127.0.0.1') hash.
	self assert: (WhatwgHost fromString: 'A.b') equals: (WhatwgHost fromString: 'a.B').
	self assert: (WhatwgHost fromString: '[::1]') equals: (WhatwgHost fromString: '[0::1]').
	self deny: (WhatwgHost fromString: 'a.b') equals: (WhatwgHost fromString: 'a.c').
	self deny: (WhatwgHost fromString: '[::1]') equals: (WhatwgHost fromString: '0.0.0.1')
]

{ #category : 'tests' }
WhatwgHostTest >> testExamplesOfTheStandard [
	"Standard, 3.6 Host serializing and 3.5 Host parsing, the table of examples."

	self assert: 'EXAMPLE.COM' givesHost: 'example.com' opaqueHost: 'EXAMPLE.COM'.
	self assert: 'example%2Ecom' givesHost: 'example.com' opaqueHost: 'example%2Ecom'.
	self assert: 'fa\u00DF.example' givesHost: 'xn--fa-hia.example' opaqueHost: 'fa%C3%9F.example'.
	self assert: '0' givesHost: '0.0.0.0' opaqueHost: '0'.
	self assert: '%30' givesHost: '0.0.0.0' opaqueHost: '%30'.
	self assert: '0x' givesHost: '0.0.0.0' opaqueHost: '0x'.
	self assert: '0xffffffff' givesHost: '255.255.255.255' opaqueHost: '0xffffffff'.
	self assert: '[0:0::1]' givesHost: '[::1]' opaqueHost: '[::1]'.
	self assert: '[0:0::1%5D' givesHost: nil opaqueHost: nil.
	self assert: '[0:0::%31]' givesHost: nil opaqueHost: nil.
	self assert: '09' givesHost: nil opaqueHost: '09'.
	self assert: 'example.255' givesHost: nil opaqueHost: 'example.255'.
	self assert: 'example^example' givesHost: nil opaqueHost: nil
]

{ #category : 'tests' }
WhatwgHostTest >> testIPv4Parts [

	| host |
	host := WhatwgHost fromString: '192.168.1.2'.
	self assert: host isIPv4Address.
	self assert: host value equals: 16rC0A80102.
	self assert: host bytes asArray equals: #( 192 168 1 2 ).
	self deny: host isIPv6Address.
	self deny: host isDomain
]

{ #category : 'tests' }
WhatwgHostTest >> testIPv4Refusals [

	#( '1.2.3.4.5' '256.1.1.1' '1.2.3.256' '1.2.65536' '1.16777216' '4294967296' '1..2' '08' 'a.1' 'a.0x' ) do: [ :each |
		self assert: (WhatwgHost parse: each) isNil ]
]

{ #category : 'tests' }
WhatwgHostTest >> testIPv4Spellings [

	#( '127.0.0.1' '127.1' '127.0.1' '2130706433' '0x7f000001' '0X7F.0x1' '0177.0.0.01' '017700000001' '127.0.0.1.' '0x7f.1' '%31%32%37.1'
	   '\uFF11\uFF12\uFF17.1' ) do: [ :each |
		self assert: (WhatwgHost fromString: (self unicode: each)) serialized equals: '127.0.0.1' ]
]

{ #category : 'tests' }
WhatwgHostTest >> testIPv6Parts [

	| host |
	host := WhatwgHost fromString: '[2001:db8::1]'.
	self assert: host isIPv6Address.
	self assert: host pieces asArray equals: { 16r2001. 16rDB8. 0. 0. 0. 0. 0. 1 }
]

{ #category : 'tests' }
WhatwgHostTest >> testIPv6Writing [
	"Standard, IPv6 serializer: the first of the longest runs of zeros, of two pieces or more, is written as ::."

	{
		('::' -> '::').
		('::1' -> '::1').
		('1::' -> '1::').
		('1:0:0:2:0:0:0:3' -> '1:0:0:2::3').
		('1:0:0:2:3:0:0:4' -> '1::2:3:0:0:4').
		('1:0:2:3:4:5:6:7' -> '1:0:2:3:4:5:6:7').
		('0:1:2:3:4:5:6:7' -> '0:1:2:3:4:5:6:7').
		('ABCD:EF01:0002::' -> 'abcd:ef01:2::').
		('::127.0.0.1' -> '::7f00:1').
		('::ffff:1.2.3.4' -> '::ffff:102:304') } do: [ :each |
		self assert: (WhatwgHost fromString: '[' , each key , ']') serialized equals: '[' , each value , ']' ]
]

{ #category : 'tests' }
WhatwgHostTest >> testOpaqueHost [

	| host |
	host := (WhatwgUrl fromString: 'git://EXAMPLE%2Ecom/') parsedHost.
	self assert: host isOpaque.
	self deny: host isDomain.
	self assert: host serialized equals: 'EXAMPLE%2Ecom'
]

{ #category : 'tests' }
WhatwgHostTest >> testRefusal [

	self should: [ WhatwgHost fromString: 'a b' ] raise: WhatwgUrlParseError.
	self assert: (WhatwgHost fromString: 'a b' ifError: [ :error | error name ]) equals: #'domain-to-ASCII'
]
