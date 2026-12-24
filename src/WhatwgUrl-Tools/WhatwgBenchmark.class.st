"
I measure how long WhatwgUrl takes, beside ZnUrl. I answer a table in Markdown for docs/speed.md.

	WhatwgBenchmark new report

- The common addresses are 1,000 different ones of each kind, read again and again: rounds times. With the 1,000 rounds of the start, that is a million.
- The long addresses are ordinary, but have a million characters.
- The hostile addresses are made to be slow: each repeats what costs a parser most. I measure two lengths, one four times the other. When the time of the second is about four times the first, the time grows with the length and no more.
- For the long and the hostile addresses, the time includes the query as a list, because ZnUrl always reads it.
- limit is the time after which I stop one measure.

Run me alone on the computer. A time is the best of three.
"
Class {
	#name : 'WhatwgBenchmark',
	#superclass : 'Object',
	#instVars : [
		'rounds',
		'limit'
	],
	#category : 'WhatwgUrl-Tools',
	#package : 'WhatwgUrl-Tools'
}

{ #category : 'addresses' }
WhatwgBenchmark >> commonAddresses [
	"Answer an array for each kind: its name and 1,000 addresses."

	^ {
		  {
			  'A host and a path'.
			  (self thousand: [ :n | 'https://www.example.com/articles/2026/' , n , '/index.html' ]) }.
		  {
			  'A long one, with a query and a fragment'.
			  (self thousand: [ :n |
				   'https://shop.example.com:8443/catalogue/books/item-' , n , '?id=' , n , '&lang=en&sort=price&utm_source=mail#reviews' ]) }.
		  {
			  'Letters to percent-encode'.
			  (self thousand: [ :n | 'https://example.org/caf' , (String with: (Character value: 16rE9)) , '/' , n , '?q=a b' ]) }.
		  {
			  'An international host'.
			  (self thousand: [ :n | 'https://b' , (String with: (Character value: 16rFC)) , 'cher' , n , '.example/' ]) }.
		  {
			  'An IPv4 address'.
			  (self thousand: [ :n | 'http://192.168.0.1:8080/' , n ]) } }
]

{ #category : 'addresses' }
WhatwgBenchmark >> differentLetters: size [

	^ String
		  new: size
		  streamContents: [ :out | 1 to: size do: [ :each | out nextPut: (Character value: 16r4E00 + (each * 7919 \\ 20000)) ] ]
]

{ #category : 'addresses' }
WhatwgBenchmark >> hostileAddresses [
	"Answer an array for each: its name and a block that makes it with a number of characters."

	| acute dotBelow e joiner beh |
	acute := String with: (Character value: 16r301).
	dotBelow := String with: (Character value: 16r323).
	e := String with: (Character value: 16rE9).
	joiner := String with: (Character value: 16r200C).
	beh := String with: (Character value: 16r628).
	^ {
		  {
			  'Segments that go down, then up'.
			  [ :size | 'http://a/' , ('a/' repeat: size // 5) , ('../' repeat: size // 5) ] }.
		  {
			  'Only @ before the host'.
			  [ :size | 'http://' , (String new: size withAll: $@) , 'a/' ] }.
		  {
			  'A host of short labels'.
			  [ :size | 'http://' , (e , '.' repeat: size // 2) , 'a/' ] }.
		  {
			  'A host of Punycode labels'.
			  [ :size | 'http://' , ('xn--9ca.' repeat: size // 8) , e , '/' ] }.
		  {
			  'A label of different letters'.
			  [ :size | 'http://' , (self differentLetters: size) , '/' ] }.
		  {
			  'A label of accents in the wrong order'.
			  [ :size | 'http://a' , (acute , dotBelow repeat: size // 2) , '/' ] }.
		  {
			  'A label of joiners'.
			  [ :size | 'http://' , (beh , joiner repeat: size // 2) , beh , '/' ] }.
		  {
			  'An IPv4 number of many digits'.
			  [ :size | 'http://' , (String new: size withAll: $9) , '/' ] }.
		  {
			  'A query of plus signs'.
			  [ :size | 'http://a/?' , (String new: size withAll: $+) ] }.
		  {
			  'A query of percent signs'.
			  [ :size | 'http://a/?' , (String new: size withAll: $%) ] }.
		  {
			  'A query of one name, again and again'.
			  [ :size | 'http://a/?' , ('a=+&' repeat: size // 4) ] } }
]

{ #category : 'initialization' }
WhatwgBenchmark >> initialize [

	super initialize.
	rounds := 1000.
	limit := 60 seconds
]

{ #category : 'accessing' }
WhatwgBenchmark >> limit: aDuration [

	limit := aDuration
]

{ #category : 'addresses' }
WhatwgBenchmark >> longAddresses [
	"Answer an array for each: its name and a block that makes it with a number of characters."

	^ {
		  {
			  'A path of one segment'.
			  [ :size | 'http://a/' , (String new: size withAll: $a) ] }.
		  {
			  'A path of short segments'.
			  [ :size | 'http://a/' , ('abcdefg/' repeat: size // 8) ] }.
		  {
			  'A query'.
			  [ :size | 'http://a/?' , ('key=val&' repeat: size // 8) ] }.
		  {
			  'A data: address'.
			  [ :size | 'data:text/plain;base64,' , ('QUJD' repeat: size // 4) ] } }
]

{ #category : 'measuring' }
WhatwgBenchmark >> millisecondsOf: aBlock [
	"Answer the best of three, or a text when aBlock does not end in time or signals an error."

	| best |
	best := SmallInteger maxVal.
	3 timesRepeat: [
			| time |
			Smalltalk garbageCollect.
			time := [
				        [ aBlock timeToRun asMilliSeconds ]
					        on: Error
					        do: [ ^ 'an error' ] ] valueWithin: limit onTimeout: [ ^ 'more than ' , limit asSeconds printString , ' s' ].
			best := best min: time ].
	^ best
]

{ #category : 'measuring' }
WhatwgBenchmark >> millisecondsToRead: aString withZinc: aBoolean [
	"A ZnUrl always reads the query as a list."

	^ self millisecondsOf: (aBoolean
			   ifTrue: [ [ aString asZnUrl ] ]
			   ifFalse: [ [ (WhatwgUrl parse: aString) ifNotNil: [ :url | url searchParams ] ] ])
]

{ #category : 'reporting' }
WhatwgBenchmark >> report [

	^ String streamContents: [ :out |
			  self reportCommonOn: out.
			  out lf.
			  self report: self longAddresses sizes: #( 1000000 ) on: out.
			  out lf.
			  self report: self hostileAddresses sizes: #( 50000 200000 ) on: out ]
]

{ #category : 'reporting' }
WhatwgBenchmark >> report: anArray sizes: sizes on: out [
	"A table of the time to read each address of anArray, at each of the sizes."

	out nextPutAll: '| Read once, with the query as a list |'.
	#( '' ', `ZnUrl`' ) do: [ :reader |
			sizes do: [ :size |
					out
						space;
						print: size;
						nextPutAll: ' characters';
						nextPutAll: reader;
						nextPutAll: ' |' ] ].
	out
		lf;
		nextPutAll: '| --- |'.
	sizes size * 2 timesRepeat: [ out nextPutAll: ' --: |' ].
	out lf.
	anArray do: [ :kind |
			self
				row: kind first
				times: (#( false true ) flatCollect: [ :isZinc |
						 sizes collect: [ :size | self millisecondsToRead: (kind second value: size) withZinc: isZinc ] ])
				on: out ]
]

{ #category : 'reporting' }
WhatwgBenchmark >> reportCommonOn: out [
	"A table of seconds for the addresses of each kind."

	out
		nextPutAll: '| ';
		print: rounds * 1000;
		nextPutAll: ' addresses | Read | Read and write | `ZnUrl`, read | `ZnUrl`, read and write |';
		lf;
		nextPutAll: '| --- | --: | --: | --: | --: |';
		lf.
	self commonAddresses do: [ :kind |
			self
				row: kind first
				times: ({
						 [ :each | WhatwgUrl parse: each ].
						 [ :each | (WhatwgUrl parse: each) asString ].
						 [ :each | each asZnUrl ].
						 [ :each | each asZnUrl printString ] } collect: [ :block |
						 self millisecondsOf: [ rounds timesRepeat: [ kind second do: block ] ] ])
				on: out ]
]

{ #category : 'accessing' }
WhatwgBenchmark >> rounds: anInteger [

	rounds := anInteger
]

{ #category : 'reporting' }
WhatwgBenchmark >> row: aString times: anArray on: out [

	out
		nextPutAll: '| ';
		nextPutAll: aString;
		nextPutAll: ' |'.
	anArray do: [ :each |
			out space.
			each isString
				ifTrue: [ out nextPutAll: each ]
				ifFalse: [ self seconds: each on: out ].
			out nextPutAll: ' |' ].
	out lf
]

{ #category : 'reporting' }
WhatwgBenchmark >> seconds: milliseconds on: out [
	"From a second on, in seconds."

	milliseconds < 1000 ifTrue: [
			^ out
				  print: milliseconds;
				  nextPutAll: ' ms' ].
	out
		nextPutAll: (milliseconds / 1000 printShowingDecimalPlaces: 1);
		nextPutAll: ' s'
]

{ #category : 'addresses' }
WhatwgBenchmark >> thousand: aBlock [

	^ (1 to: 1000) collect: [ :each | aBlock value: each printString ]
]
