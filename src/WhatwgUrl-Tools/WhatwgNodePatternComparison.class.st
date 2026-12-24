"
I compare WhatwgUrlPattern with the class URLPattern of Node, on the pairs of a pattern and an address that the script scripts/node-pattern-cases.mjs of the repository makes at random.

	node scripts/node-pattern-cases.mjs 20000 1 > pattern-cases.jsonl

	(WhatwgNodePatternComparison on: 'pattern-cases.jsonl' asFileReference) differences

- engine has the versions of Node, of its Unicode, of V8 and of its URL parser, and the seed of the pairs.
- count is the number of pairs, refusals how many patterns Node refuses, and matches how many addresses match in Node.
- differences has an array for each pair on which the two do not agree: the six values of the script, then the answer here.

I explain a difference when I can make it: a pattern with the right WhatwgNodeDeviations must give the whole answer of Node, with every string and every group. So #unexplained is empty only when each difference is a known mistake of Node.
"
Class {
	#name : 'WhatwgNodePatternComparison',
	#superclass : 'Object',
	#instVars : [
		'engine',
		'count',
		'refusals',
		'matches',
		'differences'
	],
	#category : 'WhatwgUrl-Tools',
	#package : 'WhatwgUrl-Tools'
}

{ #category : 'instance creation' }
WhatwgNodePatternComparison class >> on: aFileReference [

	^ self new
		  compareFile: aFileReference;
		  yourself
]

{ #category : 'comparing' }
WhatwgNodePatternComparison >> answerTo: anArray [
	"In the form of the script."

	^ self answerTo: anArray from: [ WhatwgUrlPattern from: anArray first base: anArray second ignoreCase: anArray third ]
]

{ #category : 'comparing' }
WhatwgNodePatternComparison >> answerTo: anArray from: aBlock [
	"aBlock makes the pattern."

	| pattern |
	pattern := aBlock
		           on: WhatwgUrlPatternError
		           do: [ ^ nil ].
	^ {
		  (pattern components collect: [ :each | each pattern ] as: Array).
		  pattern hasRegExpGroups.
		  (self matchOf: anArray fourth base: anArray fifth in: pattern) }
]

{ #category : 'explaining' }
WhatwgNodePatternComparison >> answerTo: anArray with: aWhatwgNodeDeviations [

	^ self answerTo: anArray from: [
			  WhatwgNodeUrlPattern
				  from: anArray first
				  base: anArray second
				  ignoreCase: anArray third
				  deviations: aWhatwgNodeDeviations ]
]

{ #category : 'comparing' }
WhatwgNodePatternComparison >> compareCase: anArray [

	| expected answer |
	expected := anArray sixth.
	answer := self answerTo: anArray.
	count := count + 1.
	expected ifNil: [ refusals := refusals + 1 ] ifNotNil: [ expected third isArray ifTrue: [ matches := matches + 1 ] ].
	answer = expected ifFalse: [ differences add: (anArray copyWith: answer) ]
]

{ #category : 'comparing' }
WhatwgNodePatternComparison >> compareFile: aFileReference [
	"The strings of the script are never without the other half of a surrogate, so STONJSON can read them."

	aFileReference binaryReadStreamDo: [ :in |
			engine := STONJSON fromString: (self nextLineFrom: in).
			[ in atEnd ] whileFalse: [ self compareCase: (STONJSON fromString: (self nextLineFrom: in)) ] ]
]

{ #category : 'accessing' }
WhatwgNodePatternComparison >> count [

	^ count
]

{ #category : 'accessing' }
WhatwgNodePatternComparison >> differences [

	^ differences
]

{ #category : 'accessing' }
WhatwgNodePatternComparison >> engine [

	^ engine
]

{ #category : 'explaining' }
WhatwgNodePatternComparison >> explanationOf: aDifference [
	"Answer the names of the deviations that together give the answer of Node, and without any of which it is another one. Answer nil when the deviations do not give it."

	| deviations |
	deviations := WhatwgNodeDeviations all.
	(self is: deviations explaining: aDifference) ifFalse: [ ^ nil ].
	deviations names do: [ :each |
			| fewer |
			fewer := deviations without: each.
			(self is: fewer explaining: aDifference) ifTrue: [ deviations := fewer ] ].
	^ deviations names
]

{ #category : 'explaining' }
WhatwgNodePatternComparison >> explanations [
	"Answer a dictionary from the name of each deviation, or nil, to how many differences it has a part in."

	| counts |
	counts := Bag new.
	differences do: [ :each | counts addAll: ((self explanationOf: each) ifNil: [ { nil } ]) ].
	^ counts valuesAndCounts
]

{ #category : 'initialization' }
WhatwgNodePatternComparison >> initialize [

	super initialize.
	count := 0.
	refusals := 0.
	matches := 0.
	differences := OrderedCollection new
]

{ #category : 'explaining' }
WhatwgNodePatternComparison >> is: aWhatwgNodeDeviations explaining: aDifference [

	^ (self answerTo: aDifference with: aWhatwgNodeDeviations) = aDifference sixth
]

{ #category : 'private' }
WhatwgNodePatternComparison >> matchOf: anAddress base: aBaseOrNil in: aPattern [

	| match |
	match := [ aPattern exec: anAddress base: aBaseOrNil ]
		         on: WhatwgUrlPatternError
		         do: [ ^ 'error' ].
	self assert: (aPattern test: anAddress base: aBaseOrNil) = match isNotNil.
	match ifNil: [ ^ false ].
	^ match components
		  collect: [ :each |
				  {
					  each input.
					  (Dictionary newFrom: each groups associations) } ]
		  as: Array
]

{ #category : 'accessing' }
WhatwgNodePatternComparison >> matches [

	^ matches
]

{ #category : 'private' }
WhatwgNodePatternComparison >> nextLineFrom: aStream [

	^ WhatwgUtf8Encoding decode: (aStream upTo: Character lf asInteger)
]

{ #category : 'accessing' }
WhatwgNodePatternComparison >> refusals [

	^ refusals
]

{ #category : 'explaining' }
WhatwgNodePatternComparison >> unexplained [

	^ differences select: [ :each | (self explanationOf: each) isNil ]
]
