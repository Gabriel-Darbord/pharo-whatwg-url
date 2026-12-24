"
I am the files about the class URL that have their own cases: url-setters-stripping, url-setters-lone-surrogates, url-statics-canparse, url-statics-parse and url-tojson.
"
Class {
	#name : 'WhatwgWptUrlScriptTest',
	#superclass : 'WhatwgWptScriptTest',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> assertProtocol: anArray scheme: scheme changes: aBoolean [
	"anArray has the characters before and after the new scheme."

	| url other expected |
	other := scheme = 'https'
		         ifTrue: [ 'http' ]
		         ifFalse: [ 'wpt--' ].
	expected := aBoolean
		            ifTrue: [ other ]
		            ifFalse: [ scheme ].
	url := self url: (self hrefWith: scheme and: nil as: nil).
	url protocol: anArray first , other , anArray second.
	self assert: url protocol equals: expected , ':'.
	self assert: url href equals: (self hrefWith: expected and: nil as: nil)
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> assertSetting: aPart to: aString scheme: scheme gives: value inHref: part as: written [

	| url |
	url := self url: (self hrefWith: scheme and: nil as: nil).
	self set: aPart of: url to: aString.
	self assert: (self part: aPart of: url) equals: value.
	self assert: url href equals: (self hrefWith: scheme and: part as: written)
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> hostAfter: character scheme: scheme encoded: encoded [
	"A host cannot have U+0000. The host of a special scheme cannot have U+001F either, and another host has it encoded."

	character asInteger = 0 ifTrue: [ ^ 'host' ].
	(self isStripped: character) ifTrue: [ ^ 'test' ].
	^ scheme = 'https'
		  ifTrue: [ 'host' ]
		  ifFalse: [ encoded ]
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> hrefWith: scheme and: aPart as: aString [
	"The function urlString of the file: an address that has aString in the place of aPart."

	| parts |
	parts := Dictionary newFromPairs:
		         #( 'username' 'username' 'password' 'password' 'host' 'host' 'port' '8000' 'pathname' 'path' 'search' 'query' 'hash'
		            'fragment' ).
	aPart ifNotNil: [ parts at: aPart put: aString ].
	^ String streamContents: [ :out |
			  out
				  nextPutAll: scheme;
				  nextPutAll: '://'.
			  #( 'username' ':' 'password' '@' 'host' ':' 'port' '/' 'pathname' '?' 'search' '#' 'hash' ) do: [ :each |
				  out nextPutAll: (parts at: each ifAbsent: [ each ]) ] ]
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> isStripped: aCharacter [

	^ #( 9 10 13 ) includes: aCharacter asInteger
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> placesOf: aCharacter do: aBlock [
	"The words leading, middle and trailing of the titles. Evaluate aBlock with the text that has aCharacter, and the same text with aCharacter percent-encoded."

	| encoded |
	encoded := '%' , (aCharacter asInteger printStringBase: 16 length: 2 padded: true).
	#( #( '' 'test' ) #( 'te' 'st' ) #( 'test' '' ) ) do: [ :each |
		aBlock value: each first , aCharacter asString , each second value: each first , encoded , each second ]
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> strippingCasesDo: aBlock [
	"The schemes and the five control characters of the file."

	#( 'https' 'wpt++' ) do: [ :scheme |
		#( 0 9 10 13 31 ) do: [ :codePoint | aBlock value: scheme value: (Character value: codePoint) ] ]
]

{ #category : 'tests' }
WhatwgWptUrlScriptTest >> testCanParse [
	"undefined is the string undefined when it is the address, and no base when it is the base."

	<wpt: 'url-statics-canparse.any.js' title: 'URL.canParse(${url}, ${base})'>
	#( #( 'undefined' nil false ) #( 'aaa:b' nil true ) #( 'undefined' 'aaa:b' false ) #( 'undefined' 'https://test:test/'
	      false ) #( 'aaa:/b' nil true ) #( 'undefined' 'aaa:/b' true ) #( 'https://test:test' nil false )
	   #( 'a' 'https://b/' true ) ) do: [ :each | self assert: (WhatwgUrl canParse: each first base: each second) equals: each third ]
]

{ #category : 'tests' }
WhatwgWptUrlScriptTest >> testParse [

	<wpt: 'url-statics-parse.any.js' title: 'URL.parse(${url}, ${base})'>
	#( #( 'undefined' nil nil ) #( 'aaa:b' nil 'aaa:b' ) #( 'undefined' 'aaa:b' nil ) #( 'aaa:/b' nil 'aaa:/b' )
	   #( 'undefined' 'aaa:/b' 'aaa:/undefined' ) #( 'https://test:test' nil nil ) #( 'a' 'https://b/' 'https://b/a' ) ) do: [ :each |
		self assert: ((WhatwgUrl parse: each first base: each second) ifNotNil: [ :url | url href ]) equals: each third ]
]

{ #category : 'tests' }
WhatwgWptUrlScriptTest >> testParseGivesAUniqueObject [

	<wpt: 'url-statics-parse.any.js' title: 'URL.parse() should return a unique object'>
	self deny: (WhatwgUrl parse: 'https://example/') identicalTo: (WhatwgUrl parse: 'https://example/')
]

{ #category : 'tests' }
WhatwgWptUrlScriptTest >> testSettersWithLoneSurrogates [

	<wpt: 'url-setters-lone-surrogates.any.js' title: 'Setting ${property} to a value with lone surrogates'>
	#( #( 'pathname' '\uDC01\uD802a' 'http://example.net/%EF%BF%BD%EF%BF%BDa' '/%EF%BF%BD%EF%BF%BDa' )
	   #( 'search' '\uDC01\uD802a' 'http://example.net/?%EF%BF%BD%EF%BF%BDa' '?%EF%BF%BD%EF%BF%BDa' )
	   #( 'hash' '\uDC01\uD802a' 'http://example.net/#%EF%BF%BD%EF%BF%BDa' '#%EF%BF%BD%EF%BF%BDa' )
	   #( 'host' 'exa\uDC01\uD802mple.com' 'http://example.net/' 'example.net' )
	   #( 'hostname' 'exa\uDC01\uD802mple.com' 'http://example.net/' 'example.net' ) ) do: [ :each |
			| url |
			url := self url: 'http://example.net/'.
			self set: each first of: url to: (self utf16: each second).
			self assert: url href equals: each third.
			self assert: (self part: each first of: url) equals: each fourth ]
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> testSettingCredentials [
	"These do no stripping."

	<wpt: 'url-setters-stripping.any.js' title: 'Setting ${property} with ${type} ${cpReference} (${scheme}:)'>
	self strippingCasesDo: [ :scheme :character |
			#( 'username' 'password' ) do: [ :part |
					self placesOf: character do: [ :input :encoded |
							self
								assertSetting: part
								to: input
								scheme: scheme
								gives: encoded
								inHref: part
								as: encoded ] ] ]
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> testSettingHost [

	<wpt: 'url-setters-stripping.any.js' title: 'Setting host with ${type} ${cpReference} (${scheme}:)'>
	self strippingCasesDo: [ :scheme :character |
			self placesOf: character do: [ :input :encoded |
					| expected |
					expected := self hostAfter: character scheme: scheme encoded: encoded.
					self
						assertSetting: 'host'
						to: input
						scheme: scheme
						gives: expected , ':8000'
						inHref: 'host'
						as: expected ] ]
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> testSettingHostname [

	<wpt: 'url-setters-stripping.any.js' title: 'Setting hostname with ${type} ${cpReference} (${scheme}:)'>
	self strippingCasesDo: [ :scheme :character |
			self placesOf: character do: [ :input :encoded |
					| expected |
					expected := self hostAfter: character scheme: scheme encoded: encoded.
					self
						assertSetting: 'hostname'
						to: input
						scheme: scheme
						gives: expected
						inHref: 'host'
						as: expected ] ]
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> testSettingPathQueryAndFragment [

	<wpt: 'url-setters-stripping.any.js' title: 'Setting ${property} with ${type} ${cpReference} (${scheme}:)'>
	self strippingCasesDo: [ :scheme :character |
			#( #( 'pathname' '/' ) #( 'search' '?' ) #( 'hash' '#' ) ) do: [ :each |
					self placesOf: character do: [ :input :encoded |
							| expected |
							expected := (self isStripped: character)
								            ifTrue: [ 'test' ]
								            ifFalse: [ encoded ].
							self
								assertSetting: each first
								to: input
								scheme: scheme
								gives: each second , expected
								inHref: each first
								as: expected ] ] ]
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> testSettingPortWithLeading [

	<wpt: 'url-setters-stripping.any.js' title: 'Setting port with leading ${cpReference} (${scheme}:)'>
	self strippingCasesDo: [ :scheme :character |
			| expected |
			expected := (self isStripped: character)
				            ifTrue: [ '9000' ]
				            ifFalse: [ '8000' ].
			self
				assertSetting: 'port'
				to: character asString , '9000'
				scheme: scheme
				gives: expected
				inHref: 'port'
				as: expected ]
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> testSettingPortWithMiddle [

	<wpt: 'url-setters-stripping.any.js' title: 'Setting port with middle ${cpReference} (${scheme}:)'>
	self strippingCasesDo: [ :scheme :character |
			| expected |
			expected := (self isStripped: character)
				            ifTrue: [ '9000' ]
				            ifFalse: [ '90' ].
			self
				assertSetting: 'port'
				to: '90' , character asString , '00'
				scheme: scheme
				gives: expected
				inHref: 'port'
				as: expected ]
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> testSettingPortWithTrailing [

	<wpt: 'url-setters-stripping.any.js' title: 'Setting port with trailing ${cpReference} (${scheme}:)'>
	self strippingCasesDo: [ :scheme :character |
			self
				assertSetting: 'port'
				to: '9000' , character asString
				scheme: scheme
				gives: '9000'
				inHref: 'port'
				as: '9000' ]
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> testSettingProtocolWithLeading [

	<wpt: 'url-setters-stripping.any.js' title: 'Setting protocol with leading ${cpReference} (${scheme}:)'>
	self strippingCasesDo: [ :scheme :character |
			self
				assertProtocol: {
						character asString.
						'' }
				scheme: scheme
				changes: (self isStripped: character) ]
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> testSettingProtocolWithTrailing [

	<wpt: 'url-setters-stripping.any.js' title: 'Setting protocol with ${cpReference} before inserted colon (${scheme}:)'>
	self strippingCasesDo: [ :scheme :character |
			self
				assertProtocol: {
						''.
						character asString }
				scheme: scheme
				changes: (self isStripped: character) ]
]

{ #category : 'tests - stripping' }
WhatwgWptUrlScriptTest >> testSettingSearchUpdatesSearchParams [

	<wpt: 'url-setters-stripping.any.js' title:
	'Setting search with ${type} ${cpReference} updates ${searchParamsFirst ? "previously obtained " : ""}searchParams (${scheme}:)'>
	self strippingCasesDo: [ :scheme :character |
			self placesOf: character do: [ :input :encoded |
					#( true false ) do: [ :first |
							| url |
							url := self url: (self hrefWith: scheme and: nil as: nil).
							first ifTrue: [ url searchParams ].
							url search: input.
							self assert: url searchParams associations equals: { (((self isStripped: character)
									  ifTrue: [ 'test' ]
									  ifFalse: [ input ]) -> '') } ] ] ]
]

{ #category : 'tests' }
WhatwgWptUrlScriptTest >> testToJson [
	"toJSON() answers the text of the address. A writer of JSON that finds none takes #asString."

	<wpt: 'url-tojson.any.js' title: ''>
	self assert: (STONJSON toString: (self url: 'https://example.com/') asString) equals: '"https://example.com/"'
]
