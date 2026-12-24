"
I measure how long WhatwgUrlPattern takes. I answer the tables in Markdown for docs/speed.md.

	WhatwgPatternBenchmark new report

- To compile a pattern and to match with it are two measures: a program compiles once and matches often.
- The common patterns are matched against 1,000 different addresses that they match, rounds times. The time to read the address alone stands beside, because a match of a string reads it too.
- The near misses are long addresses that match until their last character. Each pattern is made to try as many ways as it can. I measure two lengths, one four times the other. The memory is all that the match asked for, also what it gave back.

Run me alone on the computer. A time is the best of three.

"
Class {
	#name : 'WhatwgPatternBenchmark',
	#superclass : 'WhatwgBenchmark',
	#category : 'WhatwgUrl-Tools',
	#package : 'WhatwgUrl-Tools'
}

{ #category : 'measuring' }
WhatwgPatternBenchmark >> allocatedBytes [
	"The virtual machine counts them from its start."

	^ Smalltalk vm parameterAt: 34
]

{ #category : 'addresses' }
WhatwgPatternBenchmark >> commonPatterns [
	"Answer an array for each kind: its name, the pattern, and 1,000 addresses that match it."

	| host |
	host := 'b' , (String with: (Character value: 16rFC)) , 'cher.example'.
	^ {
		  {
			  'A path with one name'.
			  { (#pathname -> '/articles/:id') } asDictionary.
			  (self thousand: [ :n | 'https://www.example.com/articles/' , n ]) }.
		  {
			  'A whole address, with a star and an optional name'.
			  'https://*.example.com/users/:id/books/:book?'.
			  (self thousand: [ :n | 'https://www.example.com/users/' , n , '/books/a%2Fb' ]) }.
		  {
			  'An international host and a query'.
			  ('https://' , host , '/:lang?/search?q=:text').
			  (self thousand: [ :n | 'https://' , host , '/fr/search?q=' , n ]) }.
		  {
			  'A regular expression'.
			  { (#pathname -> '/articles/:id(\d+){.:format(html|json)}?') } asDictionary.
			  (self thousand: [ :n | 'https://www.example.com/articles/' , n , '.html' ]) } }
]

{ #category : 'measuring' }
WhatwgPatternBenchmark >> does: aPattern match: aString [
	"Answer nil when the match is given up."

	^ [ aPattern test: aString ]
		  on: WhatwgRegExpLimitError
		  do: [ nil ]
]

{ #category : 'initialization' }
WhatwgPatternBenchmark >> initialize [

	super initialize.
	rounds := 100
]

{ #category : 'reporting' }
WhatwgPatternBenchmark >> kilobytes: aNumberOfBytes [

	^ aNumberOfBytes < 1000000
		  ifTrue: [ (aNumberOfBytes / 1000) ceiling printString , ' kB' ]
		  ifFalse: [ (aNumberOfBytes / 1000000) ceiling printString , ' MB' ]
]

{ #category : 'measuring' }
WhatwgPatternBenchmark >> memoryOf: aBlock [
	"Answer how many bytes aBlock asks for, also those that are free again."

	| before |
	before := self allocatedBytes.
	aBlock value.
	^ self allocatedBytes - before
]

{ #category : 'addresses' }
WhatwgPatternBenchmark >> nearMiss: anArray ofSize: anInteger [

	| part |
	part := anArray third.
	^ 'https://example.com/' , (part repeat: anInteger // part size)
]

{ #category : 'addresses' }
WhatwgPatternBenchmark >> nearMisses [
	"Answer an array for each: its name, the pattern of the path, the text that is repeated, and whether the match ends with an answer."

	^ #( #( 'A star, then an end that is missing' '/*/end' 'a/' true ) #( 'A repeated name, then an end that is missing'
	        '/:name*/end' 'a/' true ) #( 'Four stars' '/*-*-*-*x' '-' true ) #( 'Sixteen stars' '/*a*a*a*a*a*a*a*a*a*a*a*a*a*a*a*x'
	        'a' true ) #( 'Two repeated names, one after the other' '/{:a}*{:b}*x' 'a' true )
	     #( 'A repeat in a repeat' '/((?:a+)+)b' 'a' true ) #( 'Two ways for each character' '/((?:a|a)*)b' 'a' true )
	     #( 'A look at the rest, again and again: given up' '/((?:(?=a*b)a|a)*)b' 'a' false )
	     #( 'A back reference in a repeat: given up' '/((?:(?<x>a*)\k<x>)*)b' 'a' false )
	     #( 'Two counted repeats of 50: given up' '/((?:(?:a|aa){1,50}){1,50})b' 'a' false ) )
]

{ #category : 'reporting' }
WhatwgPatternBenchmark >> report [

	^ String streamContents: [ :out |
			  self reportCommonOn: out.
			  out lf.
			  self reportNearMissesOfSizes: #( 50000 200000 ) on: out ]
]

{ #category : 'reporting' }
WhatwgPatternBenchmark >> reportCommonOn: out [

	out
		nextPutAll: '| Pattern | 1000 compilations | ';
		print: rounds * 1000;
		nextPutAll: ' addresses, read | `test:` | `exec:` |';
		lf;
		nextPutAll: '| --- | --: | --: | --: | --: |';
		lf.
	self commonPatterns do: [ :kind |
			| pattern addresses |
			pattern := WhatwgUrlPattern from: kind second.
			addresses := kind third.
			self
				row: kind first
				times: ({
						 [ 1000 timesRepeat: [ WhatwgUrlPattern from: kind second ] ].
						 [ rounds timesRepeat: [ addresses do: [ :each | WhatwgUrl parse: each ] ] ].
						 [ rounds timesRepeat: [ addresses do: [ :each | pattern test: each ] ] ].
						 [ rounds timesRepeat: [ addresses do: [ :each | pattern exec: each ] ] ] } collect: [ :block | self millisecondsOf: block ])
				on: out ]
]

{ #category : 'reporting' }
WhatwgPatternBenchmark >> reportNearMissesOfSizes: sizes on: out [

	out nextPutAll: '| Path that does not match | Pattern |'.
	sizes do: [ :size |
			out
				space;
				print: size;
				nextPutAll: ' characters | Memory |' ].
	out
		lf;
		nextPutAll: '| --- | --- |'.
	sizes size * 2 timesRepeat: [ out nextPutAll: ' --: |' ].
	out lf.
	self nearMisses do: [ :kind |
			| pattern |
			pattern := WhatwgUrlPattern from: { (#pathname -> kind second) } asDictionary.
			self
				row: kind first , ' | `' , (kind second copyReplaceAll: '|' with: '\|') , '`'
				times: (sizes flatCollect: [ :size |
							 | address |
							 address := self nearMiss: kind ofSize: size.
							 {
								 (self millisecondsOf: [ self does: pattern match: address ]).
								 (self kilobytes: (self memoryOf: [ self does: pattern match: address ])) } ])
				on: out ]
]
