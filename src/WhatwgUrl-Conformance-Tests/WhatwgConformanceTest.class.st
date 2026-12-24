"
I am what the tests of the official suites share: reading the cases of a file, counting them, and comparing an address with what a case expects.

A suite is one test, which names every case that fails. The number of cases is part of the test, so a case that is lost makes it fail too.
"
Class {
	#name : 'WhatwgConformanceTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'testing' }
WhatwgConformanceTest class >> isAbstract [

	^ self == WhatwgConformanceTest
]

{ #category : 'asserting' }
WhatwgConformanceTest >> assert: aUrl hasParts: aDictionary [
	"aDictionary has the names that the parts have in JavaScript."

	aDictionary keysAndValuesDo: [ :part :expected | self assert: (self part: part of: aUrl) equals: expected ]
]

{ #category : 'asserting' }
WhatwgConformanceTest >> assertCases: aCollection count: anInteger satisfy: aBlock [
	"Every case must satisfy aBlock. The message of a failure shows all the cases that do not."

	| failures |
	self assert: aCollection size equals: anInteger.
	failures := aCollection reject: aBlock.
	self assert: failures isEmpty description: [
			String streamContents: [ :out |
					out
						print: failures size;
						nextPutAll: ' cases failed:'.
					failures do: [ :each |
							out
								cr;
								print: each ] ] ]
]

{ #category : 'accessing' }
WhatwgConformanceTest >> part: aName of: aUrl [
	"Answer a part of an address as a string, by its name in JavaScript."

	^ (aUrl perform: (self selectorOf: aName)) asString
]

{ #category : 'accessing' }
WhatwgConformanceTest >> selectorOf: aName [
	"The only name that differs is hash."

	^ aName = 'hash'
		  ifTrue: [ #hashPart ]
		  ifFalse: [ aName asSymbol ]
]

{ #category : 'accessing' }
WhatwgConformanceTest >> set: aName of: aUrl to: aString [

	aUrl perform: (self selectorOf: aName) asMutator with: aString
]

{ #category : 'testing' }
WhatwgConformanceTest >> url: aUrl hasParts: aDictionary [

	^ aDictionary associations allSatisfy: [ :each | (self part: each key of: aUrl) = each value ]
]
