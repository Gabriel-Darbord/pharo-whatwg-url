"
I test that WhatwgPatternBenchmark measures what it says: addresses that match, and near misses that do not. I do not check a time.
"
Class {
	#name : 'WhatwgPatternBenchmarkTest',
	#superclass : 'TestCase',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'tests' }
WhatwgPatternBenchmarkTest >> testCommonPatterns [

	WhatwgPatternBenchmark new commonPatterns do: [ :kind |
			| pattern |
			pattern := WhatwgUrlPattern from: kind second.
			self assert: kind third asSet size equals: 1000.
			kind third do: [ :each | self assert: (pattern test: each) description: each ] ]
]

{ #category : 'tests' }
WhatwgPatternBenchmarkTest >> testKilobytes [

	self assert: (WhatwgPatternBenchmark new kilobytes: 1200) equals: '2 kB'.
	self assert: (WhatwgPatternBenchmark new kilobytes: 25100000) equals: '26 MB'
]

{ #category : 'tests' }
WhatwgPatternBenchmarkTest >> testNearMisses [
	"The limit comes after a million steps, also for a short text."

	| benchmark |
	benchmark := WhatwgPatternBenchmark new.
	benchmark nearMisses do: [ :kind |
			| pattern |
			pattern := WhatwgUrlPattern from: { (#pathname -> kind second) } asDictionary.
			self assert: (benchmark does: pattern match: (benchmark nearMiss: kind ofSize: 5000)) equals: (kind fourth ifTrue: [ false ]) ]
]

{ #category : 'tests' }
WhatwgPatternBenchmarkTest >> testReport [

	| lines |
	lines := (String streamContents: [ :out | WhatwgPatternBenchmark new reportNearMissesOfSizes: #( 100 200 ) on: out ]) lines.
	self assert: lines size equals: 2 + WhatwgPatternBenchmark new nearMisses size.
	lines do: [ :each | self assert: ((each copyReplaceAll: '\|' with: '') occurrencesOf: $|) = 7 description: each ]
]
