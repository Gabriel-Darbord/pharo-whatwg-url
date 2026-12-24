"
I check that every test of the JavaScript files has a method, and that each file is known.
"
Class {
	#name : 'WhatwgWptScriptCoverageTest',
	#superclass : 'WhatwgConformanceTest',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'private' }
WhatwgWptScriptCoverageTest >> carriedOver [
	"Answer a dictionary from the name of each file to the titles that the methods have for it."

	| titles |
	titles := Dictionary new.
	WhatwgWptScriptTest allSubclassesDo: [ :class |
			class methodsDo: [ :method |
					method pragmas do: [ :each |
							each selector = #wpt:title: ifTrue: [
								(titles at: each arguments first ifAbsentPut: [ OrderedCollection new ]) add: each arguments second ] ] ] ].
	^ titles
]

{ #category : 'private' }
WhatwgWptScriptCoverageTest >> filesOverJson [
	"These files have no case of their own: they run the cases of a JSON file, and WhatwgWptJsonTest does that."

	^ #( 'IdnaTestV2.any.js' 'IdnaTestV2-removed.any.js' 'percent-encoding.window.js' 'toascii.window.js' 'url-constructor.any.js'
	     'url-origin.any.js' 'url-setters.any.js' )
]

{ #category : 'tests' }
WhatwgWptScriptCoverageTest >> testEveryFileIsKnown [

	| files |
	files := (WhatwgTestData directory / 'wpt' / 'url') files collect: [ :each | each basename ] as: Set.
	self
		assertCollection: (files select: [ :each | each endsWith: '.js' ])
		hasSameElements: self filesOverJson , self carriedOver keys
]

{ #category : 'tests' }
WhatwgWptScriptCoverageTest >> testEveryTestIsCarriedOver [

	| count |
	count := 0.
	self carriedOver keysAndValuesDo: [ :file :titles |
			| expected |
			expected := self titlesIn: file.
			self assertCollection: titles hasSameElements: expected.
			self assert: titles size equals: expected size.
			count := count + titles size ].
	self assert: count equals: 101
]

{ #category : 'private' }
WhatwgWptScriptCoverageTest >> titlesIn: aFileName [
	"The title of a test is the string after the brace that closes its function. A test without a title gives an empty one."

	| lines titles calls |
	lines := (WhatwgTestData linesOf: 'wpt/url/' , aFileName) collect: [ :each | each trimBoth ].
	titles := lines
		          select: [ :each | each size > 3 and: [ (each beginsWith: '}, ') and: [ '''"`' includes: each fourth ] ] ]
		          thenCollect: [ :each | (each allButFirst: 4) copyUpTo: each fourth ].
	calls := lines count: [ :each | (each includesSubstring: 'test(') and: [ (each includesSubstring: '.test(') not ] ].
	^ titles , (Array new: calls - titles size withAll: '')
]
