"
I test that WhatwgBenchmark measures what it says: addresses that are read, and a table that is well written. I do not check a time.
"
Class {
	#name : 'WhatwgBenchmarkTest',
	#superclass : 'TestCase',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'tests' }
WhatwgBenchmarkTest >> testAnErrorHasNoTime [

	self assert: (WhatwgBenchmark new millisecondsOf: [ Error signal ]) equals: 'an error'
]

{ #category : 'tests' }
WhatwgBenchmarkTest >> testCommonAddresses [

	WhatwgBenchmark new commonAddresses do: [ :kind |
			self assert: kind second asSet size equals: 1000.
			kind second do: [ :each | self assert: (WhatwgUrl parse: each) isNotNil description: each ] ]
]

{ #category : 'tests' }
WhatwgBenchmarkTest >> testLongAddresses [

	WhatwgBenchmark new longAddresses do: [ :kind |
		self assert: (WhatwgUrl parse: (kind second value: 800)) asString size > 780 description: kind first ]
]

{ #category : 'tests' }
WhatwgBenchmarkTest >> testRow [

	self
		assert: (String streamContents: [ :out | WhatwgBenchmark new row: 'A path' times: #( 12 1449 'an error' ) on: out ])
		equals: '| A path | 12 ms | 1.4 s | an error |' , String lf
]
