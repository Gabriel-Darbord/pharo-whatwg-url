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
	self pragmasDo: [ :each | (titles at: each arguments first ifAbsentPut: [ OrderedCollection new ]) add: each arguments second ].
	^ titles
]

{ #category : 'private' }
WhatwgWptScriptCoverageTest >> cellOf: aTitle [

	aTitle ifEmpty: [ ^ '(no title)' ].
	^ '`' , (aTitle copyReplaceAll: '|' with: '\|') , '`'
]

{ #category : 'private' }
WhatwgWptScriptCoverageTest >> directories [
	"The directories with scripts, as paths in data/."

	^ #( 'wpt/url' 'wpt/urlpattern' 'wpt/urlpattern/resources' )
]

{ #category : 'private' }
WhatwgWptScriptCoverageTest >> filesOverJson [
	"These files have no case of their own: they run the cases of a JSON file, or of another script. WhatwgWptJsonTest and WhatwgWptPatternJsonTest do that."

	^ #( 'IdnaTestV2.any.js' 'IdnaTestV2-removed.any.js' 'percent-encoding.window.js' 'toascii.window.js' 'url-constructor.any.js'
	     'url-origin.any.js' 'url-setters.any.js' 'urlpattern.any.js' 'urlpattern-hasregexpgroups.any.js'
	     'urlpatterntests.js' )
]

{ #category : 'private' }
WhatwgWptScriptCoverageTest >> pragmasDo: aBlock [

	WhatwgWptScriptTest allSubclassesDo: [ :class |
		class methodsDo: [ :method | method pragmas select: [ :each | each selector = #wpt:title: ] thenDo: aBlock ] ]
]

{ #category : 'private' }
WhatwgWptScriptCoverageTest >> scripts [
	"Answer the path in data/ of each script, by its name."

	| scripts |
	scripts := Dictionary new.
	self directories do: [ :directory |
			(WhatwgTestData directory / directory) files do: [ :file |
				(#( 'js' 'html' ) includes: file extension) ifTrue: [ scripts at: file basename put: directory , '/' , file basename ] ] ].
	^ scripts
]

{ #category : 'private' }
WhatwgWptScriptCoverageTest >> table [
	"Answer the rows in Markdown that say which method carries over each test."

	| rows |
	rows := OrderedCollection new.
	self pragmasDo: [ :pragma |
			rows add: (String streamContents: [ :out |
						 out nextPutAll: '| `'.
						 out nextPutAll: pragma arguments first.
						 out nextPutAll: '` | '.
						 out nextPutAll: (self cellOf: pragma arguments second).
						 out nextPutAll: ' | `'.
						 out nextPutAll: pragma method methodClass name.
						 out nextPutAll: '>>#'.
						 out nextPutAll: pragma method selector.
						 out nextPutAll: '` |' ]) ].
	^ String lf join: rows sorted
]

{ #category : 'tests' }
WhatwgWptScriptCoverageTest >> testEveryFileIsKnown [

	self assertCollection: self scripts keys hasSameElements: self filesOverJson , self carriedOver keys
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
	self assert: count equals: 113
]

{ #category : 'tests' }
WhatwgWptScriptCoverageTest >> testTheListOfTheDocumentation [
	"When it fails, put the answer of #table into docs/carried-over-tests.md."

	| page |
	page := (WhatwgTestData directory parent / 'docs' / 'carried-over-tests.md') contents withInternalLineEndings.
	self assert: (page includesSubstring: self table withInternalLineEndings)
]

{ #category : 'private' }
WhatwgWptScriptCoverageTest >> titlesIn: aFileName [
	"The title of a test is the string after the brace that closes its function. A test without a title gives an empty one."

	| lines titles calls |
	lines := (WhatwgTestData linesOf: (self scripts at: aFileName)) collect: [ :each | each trimBoth ].
	titles := lines
		          select: [ :each | each size > 3 and: [ (each beginsWith: '}, ') and: [ '''"`' includes: each fourth ] ] ]
		          thenCollect: [ :each | (each allButFirst: 4) copyUpTo: each fourth ].
	calls := lines count: [ :each | #( 'test(' 'promise_test(' 'async_test(' ) anySatisfy: [ :call | each beginsWith: call ] ].
	^ titles , (Array new: calls - titles size withAll: '')
]
