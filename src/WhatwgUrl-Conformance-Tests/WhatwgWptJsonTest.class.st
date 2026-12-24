"
I run the cases that web-platform-tests has in JSON files, in data/wpt/url/resources/. Each of my tests does what the JavaScript file does that reads the same JSON file.
"
Class {
	#name : 'WhatwgWptJsonTest',
	#superclass : 'WhatwgConformanceTest',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'private' }
WhatwgWptJsonTest >> casesIn: aFileName [

	^ WhatwgTestData json: 'wpt/url/resources/' , aFileName
]

{ #category : 'private' }
WhatwgWptJsonTest >> domain: input gives: output [
	"What toascii.window.js and IdnaTestV2.any.js do. They cannot do it for an empty name, because https:///x is https://x/ for the parser: that one goes to the algorithm itself."

	| url |
	input ifEmpty: [ ^ (WhatwgIdna lenient toAscii: input) domain = output ].
	url := WhatwgUrl parse: 'https://' , input , '/x'.
	output ifNil: [ ^ url isNil ].
	^ url isNotNil and: [
		  url host = output and: [ url hostname = output and: [ url pathname = '/x' and: [ url href = ('https://' , output , '/x') ] ] ] ]
]

{ #category : 'private' }
WhatwgWptJsonTest >> parses: aCase [
	"What url-constructor.any.js and url-origin.any.js do. The text of the address must also give the same address again."

	| url |
	url := WhatwgUrl parse: (aCase at: 'input') base: (aCase at: 'base').
	(aCase includesKey: 'failure') ifTrue: [ ^ url isNil ].
	^ url isNotNil and: [ (self url: url hasParts: (self partsIn: aCase)) and: [ (WhatwgUrl parse: url href) = url ] ]
]

{ #category : 'private' }
WhatwgWptJsonTest >> partsIn: aCase [

	^ aCase copy
		  removeKey: 'input';
		  removeKey: 'base';
		  removeKey: 'comment' ifAbsent: [ ];
		  yourself
]

{ #category : 'private' }
WhatwgWptJsonTest >> setter: aName of: aCase [
	"What url-setters.any.js does."

	| url |
	url := WhatwgUrl fromString: (aCase at: 'href').
	self set: aName of: url to: (aCase at: 'new_value').
	^ self url: url hasParts: (aCase at: 'expected')
]

{ #category : 'private' }
WhatwgWptJsonTest >> setter: aName ofHost: aCase [
	"What toascii.window.js does with the setters host and hostname."

	| url |
	url := WhatwgUrl fromString: 'https://x/x'.
	self set: aName of: url to: (aCase at: 'input').
	^ (self part: aName of: url) = ((aCase at: 'output') ifNil: [ 'x' ])
]

{ #category : 'tests' }
WhatwgWptJsonTest >> testIdnaTestV2 [

	self
		assertCases: (WhatwgTestData jsonWithSurrogates: 'wpt/url/resources/IdnaTestV2.json')
		count: 2676
		satisfy: [ :case | self domain: (case at: 'input') gives: (case at: 'output') ]
]

{ #category : 'tests' }
WhatwgWptJsonTest >> testIdnaTestV2Removed [

	self
		assertCases: (self casesIn: 'IdnaTestV2-removed.json')
		count: 20
		satisfy: [ :case | self domain: (case at: 'input') gives: (case at: 'output') ]
]

{ #category : 'tests' }
WhatwgWptJsonTest >> testPercentEncoding [
	"The query is in the encoding of the page, and the fragment is always in UTF-8."

	self assertCases: (self casesIn: 'percent-encoding.json') count: 8 satisfy: [ :case |
			(case at: 'output') associations allSatisfy: [ :each |
					| input url |
					input := case at: 'input'.
					url := WhatwgUrl
						       fromString: 'https://doesnotmatter.invalid/?' , input , '#' , input
						       base: nil
						       encoding: (WhatwgEncoding named: each key)
						       ifError: [ nil ].
					url search = ('?' , each value) and: [ url hashPart = ('#' , ((case at: 'output') at: 'utf-8')) ] ] ]
]

{ #category : 'tests' }
WhatwgWptJsonTest >> testSetters [

	| suites |
	suites := STONJSON fromString: (WhatwgTestData contentsOf: 'wpt/url/resources/setters_tests.json').
	suites removeKey: 'comment'.
	self assert: (suites sum: [ :each | each size ]) equals: 284.
	suites keysAndValuesDo: [ :name :cases |
		self assertCases: cases count: cases size satisfy: [ :case | self setter: name of: case ] ]
]

{ #category : 'tests' }
WhatwgWptJsonTest >> testToAscii [

	self
		assertCases: (self casesIn: 'toascii.json')
		count: 87
		satisfy: [ :case | self domain: (case at: 'input') gives: (case at: 'output') ]
]

{ #category : 'tests' }
WhatwgWptJsonTest >> testToAsciiWithSetters [

	#( 'host' 'hostname' ) do: [ :name |
		self assertCases: (self casesIn: 'toascii.json') count: 87 satisfy: [ :case | self setter: name ofHost: case ] ]
]

{ #category : 'tests' }
WhatwgWptJsonTest >> testUrls [

	self assertCases: (self casesIn: 'urltestdata.json') count: 987 satisfy: [ :case | self parses: case ]
]

{ #category : 'tests' }
WhatwgWptJsonTest >> testUrlsRefused [
	"So many of the cases of testUrls are refusals."

	self assert: ((self casesIn: 'urltestdata.json') count: [ :case | case includesKey: 'failure' ]) equals: 305
]

{ #category : 'tests' }
WhatwgWptJsonTest >> testUrlsRelativeToOtherBases [
	"The key relativeTo, as README.md explains it. An input such as http:@/www is relative to a base with the same scheme only, so there are two bases."

	| cases |
	cases := (self casesIn: 'urltestdata.json') select: [ :case | case includesKey: 'relativeTo' ].
	self assertCases: cases count: 18 satisfy: [ :case |
			(#( 'http://example.org/' 'https://example.org/' ) anySatisfy: [ :base | WhatwgUrl canParse: (case at: 'input') base: base ])
				and: [ (WhatwgUrl canParse: (case at: 'input') base: 'mailto:a@b') = ((case at: 'relativeTo') = 'any-base') ] ]
]

{ #category : 'tests' }
WhatwgWptJsonTest >> testUrlsWithSurrogates [
	"The cases for JavaScript, whose strings can have a surrogate alone. A Pharo string can have one too."

	self
		assertCases: (WhatwgTestData jsonWithSurrogates: 'wpt/url/resources/urltestdata-javascript-only.json')
		count: 3
		satisfy: [ :case | self parses: case ]
]
