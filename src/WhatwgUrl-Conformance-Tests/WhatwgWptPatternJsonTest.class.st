"
I run every record of urlpatterntestdata.json, the test data of web-platform-tests for URL patterns, as urlpatterntests.js does in a browser.

A record can leave out what its author found obvious: the pattern strings that follow from the arguments, and the components of a match that are empty. The script computes them, and so do I. `#expected:in:` and `#expectedMatchOf:in:` are these rules.
"
Class {
	#name : 'WhatwgWptPatternJsonTest',
	#superclass : 'WhatwgConformanceTest',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'private' }
WhatwgWptPatternJsonTest >> baseOf: aRecord [

	| arguments base |
	arguments := aRecord at: 'pattern'.
	arguments ifEmpty: [ ^ nil ].
	base := arguments first isDictionary ifTrue: [ arguments first at: 'baseURL' ifAbsent: [ nil ] ].
	(base isNil and: [ arguments size > 1 and: [ arguments second isString ] ]) ifTrue: [ base := arguments second ].
	^ base ifNotNil: [ WhatwgUrl fromString: base ]
]

{ #category : 'private' }
WhatwgWptPatternJsonTest >> expected: aName in: aRecord [
	"The pattern string of a component, when the record does not have it."

	| input base earlier |
	(aRecord at: 'expected_obj' ifAbsent: [ Dictionary new ]) at: aName asString ifPresent: [ :expected | ^ expected ].
	(self isEmpty: aName in: aRecord) ifTrue: [ ^ '' ].
	input := (aRecord at: 'pattern') at: 1 ifAbsent: [ Dictionary new ].
	base := self baseOf: aRecord.
	earlier := Dictionary newFromPairs: {
			           #hostname. #( 'protocol' ).
			           #port. #( 'protocol' 'hostname' ).
			           #pathname. #( 'protocol' 'hostname' 'port' ).
			           #search. #( 'protocol' 'hostname' 'port' 'pathname' ).
			           #hash. #( 'protocol' 'hostname' 'port' 'pathname' 'search' ) }.
	input isDictionary ifTrue: [
		(input at: aName asString ifAbsent: [ '' ]) ifNotEmpty: [ :value | ^ value ].
		((earlier at: aName ifAbsent: [ #(  ) ]) anySatisfy: [ :each | input includesKey: each ]) ifTrue: [ ^ '*' ] ].
	(base isNil or: [ #( #username #password ) includes: aName ]) ifTrue: [ ^ '*' ].
	^ (WhatwgPatternInit componentsOf: base) at: (WhatwgUrlPattern componentNames indexOf: aName)
]

{ #category : 'private' }
WhatwgWptPatternJsonTest >> failsToMatch: aPattern with: inputs [
	"The base is refused after a dictionary."

	^ #( #test:base: #exec:base: ) allSatisfy: [ :each |
		  [
		  aPattern perform: each with: inputs first with: inputs second.
		  false ]
			  on: WhatwgUrlPatternError
			  do: [ true ] ]
]

{ #category : 'private' }
WhatwgWptPatternJsonTest >> is: aComponentMatch asExpectedIn: aRecord [
	"A component without an expectation matched an empty string: with the star that is there by default, unless the record says that the pattern is empty too."

	| expected |
	expected := (aRecord at: 'expected_match') at: aComponentMatch name asString ifAbsent: [
		            Dictionary newFromPairs: {
				            'input'. ''.
				            'groups'. ((self isEmpty: aComponentMatch name in: aRecord)
					             ifTrue: [ Dictionary new ]
					             ifFalse: [ Dictionary newFromPairs: #( '0' '' ) ]) } ].
	^ aComponentMatch input = (expected at: 'input') and: [
		  aComponentMatch groups associations asSet = (expected at: 'groups') associations asSet ]
]

{ #category : 'private' }
WhatwgWptPatternJsonTest >> isEmpty: aName in: aRecord [

	^ (aRecord at: 'exactly_empty_components' ifAbsent: [ #(  ) ]) includes: aName asString
]

{ #category : 'private' }
WhatwgWptPatternJsonTest >> matches: aPattern with: inputs as: aRecord [

	| expected match address base |
	expected := aRecord at: 'expected_match' ifAbsent: [ nil ].
	address := inputs at: 1 ifAbsent: [ Dictionary new ].
	base := inputs at: 2 ifAbsent: [ nil ].
	(aPattern test: address base: base) = expected isNotNil ifFalse: [ ^ false ].
	match := aPattern exec: address base: base.
	expected ifNil: [ ^ match isNil ].
	inputs ifNotEmpty: [
		match inputs asArray = (expected at: 'inputs' ifAbsent: [ inputs ]) asArray ifFalse: [ ^ false ] ].
	^ match components allSatisfy: [ :each | self is: each asExpectedIn: aRecord ]
]

{ #category : 'private' }
WhatwgWptPatternJsonTest >> passes: aRecord [
	"runTests(), for one entry."

	| pattern inputs |
	pattern := [ self patternFrom: (aRecord at: 'pattern') ]
		           on: WhatwgUrlPatternError
		           do: [ :error | ^ (aRecord at: 'expected_obj' ifAbsent: [ nil ]) = 'error' ].
	(aRecord at: 'expected_obj' ifAbsent: [ nil ]) = 'error' ifTrue: [ ^ false ].
	(WhatwgUrlPattern componentNames allSatisfy: [ :each |
		 (pattern componentAt: each) pattern = (self expected: each in: aRecord) ]) ifFalse: [ ^ false ].
	inputs := aRecord at: 'inputs' ifAbsent: [ #(  ) ].
	(aRecord at: 'expected_match' ifAbsent: [ nil ]) = 'error' ifTrue: [ ^ self failsToMatch: pattern with: inputs ].
	^ self matches: pattern with: inputs as: aRecord
]

{ #category : 'private' }
WhatwgWptPatternJsonTest >> patternFrom: arguments [
	"The arguments of the constructor in JavaScript are a string or a dictionary, then a base, then options. The base can be left out."

	| options |
	arguments ifEmpty: [ ^ WhatwgUrlPattern from: Dictionary new ].
	arguments size = 1 ifTrue: [ ^ WhatwgUrlPattern from: arguments first ].
	(arguments size = 2 and: [ arguments second isDictionary ]) ifTrue: [
		^ WhatwgUrlPattern from: arguments first ignoreCase: (arguments second at: 'ignoreCase') ].
	options := arguments at: 3 ifAbsent: [ Dictionary new ].
	^ WhatwgUrlPattern
		  from: arguments first
		  base: arguments second
		  ignoreCase: (options isDictionary and: [ options at: 'ignoreCase' ifAbsent: [ false ] ])
]

{ #category : 'tests' }
WhatwgWptPatternJsonTest >> testAWrongExpectationFails [
	"I would be worth nothing if I accepted every record."

	| record |
	record := '{"pattern": [{"pathname": "/:id"}], "inputs": [{"pathname": "/a"}],
		"expected_match": {"pathname": {"input": "/a", "groups": {"id": "a"}}}}'.
	self assert: (self passes: (STONJSON fromString: record)).
	{
		('"id": "a"' -> '"id": "b"').
		('"id": "a"' -> '"id": null').
		('"id": "a"' -> '"id": "a", "0": ""').
		('"input": "/a", ' -> '"input": "/b", ').
		('"expected_match": {' -> '"expected_obj": "error", "expected_match": {').
		('"expected_match": {' -> '"expected_obj": {"port": ""}, "expected_match": {').
		('"/:id"' -> '"/("').
		('"/:id"' -> '"/b"') } do: [ :change |
			| changed |
			changed := record copyReplaceAll: change key with: change value.
			self deny: changed equals: record.
			self deny: (self passes: (STONJSON fromString: changed)) ]
]

{ #category : 'tests' }
WhatwgWptPatternJsonTest >> testUrlPatternTestData [

	| records |
	records := WhatwgTestData jsonWithSurrogates: 'wpt/urlpattern/resources/urlpatterntestdata.json'.
	self assert: (records count: [ :each | (each at: 'expected_obj' ifAbsent: [ nil ]) = 'error' ]) equals: 44.
	self assertCases: records count: 369 satisfy: [ :each | self passes: each ]
]
