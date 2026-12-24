"
I am a set of places where the class URLPattern of Node 26 does not do what the URL Pattern Standard says. I do there what Node does, so that WhatwgNodePatternComparison can tell which of them give an answer of Node.

```
(WhatwgNodeDeviations names: #( #ipv4Host )) hostname: '1' >>> '1'
```
```
(WhatwgNodeDeviations names: #()) hostname: '1' >>> '0.0.0.1'
```

I am for the comparison only: WhatwgUrlPattern follows the standard. The page docs/tests.md of the repository has an example and the step of the standard for each name.
"
Class {
	#name : 'WhatwgNodeDeviations',
	#superclass : 'Object',
	#instVars : [
		'names'
	],
	#category : 'WhatwgUrl-Tools',
	#package : 'WhatwgUrl-Tools'
}

{ #category : 'instance creation' }
WhatwgNodeDeviations class >> all [

	^ self names: self allNames
]

{ #category : 'accessing' }
WhatwgNodeDeviations class >> allNames [
	"In the order of the page docs/tests.md, which gives the step of the standard for each of them."

	^ #( #openBrace #tabInProtocol #fileScheme #portOfFile #ipv4Host #portWithZero #portOfTabs #pathAsAddress #opaquePathAsAddress
	     #secondMark #quoteInSearch #prefixInBraces #hashOfBase #missingBase #opaqueBase #asciiDomain )
]

{ #category : 'instance creation' }
WhatwgNodeDeviations class >> names: someSymbols [

	^ self new
		  names: someSymbols;
		  yourself
]

{ #category : 'addresses' }
WhatwgNodeDeviations >> componentsOf: aString base: aBaseOrNil [
	"Answer the components of an address, or nil when it is not valid."

	| base |
	base := aBaseOrNil ifNotNil: [ :text | (self parse: text base: nil) ifNil: [ ^ nil ] ].
	(self parse: aString base: base) ifNotNil: [ :url | ^ WhatwgPatternInit componentsOf: url ].
	base ifNil: [ ^ self componentsWithoutBaseOf: aString ].
	^ ((self includes: #opaqueBase) and: [ base hasOpaquePath and: [ aString includes: $# ] ]) ifTrue: [
		  self componentsOf: aString opaqueBase: base ]
]

{ #category : 'addresses' }
WhatwgNodeDeviations >> componentsOf: aString opaqueBase: aBaseUrl [
	"Node takes an address with a # as if the base had a path with segments. The first segment stays."

	| text path slash first url |
	text := aString trimBoth.
	path := aBaseUrl pathname.
	slash := path indexOf: $/ ifAbsent: [ path size + 1 ].
	first := path copyFrom: 1 to: slash - 1.
	url := WhatwgUrl parse: text base: (WhatwgUrl fromString: aBaseUrl scheme , ':/' , (path allButFirst: (slash min: path size))).
	url ifNil: [ ^ nil ].
	(text beginsWith: '/') ifTrue: [ ^ WhatwgPatternInit componentsOf: url ].
	^ (WhatwgPatternInit componentsOf: url)
		  at: 6 put: ((text beginsWith: '?')
				   ifTrue: [ path ]
				   ifFalse: [ first , url pathname ]);
		  yourself
]

{ #category : 'addresses' }
WhatwgNodeDeviations >> componentsWithoutBaseOf: aString [
	"Node takes an address without a scheme, as beside a base that has nothing."

	(self includes: #missingBase) ifFalse: [ ^ nil ].
	^ (self parse: aString base: (WhatwgUrl fromString: 'none://')) ifNotNil: [ :url |
			  (WhatwgPatternInit componentsOf: url)
				  at: 1 put: '';
				  yourself ]
]

{ #category : 'texts' }
WhatwgNodeDeviations >> hash: aString [

	^ WhatwgPatternCanonicalizer hash: (self withoutMark: '#' of: aString)
]

{ #category : 'texts' }
WhatwgNodeDeviations >> hostname: aString [
	"The parser of hosts makes an IPv4 address of a host that ends with a number. Node keeps a text of these characters as it is."

	| hostname |
	((self includes: #ipv4Host) and: [ aString allSatisfy: [ :each | '-.0123456789abcdefghijklmnopqrstuvwxyz' includes: each ] ])
		ifTrue: [ ^ aString ].
	hostname := (WhatwgPatternCanonicalizer hostname: aString) ifNil: [ ^ nil ].
	^ (hostname isEmpty or: [ (self parse: 'https://' , hostname base: nil) isNotNil ]) ifTrue: [ hostname ]
]

{ #category : 'testing' }
WhatwgNodeDeviations >> includes: aSymbol [

	^ names includes: aSymbol
]

{ #category : 'testing' }
WhatwgNodeDeviations >> matchesSpecialScheme: aComponent [

	(self includes: #fileScheme) ifFalse: [ ^ aComponent matchesSpecialScheme ].
	^ (WhatwgUrl specialSchemes copyWithout: 'file') anySatisfy: [ :each | aComponent matches: each ]
]

{ #category : 'accessing' }
WhatwgNodeDeviations >> names [

	^ names
]

{ #category : 'initialization' }
WhatwgNodeDeviations >> names: someSymbols [

	names := someSymbols
]

{ #category : 'texts' }
WhatwgNodeDeviations >> opaquePathname: aString [

	((self includes: #opaquePathAsAddress) not or: [ aString isEmpty ]) ifTrue: [
		^ WhatwgPatternCanonicalizer opaquePathname: aString ].
	^ (WhatwgUrl parse: 'fake:' , aString) ifNotNil: [ :url | url pathname ]
]

{ #category : 'addresses' }
WhatwgNodeDeviations >> parse: aString base: aBaseUrlOrNil [
	"Node refuses a domain in ASCII whose Punycode is wrong."

	| url |
	url := (WhatwgUrl parse: aString base: aBaseUrlOrNil) ifNil: [ ^ nil ].
	^ (self refusesDomainOf: url) ifFalse: [ url ]
]

{ #category : 'texts' }
WhatwgNodeDeviations >> pathname: aString [

	| isRooted path |
	((self includes: #pathAsAddress) not or: [ aString isEmpty ]) ifTrue: [ ^ WhatwgPatternCanonicalizer pathname: aString ].
	isRooted := aString first = $/.
	path := (WhatwgUrl parse: (isRooted
			          ifTrue: [ 'fake://fake-url' ]
			          ifFalse: [ 'fake://fake-url/-' ]) , aString) pathname.
	isRooted ifTrue: [ ^ path ].
	^ path size >= 2 ifTrue: [ path allButFirst: 2 ]
]

{ #category : 'texts' }
WhatwgNodeDeviations >> port: aString [

	| text |
	text := self withoutTabs: aString.
	((self includes: #portWithZero) and: [ text size > 1 and: [ text first = $0 and: [ text second isDigit ] ] ]) ifTrue: [ ^ nil ].
	^ self port: aString scheme: ''
]

{ #category : 'texts' }
WhatwgNodeDeviations >> port: aString scheme: aScheme [
	"Node takes a port of tabs only for an empty one."

	((self includes: #portOfTabs) and: [ (self withoutTabs: aString) isEmpty ]) ifTrue: [ ^ '' ].
	^ WhatwgPatternCanonicalizer port: aString scheme: aScheme
]

{ #category : 'texts' }
WhatwgNodeDeviations >> protocol: aString [
	"The parser of addresses removes a tab from a scheme, and spaces from its beginning. Node wants the characters of a scheme only."

	((self includes: #tabInProtocol) and: [
		 aString anySatisfy: [ :each | (each asciiValue < 128 and: [ each isAlphaNumeric or: [ '+-.' includes: each ] ]) not ] ])
		ifTrue: [ ^ nil ].
	^ WhatwgPatternCanonicalizer protocol: aString
]

{ #category : 'testing' }
WhatwgNodeDeviations >> refusesDomainOf: aUrl [

	^ (self includes: #asciiDomain) and: [
		  aUrl parsedHost isNotNil and: [ aUrl parsedHost isDomain and: [ (WhatwgIdna lenient toAscii: aUrl hostname) hasErrors ] ] ]
]

{ #category : 'texts' }
WhatwgNodeDeviations >> search: aString [

	| text |
	text := self withoutMark: '?' of: aString.
	(self includes: #quoteInSearch) ifFalse: [ ^ WhatwgPatternCanonicalizer search: text ].
	^ WhatwgPercentEncodeSet query encode: (self withoutTabs: text)
]

{ #category : 'accessing' }
WhatwgNodeDeviations >> without: aSymbol [

	^ self class names: (names copyWithout: aSymbol)
]

{ #category : 'private' }
WhatwgNodeDeviations >> withoutMark: aMark of: aString [

	^ (self includes: #secondMark)
		  ifTrue: [ aString withoutPrefix: aMark ]
		  ifFalse: [ aString ]
]

{ #category : 'private' }
WhatwgNodeDeviations >> withoutTabs: aString [

	^ aString reject: [ :each | each = Character tab or: [ each = Character cr or: [ each = Character lf ] ] ]
]
