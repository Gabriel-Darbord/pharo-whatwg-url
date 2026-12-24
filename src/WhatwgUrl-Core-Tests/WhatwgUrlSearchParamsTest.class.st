"
I test WhatwgUrlSearchParams beside the cases of web-platform-tests.
"
Class {
	#name : 'WhatwgUrlSearchParamsTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'tests' }
WhatwgUrlSearchParamsTest >> testAssociationsAreCopies [

	| params |
	params := WhatwgUrlSearchParams fromString: 'a=1'.
	params associations first value: 'other'.
	self assert: params asString equals: 'a=1'
]

{ #category : 'tests' }
WhatwgUrlSearchParamsTest >> testChanging [

	| params |
	params := WhatwgUrlSearchParams new.
	self assertEmpty: params.
	params
		append: 'a' value: 1;
		append: 'b' value: 2;
		append: 'a' value: 3;
		set: 'a' value: 4;
		set: 'c' value: 5;
		append: 'c' value: 6;
		delete: 'b';
		delete: 'c' value: 5.
	self assert: params asString equals: 'a=4&c=6'
]

{ #category : 'tests' }
WhatwgUrlSearchParamsTest >> testCopyIsNotTheListOfTheAddress [

	| url copy |
	url := WhatwgUrl fromString: 'https://x/?a=1'.
	copy := url searchParams copy.
	copy append: 'b' value: 2.
	self assert: url asString equals: 'https://x/?a=1'.
	self assert: url searchParams size equals: 1
]

{ #category : 'tests' }
WhatwgUrlSearchParamsTest >> testEquality [

	self assert: (WhatwgUrlSearchParams fromString: 'a=%31') equals: (WhatwgUrlSearchParams fromString: 'a=1').
	self assert: (WhatwgUrlSearchParams fromString: 'a=%31') hash equals: (WhatwgUrlSearchParams fromString: 'a=1') hash.
	self deny: (WhatwgUrlSearchParams fromString: 'a=1&b=1') equals: (WhatwgUrlSearchParams fromString: 'b=1&a=1')
]

{ #category : 'tests' }
WhatwgUrlSearchParamsTest >> testKeysAndValuesDo [

	| pairs |
	pairs := OrderedCollection new.
	(WhatwgUrlSearchParams fromString: 'a=1&b=2') keysAndValuesDo: [ :key :value | pairs add: key -> value ].
	self assert: pairs asArray equals: {
			('a' -> '1').
			('b' -> '2') }
]

{ #category : 'tests' }
WhatwgUrlSearchParamsTest >> testListOfAnAddress [

	| url params |
	url := WhatwgUrl fromString: 'https://x/?a=b%20c'.
	params := url searchParams.
	self assert: url searchParams identicalTo: params.
	self assert: url search equals: '?a=b%20c'.
	params append: 'd' value: '~'.
	self assert: url search equals: '?a=b+c&d=%7E'.
	url search: 'e=1'.
	self assert: (params get: 'e') equals: '1'.
	params delete: 'e'.
	self assert: url asString equals: 'https://x/'
]

{ #category : 'tests' }
WhatwgUrlSearchParamsTest >> testReading [

	| params |
	params := WhatwgUrlSearchParams fromString: '?a=1&b=2&a=3'.
	self assert: params size equals: 3.
	self assert: (params get: 'a') equals: '1'.
	self assert: (params getAll: 'a') asArray equals: #( '1' '3' ).
	self assert: (params get: 'c') isNil.
	self assert: (params get: 'c' ifAbsent: [ 'none' ]) equals: 'none'.
	self assertEmpty: (params getAll: 'c').
	self assert: (params has: 'b').
	self assert: (params has: 'a' value: '3').
	self deny: (params has: 'a' value: '2').
	self assert: params keys asArray equals: #( 'a' 'b' 'a' ).
	self assert: params values asArray equals: #( '1' '2' '3' )
]

{ #category : 'tests' }
WhatwgUrlSearchParamsTest >> testSortIsStableAndByCodeUnits [
	"Standard, sort: a character over U+FFFF is two code units from U+D800, so it comes before U+FB03."

	| params |
	params := WhatwgUrlSearchParams new.
	params
		append: (self unicode: '\uFB03') value: 1;
		append: (self unicode: '\uD83C\uDF08') value: 2;
		append: 'a' value: 3;
		append: 'a' value: 0.
	params sort.
	self assert: params values asArray equals: #( '3' '0' '2' '1' )
]

{ #category : 'tests' }
WhatwgUrlSearchParamsTest >> testWithAssociations [

	| params |
	params := WhatwgUrlSearchParams withAssociations: {
			          ('a b' -> 1).
			          (#c -> 'd') }.
	self assert: params asString equals: 'a+b=1&c=d'
]
