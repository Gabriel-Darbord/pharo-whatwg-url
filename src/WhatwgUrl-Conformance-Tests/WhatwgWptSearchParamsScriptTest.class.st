"
I am urlsearchparams-*.any.js, urlencoded-parser.any.js and url-searchparams.any.js.
"
Class {
	#name : 'WhatwgWptSearchParamsScriptTest',
	#superclass : 'WhatwgWptScriptTest',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> assertAppending: pairs gives: strings [
	"Append the pairs one after the other, and compare the string after each of them."

	| params |
	params := WhatwgUrlSearchParams new.
	pairs with: strings do: [ :pair :expected |
			params append: pair first value: pair second.
			self assert: params asString equals: expected ]
]

{ #category : 'tests - parser' }
WhatwgWptSearchParamsScriptTest >> assertParsingBytes [
	"The body of a message is bytes, in UTF-8, whatever the header Content-Type says."

	self parserCases do: [ :each |
			self
				assert:
				(WhatwgUrlSearchParams withAssociations: (WhatwgFormUrlencoded parseBytes: (WhatwgUtf8Encoding encode: (self unicode: each first))))
				gives: each second ]
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> assertSerializing: aString gives: expected [
	"The files put the text in a value, then in a name."

	| params |
	params := WhatwgUrlSearchParams new.
	params append: 'a' value: 'b' , aString , 'c'.
	self assert: params asString equals: 'a=b' , expected , 'c'.
	params delete: 'a'.
	params append: 'a' , aString , 'b' value: 'c'.
	self assert: params asString equals: 'a' , expected , 'b=c'
]

{ #category : 'tests - parser' }
WhatwgWptSearchParamsScriptTest >> parserCases [

	| cases |
	cases := #( #( 'test' #( #( 'test' '' ) ) ) #( '\uFEFFtest=\uFEFF' #( #( '\uFEFFtest' '\uFEFF' ) ) )
	            #( '%EF%BB%BFtest=%EF%BB%BF' #( #( '\uFEFFtest' '\uFEFF' ) ) )
	            #( '%EF%BF%BF=%EF%BF%BF' #( #( '\uFFFF' '\uFFFF' ) ) ) #( '%FE%FF' #( #( '\uFFFD\uFFFD' '' ) ) )
	            #( '%FF%FE' #( #( '\uFFFD\uFFFD' '' ) ) ) #( '\u2020&\u2020=x' #( #( '\u2020' '' ) #( '\u2020' 'x' ) ) )
	            #( '%C2' #( #( '\uFFFD' '' ) ) ) #( '%C2x' #( #( '\uFFFDx' '' ) ) ) #( '_charset_=windows-1252&test=%C2x'
	               #( #( '_charset_' 'windows-1252' ) #( 'test' '\uFFFDx' ) ) )
	            #( '' #(  ) ) #( 'a' #( #( 'a' '' ) ) ) #( 'a=b' #( #( 'a' 'b' ) ) ) #( 'a=' #( #( 'a' '' ) ) )
	            #( '=b' #( #( '' 'b' ) ) ) #( '&' #(  ) ) #( '&a' #( #( 'a' '' ) ) ) #( 'a&' #( #( 'a' '' ) ) )
	            #( 'a&a' #( #( 'a' '' ) #( 'a' '' ) ) ) #( 'a&b&c' #( #( 'a' '' ) #( 'b' '' ) #( 'c' '' ) ) )
	            #( 'a=b&c=d' #( #( 'a' 'b' ) #( 'c' 'd' ) ) ) #( 'a=b&c=d&' #( #( 'a' 'b' ) #( 'c' 'd' ) ) )
	            #( '&&&a=b&&&&c=d&' #( #( 'a' 'b' ) #( 'c' 'd' ) ) ) #( 'a=a&a=b&a=c' #( #( 'a' 'a' ) #( 'a' 'b' ) #( 'a' 'c' ) ) )
	            #( 'a==a' #( #( 'a' '=a' ) ) ) #( 'a=a+b+c+d' #( #( 'a' 'a b c d' ) ) ) #( '%=a' #( #( '%' 'a' ) ) )
	            #( '%a=a' #( #( '%a' 'a' ) ) ) #( '%a_=a' #( #( '%a_' 'a' ) ) ) #( '%61=a' #( #( 'a' 'a' ) ) )
	            #( '%61+%4d%4D=' #( #( 'a MM' '' ) ) ) #( 'id=0&value=%' #( #( 'id' '0' ) #( 'value' '%' ) ) )
	            #( 'b=%2sf%2a' #( #( 'b' '%2sf*' ) ) ) #( 'b=%2%2af%2a' #( #( 'b' '%2*f*' ) ) )
	            #( 'b=%%2a' #( #( 'b' '%*' ) ) ) ).
	self assert: cases size equals: 35.
	^ cases
]

{ #category : 'tests - set and sort' }
WhatwgWptSearchParamsScriptTest >> sortCases [
	"The file writes some characters as they are: U+FB03 is a ligature, U+1F308 a rainbow, and U+E9 an e with an accent."

	| cases |
	cases := #( #( 'z=b&a=b&z=a&a=a' #( #( 'a' 'b' ) #( 'a' 'a' ) #( 'z' 'b' ) #( 'z' 'a' ) ) )
	            #( '\uFFFD=x&\uFFFC&\uFFFD=a' #( #( '\uFFFC' '' ) #( '\uFFFD' 'x' ) #( '\uFFFD' 'a' ) ) )
	            #( '\uFB03&\uD83C\uDF08' #( #( '\uD83C\uDF08' '' ) #( '\uFB03' '' ) ) )
	            #( '\u00E9&e\uFFFD&e\u0301' #( #( 'e\u0301' '' ) #( 'e\uFFFD' '' ) #( '\u00E9' '' ) ) )
	            #( 'z=z&a=a&z=y&a=b&z=x&a=c&z=w&a=d&z=v&a=e&z=u&a=f&z=t&a=g'
	               #( #( 'a' 'a' ) #( 'a' 'b' ) #( 'a' 'c' ) #( 'a' 'd' ) #( 'a' 'e' ) #( 'a' 'f' ) #( 'a' 'g' ) #( 'z' 'z' )
	                  #( 'z' 'y' ) #( 'z' 'x' ) #( 'z' 'w' ) #( 'z' 'v' ) #( 'z' 'u' ) #( 'z' 't' ) ) )
	            #( 'bbb&bb&aaa&aa=x&aa=y' #( #( 'aa' 'x' ) #( 'aa' 'y' ) #( 'aaa' '' ) #( 'bb' '' ) #( 'bbb' '' ) ) )
	            #( 'z=z&=f&=t&=x' #( #( '' 'f' ) #( '' 't' ) #( '' 'x' ) #( 'z' 'z' ) ) )
	            #( 'a\uD83C\uDF08&a\uD83D\uDCA9' #( #( 'a\uD83C\uDF08' '' ) #( 'a\uD83D\uDCA9' '' ) ) ) ).
	self assert: cases size equals: 8.
	^ cases
]

{ #category : 'tests - append and delete' }
WhatwgWptSearchParamsScriptTest >> testAppendEmptyStrings [

	<wpt: 'urlsearchparams-append.any.js' title: 'Append empty strings'>
	| params |
	params := WhatwgUrlSearchParams new.
	params append: '' value: ''.
	self assert: params asString equals: '='.
	params append: '' value: ''.
	self assert: params asString equals: '=&='
]

{ #category : 'tests - append and delete' }
WhatwgWptSearchParamsScriptTest >> testAppendMultiple [

	<wpt: 'urlsearchparams-append.any.js' title: 'Append multiple'>
	| params |
	params := WhatwgUrlSearchParams new.
	params append: 'first' value: 1.
	params append: 'second' value: 2.
	params append: 'third' value: ''.
	params append: 'first' value: 10.
	self assert: (params has: 'first').
	self assert: (params get: 'first') equals: '1'.
	self assert: (params get: 'second') equals: '2'.
	self assert: (params get: 'third') equals: ''.
	params append: 'first' value: 10.
	self assert: (params get: 'first') equals: '1'
]

{ #category : 'tests - append and delete' }
WhatwgWptSearchParamsScriptTest >> testAppendNull [
	"JavaScript gives the string null for null. Here nil gives the string nil."

	<wpt: 'urlsearchparams-append.any.js' title: 'Append null'>
	| params |
	params := WhatwgUrlSearchParams new.
	params append: nil value: nil.
	self assert: params asString equals: 'nil=nil'.
	params append: nil value: nil.
	self assert: params asString equals: 'nil=nil&nil=nil'
]

{ #category : 'tests - append and delete' }
WhatwgWptSearchParamsScriptTest >> testAppendSameName [

	<wpt: 'urlsearchparams-append.any.js' title: 'Append same name'>
	| params |
	params := WhatwgUrlSearchParams new.
	params append: 'a' value: 'b'.
	self assert: params asString equals: 'a=b'.
	params append: 'a' value: 'b'.
	self assert: params asString equals: 'a=b&a=b'.
	params append: 'a' value: 'c'.
	self assert: params asString equals: 'a=b&a=b&a=c'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testBasicConstruction [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Basic URLSearchParams construction'>
	self assert: WhatwgUrlSearchParams new asString equals: ''.
	self assert: (self params: '') asString equals: ''.
	self assert: (self params: 'a=b') asString equals: 'a=b'.
	self assert: (self params: 'a=b') copy asString equals: 'a=b'
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testConnectedToUrl [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'URLSearchParams connected to URL'>
	| url params |
	url := self url: 'http://www.example.com/?a=b,c'.
	params := url searchParams.
	self assert: url asString equals: 'http://www.example.com/?a=b,c'.
	self assert: params asString equals: 'a=b%2Cc'.
	params append: 'x' value: 'y'.
	self assert: url asString equals: 'http://www.example.com/?a=b%2Cc&x=y'.
	self assert: params asString equals: 'a=b%2Cc&x=y'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructWith [
	"JavaScript makes scalar values of the names before it puts them in a record, so two names can become the same one. The value of the last one stays, at the place of the first one."

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Construct with '>
	| record cases |
	record := [ :pairs |
		          | dictionary |
		          dictionary := OrderedDictionary new.
		          pairs do: [ :each | dictionary at: (self unicode: each first) put: each second ].
		          dictionary associations ].
	cases := {
		         ((record value: #( #( '+' '%C2' ) )) -> #( #( '+' '%C2' ) )).
		         ((record value: #( #( 'c' 'x' ) #( 'a' '?' ) )) -> #( #( 'c' 'x' ) #( 'a' '?' ) )).
		         ({
			          ('c' -> 'x').
			          ('a' -> '?') } -> #( #( 'c' 'x' ) #( 'a' '?' ) )).
		         ((record value: #( #( '\uD835x' '1' ) #( 'xx' '2' ) #( '\uD83Dx' '3' ) )) -> #( #( '\uFFFDx' '3' ) #( 'xx' '2' ) )).
		         ((record value: #( #( 'x\uDC53' '1' ) #( 'x\uDC5C' '2' ) #( 'x\uDC65' '3' ) )) -> #( #( 'x\uFFFD' '3' ) )).
		         ((record value: #( #( 'a\0b' '42' ) #( 'c\uD83D' '23' ) #( 'd\u1234' 'foo' ) ))
		          -> #( #( 'a\0b' '42' ) #( 'c\uFFFD' '23' ) #( 'd\u1234' 'foo' ) )) }.
	cases do: [ :each | self assert: (WhatwgUrlSearchParams withAssociations: each key) gives: each value ]
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructorRemovesOnlyOneQuestionMark [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'URLSearchParams constructor, remove only one leading "?"'>
	self assert: (self params: '??a=b') asString equals: '%3Fa=b'.
	self assert: (self params: '?') asString equals: ''.
	self assert: (self params: '??') asString equals: '%3F='
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructorRemovesQuestionMark [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'URLSearchParams constructor, remove leading "?"'>
	self assert: (self params: '?a=b') asString equals: 'a=b'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructorWithCustomIterator [
	"Any object that can enumerate associations will do."

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Custom [Symbol.iterator]'>
	self
		assert: ((WhatwgUrlSearchParams withAssociations: (Generator on: [ :generator | generator yield: 'a' -> 'b' ])) get: 'a')
		equals: 'b'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructorWithDOMException [
	"DOMException is an object whose constants JavaScript reads as names and values. A dictionary is the same thing here, and an object that has no associations is refused."

	<wpt: 'urlsearchparams-constructor.any.js' title: 'URLSearchParams constructor, DOMException as argument'>
	| constants |
	constants := OrderedDictionary newFromPairs: #( 'INDEX_SIZE_ERR' 1 'DOMSTRING_SIZE_ERR' 2 'HIERARCHY_REQUEST_ERR'
	                3 ).
	self
		assert: (WhatwgUrlSearchParams withAssociations: constants associations) asString
		equals: 'INDEX_SIZE_ERR=1&DOMSTRING_SIZE_ERR=2&HIERARCHY_REQUEST_ERR=3'.
	self should: [ WhatwgUrlSearchParams withAssociations: Object new ] raise: MessageNotUnderstood
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructorWithEmptyObject [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'URLSearchParams constructor, {} as argument'>
	self assert: (WhatwgUrlSearchParams withAssociations: Dictionary new associations) asString equals: ''
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructorWithEmptyString [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'URLSearchParams constructor, empty string as argument'>
	self assert: (self params: '') class identicalTo: WhatwgUrlSearchParams
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructorWithFormData [
	"FormData is a class of browsers, a list of names and values. A list of associations is the same thing here."

	<wpt: 'urlsearchparams-constructor.any.js' title: 'URLSearchParams constructor, FormData.'>
	| form params |
	form := OrderedCollection with: 'a' -> 'b' with: 'c' -> 'd'.
	params := WhatwgUrlSearchParams withAssociations: form.
	self assert: (params get: 'a') equals: 'b'.
	self assert: (params get: 'c') equals: 'd'.
	self deny: (params has: 'd').
	form add: 'e' -> 'f'.
	form first value: 'z'.
	self deny: (params has: 'e').
	self assert: (params get: 'a') equals: 'b'.
	params append: 'g' value: 'h'.
	self assert: form size equals: 3
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructorWithObject [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'URLSearchParams constructor, object.'>
	| seed params |
	seed := self params: 'a=b&c=d'.
	params := seed copy.
	self assert: (params get: 'a') equals: 'b'.
	self assert: (params get: 'c') equals: 'd'.
	self deny: (params has: 'd').
	seed append: 'e' value: 'f'.
	self deny: (params has: 'e').
	params append: 'g' value: 'h'.
	self deny: (seed has: 'g')
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructorWithRecordOfNonStrings [
	"The order of the names of an object belongs to JavaScript, which sorts the numbers first. A dictionary decides it here."

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Constructor with record of non-strings, in property order'>
	self
		assert: (WhatwgUrlSearchParams withAssociations: (OrderedDictionary newFromPairs: { 1. 2. 'a'. 'b' }) associations) asString
		equals: '1=2&a=b'.
	self
		assert:
		(WhatwgUrlSearchParams withAssociations: (OrderedDictionary newFromPairs: { 0. 'foo'. false. true }) associations) asString
		equals: '0=foo&false=true'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructorWithSequence [
	"JavaScript refuses a pair that has not two members. An association always has two, and another object is refused."

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Constructor with sequence of sequences of strings'>
	| params |
	self assertEmpty: (WhatwgUrlSearchParams withAssociations: #(  )).
	params := WhatwgUrlSearchParams withAssociations: {
			          ('a' -> 'b').
			          ('c' -> 'd') }.
	self assert: (params get: 'a') equals: 'b'.
	self assert: (params get: 'c') equals: 'd'.
	self should: [ WhatwgUrlSearchParams withAssociations: #( #( 1 ) ) ] raise: MessageNotUnderstood.
	self should: [ WhatwgUrlSearchParams withAssociations: #( #( 1 2 3 ) ) ] raise: MessageNotUnderstood
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructorWithSequenceOfNonStrings [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Constructor with sequence of sequences of non-strings'>
	self
		assert: (WhatwgUrlSearchParams withAssociations: {
					 (1 -> 2).
					 ('a' -> 'b') }) asString
		equals: '1=2&a=b'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructorWithString [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'URLSearchParams constructor, string.'>
	| params |
	params := self params: 'a=b'.
	self assert: (params has: 'a').
	self deny: (params has: 'b').
	params := self params: 'a=b&c'.
	self assert: (params has: 'a').
	self assert: (params has: 'c').
	params := self params: '&a&&& &&&&&a+b=& c&m%c3%b8%c3%b8'.
	self assert: (params has: 'a').
	self assert: (params has: 'a b').
	self assert: (params has: ' ').
	self deny: (params has: 'c').
	self assert: (params has: ' c').
	self assert: (params has: (self unicode: 'm\u00F8\u00F8')).
	params := self params: 'id=0&value=%'.
	self assert: (params has: 'id').
	self assert: (params has: 'value').
	self assert: (params get: 'id') equals: '0'.
	self assert: (params get: 'value') equals: '%'.
	self assert: ((self params: 'b=%2sf%2a') get: 'b') equals: '%2sf*'.
	self assert: ((self params: 'b=%2%2af%2a') get: 'b') equals: '%2*f*'.
	self assert: ((self params: 'b=%%2a') get: 'b') equals: '%*'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testConstructorWithoutArguments [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'URLSearchParams constructor, no arguments'>
	self assert: WhatwgUrlSearchParams new asString equals: ''
]

{ #category : 'tests - append and delete' }
WhatwgWptSearchParamsScriptTest >> testDeleteBasics [
	"The two last ones are null and undefined in JavaScript: an argument that is no string."

	<wpt: 'urlsearchparams-delete.any.js' title: 'Delete basics'>
	self
		assert: ((self params: 'a=b&c=d')
				 delete: 'a';
				 yourself) asString
		equals: 'c=d'.
	self
		assert: ((self params: 'a=a&b=b&a=a&c=c')
				 delete: 'a';
				 yourself) asString
		equals: 'b=b&c=c'.
	self
		assert: ((self params: 'a=a&=&b=b&c=c')
				 delete: '';
				 yourself) asString
		equals: 'a=a&b=b&c=c'.
	self
		assert: ((self params: 'a=a&nil=nil&b=b')
				 delete: nil;
				 yourself) asString
		equals: 'a=a&b=b'.
	self
		assert: ((self params: 'a=a&undefined=undefined&b=b')
				 delete: #undefined;
				 yourself) asString
		equals: 'a=a&b=b'
]

{ #category : 'tests - iteration' }
WhatwgWptSearchParamsScriptTest >> testDeleteCurrentDuringIteration [

	<wpt: 'urlsearchparams-foreach.any.js' title: 'delete current param during iteration'>
	| params seen |
	params := (self url: 'http://localhost/query?param0=0&param1=1&param2=2') searchParams.
	seen := OrderedCollection new.
	params keysAndValuesDo: [ :key :value |
			key = 'param0'
				ifTrue: [ params delete: 'param0' ]
				ifFalse: [ seen add: key -> value ] ].
	self assert: seen asArray equals: { ('param2' -> '2') }
]

{ #category : 'tests - iteration' }
WhatwgWptSearchParamsScriptTest >> testDeleteEverySeenDuringIteration [

	<wpt: 'urlsearchparams-foreach.any.js' title: 'delete every param seen during iteration'>
	| params seen |
	params := (self url: 'http://localhost/query?param0=0&param1=1&param2=2') searchParams.
	seen := OrderedCollection new.
	params keysAndValuesDo: [ :key :value |
			seen add: key.
			params delete: key ].
	self assert: seen asArray equals: #( 'param0' 'param2' ).
	self assert: params asString equals: 'param1=1'
]

{ #category : 'tests - iteration' }
WhatwgWptSearchParamsScriptTest >> testDeleteNextDuringIteration [

	<wpt: 'urlsearchparams-foreach.any.js' title: 'delete next param during iteration'>
	| params seen |
	params := (self url: 'http://localhost/query?param0=0&param1=1&param2=2') searchParams.
	seen := OrderedCollection new.
	params keysAndValuesDo: [ :key :value |
			key = 'param0' ifTrue: [ params delete: 'param1' ].
			seen add: key -> value ].
	self assert: seen asArray equals: {
			('param0' -> '0').
			('param2' -> '2') }
]

{ #category : 'tests - append and delete' }
WhatwgWptSearchParamsScriptTest >> testDeleteWithTwoArguments [

	<wpt: 'urlsearchparams-delete.any.js' title: 'Two-argument delete()'>
	| params |
	params := WhatwgUrlSearchParams new.
	params append: 'a' value: 'b'.
	params append: 'a' value: 'c'.
	params append: 'a' value: 'd'.
	params delete: 'a' value: 'c'.
	self assert: params asString equals: 'a=b&a=d'
]

{ #category : 'tests - append and delete' }
WhatwgWptSearchParamsScriptTest >> testDeleteWithTwoArgumentsAndUndefined [
	"undefined as the second argument is the message with one argument here."

	<wpt: 'urlsearchparams-delete.any.js' title: 'Two-argument delete() respects undefined as second arg'>
	| params |
	params := WhatwgUrlSearchParams new.
	params append: 'a' value: 'b'.
	params append: 'a' value: 'c'.
	params append: 'b' value: 'c'.
	params append: 'b' value: 'd'.
	params delete: 'b' value: 'c'.
	params delete: 'a'.
	self assert: params asString equals: 'b=d'
]

{ #category : 'tests - append and delete' }
WhatwgWptSearchParamsScriptTest >> testDeletingAllRemovesQuestionMark [

	<wpt: 'urlsearchparams-delete.any.js' title: 'Deleting all params removes ? from URL'>
	| url |
	url := self url: 'http://example.com/?param1&param2'.
	url searchParams delete: 'param1'.
	url searchParams delete: 'param2'.
	self assert: url href equals: 'http://example.com/'.
	self assert: url search equals: ''
]

{ #category : 'tests - append and delete' }
WhatwgWptSearchParamsScriptTest >> testDeletingAppendedMultiple [

	<wpt: 'urlsearchparams-delete.any.js' title: 'Deleting appended multiple'>
	| params |
	params := WhatwgUrlSearchParams new.
	params append: 'first' value: 1.
	self assert: (params has: 'first').
	self assert: (params get: 'first') equals: '1'.
	params delete: 'first'.
	self deny: (params has: 'first').
	params append: 'first' value: 1.
	params append: 'first' value: 10.
	params delete: 'first'.
	self deny: (params has: 'first')
]

{ #category : 'tests - iteration' }
WhatwgWptSearchParamsScriptTest >> testForEachCheck [

	<wpt: 'urlsearchparams-foreach.any.js' title: 'ForEach Check'>
	| keys values |
	keys := OrderedCollection new.
	values := OrderedCollection new.
	(self params: 'a=1&b=2&c=3') keysAndValuesDo: [ :key :value |
			keys add: key.
			values add: value ].
	self assert: keys asArray equals: #( 'a' 'b' 'c' ).
	self assert: values asArray equals: #( '1' '2' '3' )
]

{ #category : 'tests - iteration' }
WhatwgWptSearchParamsScriptTest >> testForEachOfEmpty [

	<wpt: 'urlsearchparams-foreach.any.js' title: 'empty'>
	(self url: 'http://a.b/c') searchParams keysAndValuesDo: [ :key :value | self fail: key ]
]

{ #category : 'tests - iteration' }
WhatwgWptSearchParamsScriptTest >> testForEachPassesTheObject [
	"JavaScript gives the object to the function as a third argument. A block sees it without that, so this looks that the block runs."

	<wpt: 'urlsearchparams-foreach.any.js' title: 'ForEach passes the URLSearchParams object'>
	| params |
	params := self params: 'a=1'.
	params keysAndValuesDo: [ :key :value | self assert: (params get: key) equals: value ]
]

{ #category : 'tests - iteration' }
WhatwgWptSearchParamsScriptTest >> testForOfCheck [

	<wpt: 'urlsearchparams-foreach.any.js' title: 'For-of Check'>
	| url seen |
	url := self url: 'http://a.b/c?a=1&b=2&c=3&d=4'.
	seen := OrderedCollection new.
	url searchParams keysAndValuesDo: [ :key :value |
			url search: 'x=1&y=2&z=3'.
			seen add: key -> value ].
	self assert: seen asArray equals: {
			('a' -> '1').
			('y' -> '2').
			('z' -> '3') }
]

{ #category : 'tests - reading' }
WhatwgWptSearchParamsScriptTest >> testGetAllBasics [

	<wpt: 'urlsearchparams-getall.any.js' title: 'getAll() basics'>
	| params |
	params := self params: 'a=b&c=d'.
	self assert: (params getAll: 'a') equals: #( 'b' ).
	self assert: (params getAll: 'c') equals: #( 'd' ).
	self assert: (params getAll: 'e') equals: #(  ).
	self assert: ((self params: 'a=b&c=d&a=e') getAll: 'a') equals: #( 'b' 'e' ).
	self assert: ((self params: '=b&c=d') getAll: '') equals: #( 'b' ).
	self assert: ((self params: 'a=&c=d&a=e') getAll: 'a') equals: #( '' 'e' )
]

{ #category : 'tests - reading' }
WhatwgWptSearchParamsScriptTest >> testGetAllMultiples [

	<wpt: 'urlsearchparams-getall.any.js' title: 'getAll() multiples'>
	| params |
	params := self params: 'a=1&a=2&a=3&a'.
	self assert: (params has: 'a').
	self assert: (params getAll: 'a') equals: #( '1' '2' '3' '' ).
	params set: 'a' value: 'one'.
	self assert: (params get: 'a') equals: 'one'.
	self assert: (params getAll: 'a') equals: #( 'one' )
]

{ #category : 'tests - reading' }
WhatwgWptSearchParamsScriptTest >> testGetBasics [

	<wpt: 'urlsearchparams-get.any.js' title: 'Get basics'>
	| params |
	params := self params: 'a=b&c=d'.
	self assert: (params get: 'a') equals: 'b'.
	self assert: (params get: 'c') equals: 'd'.
	self assert: (params get: 'e') isNil.
	self assert: ((self params: 'a=b&c=d&a=e') get: 'a') equals: 'b'.
	self assert: ((self params: '=b&c=d') get: '') equals: 'b'.
	self assert: ((self params: 'a=&c=d&a=e') get: 'a') equals: ''
]

{ #category : 'tests - reading' }
WhatwgWptSearchParamsScriptTest >> testHasBasics [
	"The last one is null in JavaScript."

	<wpt: 'urlsearchparams-has.any.js' title: 'Has basics'>
	| params |
	params := self params: 'a=b&c=d'.
	self assert: (params has: 'a').
	self assert: (params has: 'c').
	self deny: (params has: 'e').
	self assert: ((self params: 'a=b&c=d&a=e') has: 'a').
	self assert: ((self params: '=b&c=d') has: '').
	self assert: ((self params: 'nil=a') has: nil)
]

{ #category : 'tests - reading' }
WhatwgWptSearchParamsScriptTest >> testHasFollowingDelete [

	<wpt: 'urlsearchparams-has.any.js' title: 'has() following delete()'>
	| params |
	params := self params: 'a=b&c=d&&'.
	params append: 'first' value: 1.
	params append: 'first' value: 2.
	self assert: (params has: 'a').
	self assert: (params has: 'c').
	self assert: (params has: 'first').
	self deny: (params has: 'd').
	params delete: 'first'.
	self deny: (params has: 'first')
]

{ #category : 'tests - reading' }
WhatwgWptSearchParamsScriptTest >> testHasWithTwoArguments [

	<wpt: 'urlsearchparams-has.any.js' title: 'Two-argument has()'>
	| params |
	params := self params: 'a=b&a=d&c&e&'.
	self assert: (params has: 'a' value: 'b').
	self deny: (params has: 'a' value: 'c').
	self assert: (params has: 'a' value: 'd').
	self assert: (params has: 'e' value: '').
	params append: 'first' value: nil.
	self deny: (params has: 'first' value: '').
	self assert: (params has: 'first' value: 'nil').
	params delete: 'a' value: 'b'.
	self assert: (params has: 'a' value: 'd')
]

{ #category : 'tests - reading' }
WhatwgWptSearchParamsScriptTest >> testHasWithTwoArgumentsAndUndefined [
	"undefined as the second argument is the message with one argument here."

	<wpt: 'urlsearchparams-has.any.js' title: 'Two-argument has() respects undefined as second arg'>
	| params |
	params := self params: 'a=b&a=d&c&e&'.
	self assert: (params has: 'a' value: 'b').
	self deny: (params has: 'a' value: 'c').
	self assert: (params has: 'a' value: 'd').
	self assert: (params has: 'a')
]

{ #category : 'tests - iteration' }
WhatwgWptSearchParamsScriptTest >> testKeysValuesAndEntries [

	<wpt: 'urlsearchparams-foreach.any.js' title: 'keys(), values() and entries()'>
	| params |
	params := self params: 'a=1&b=2&c=3'.
	self assert: params keys equals: #( 'a' 'b' 'c' ).
	self assert: params values equals: #( '1' '2' '3' ).
	self assert: params associations equals: {
			('a' -> '1').
			('b' -> '2').
			('c' -> '3') }
]

{ #category : 'tests - reading' }
WhatwgWptSearchParamsScriptTest >> testMoreGetBasics [

	<wpt: 'urlsearchparams-get.any.js' title: 'More get() basics'>
	| params |
	params := self params: 'first=second&third&&'.
	self assert: (params has: 'first').
	self assert: (params get: 'first') equals: 'second'.
	self assert: (params get: 'third') equals: ''.
	self assert: (params get: 'fourth') isNil
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testNoNewlineNormalization [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'URLSearchParams must not do newline normalization'>
	| params |
	params := (self url: 'http://www.example.com/') searchParams.
	params append: (self unicode: 'a\u000Ab') value: (self unicode: 'c\u000Dd').
	params append: (self unicode: 'e\u000A\u000Df') value: (self unicode: 'g\u000D\u000Ah').
	self assert: params asString equals: 'a%0Ab=c%0Dd&e%0A%0Df=g%0D%0Ah'
]

{ #category : 'tests - append and delete' }
WhatwgWptSearchParamsScriptTest >> testOpaquePathWithTrailingSpaces [

	<wpt: 'urlsearchparams-delete.any.js' title: 'Changing the query of a URL with an opaque path with trailing spaces'>
	| url |
	url := self url: 'data:space    ?test'.
	self assert: (url searchParams has: 'test').
	url searchParams delete: 'test'.
	self deny: (url searchParams has: 'test').
	self assert: url search equals: ''.
	self assert: url pathname equals: 'space   %20'.
	self assert: url href equals: 'data:space   %20'
]

{ #category : 'tests - append and delete' }
WhatwgWptSearchParamsScriptTest >> testOpaquePathWithTrailingSpacesAndFragment [

	<wpt: 'urlsearchparams-delete.any.js' title:
	'Changing the query of a URL with an opaque path with trailing spaces and a fragment'>
	| url |
	url := self url: 'data:space    ?test#test'.
	url searchParams delete: 'test'.
	self assert: url search equals: ''.
	self assert: url pathname equals: 'space   %20'.
	self assert: url href equals: 'data:space   %20#test'
]

{ #category : 'tests - set and sort' }
WhatwgWptSearchParamsScriptTest >> testParseAndSort [

	<wpt: 'urlsearchparams-sort.any.js' title: 'Parse and sort: '>
	self sortCases do: [ :each |
			| params |
			params := self params: (self utf16: each first).
			params sort.
			self assert: params gives: each second ]
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testParseCompositionSymbol [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Parse \u2384'>
	self assert: ((self params: (self unicode: 'a=b\u2384')) get: 'a') equals: (self unicode: 'b\u2384').
	self assert: ((self params: (self unicode: 'a\u2384b=c')) get: (self unicode: 'a\u2384b')) equals: 'c'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testParseEncodedCompositionSymbol [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Parse %e2%8e%84'>
	self assert: ((self params: 'a=b%e2%8e%84') get: 'a') equals: (self unicode: 'b\u2384').
	self assert: ((self params: 'a%e2%8e%84b=c') get: (self unicode: 'a\u2384b')) equals: 'c'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testParseEncodedPlus [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Parse encoded +'>
	| params |
	params := WhatwgUrlSearchParams new.
	params set: 'query' value: '+15555555555'.
	self assert: params asString equals: 'query=%2B15555555555'.
	self assert: (params get: 'query') equals: '+15555555555'.
	self assert: ((self params: params asString) get: 'query') equals: '+15555555555'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testParseEncodedSurrogatePair [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Parse %f0%9f%92%a9'>
	self assert: ((self params: 'a=b%f0%9f%92%a9c') get: 'a') equals: (self unicode: 'b\uD83D\uDCA9c').
	self assert: ((self params: 'a%f0%9f%92%a9b=c') get: (self unicode: 'a\uD83D\uDCA9b')) equals: 'c'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testParseEquals [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Parse ='>
	| params |
	params := self params: '='.
	self assert: (params has: '').
	self assert: (params get: '') equals: ''.
	self assert: params asString equals: '='
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testParseNull [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Parse \\0'>
	self assert: ((self params: (self unicode: 'a=b\0c')) get: 'a') equals: (self unicode: 'b\0c').
	self assert: ((self params: (self unicode: 'a\0b=c')) get: (self unicode: 'a\0b')) equals: 'c'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testParsePercent00 [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Parse %00'>
	self assert: ((self params: 'a=b%00c') get: 'a') equals: (self unicode: 'b\0c').
	self assert: ((self params: 'a%00b=c') get: (self unicode: 'a\0b')) equals: 'c'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testParsePercent20 [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Parse %20'>
	self assert: ((self params: 'a=b%20c') get: 'a') equals: 'b c'.
	self assert: ((self params: 'a%20b=c') get: 'a b') equals: 'c'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testParsePercent2B [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Parse %2B'>
	self assert: ((self params: 'a=b%2Bc') get: 'a') equals: 'b+c'.
	self assert: ((self params: 'a%2Bb=c') get: 'a+b') equals: 'c'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testParsePlus [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Parse +'>
	self assert: ((self params: 'a=b+c') get: 'a') equals: 'b c'.
	self assert: ((self params: 'a+b=c') get: 'a b') equals: 'c'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testParseSpace [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Parse space'>
	self assert: ((self params: 'a=b c') get: 'a') equals: 'b c'.
	self assert: ((self params: 'a b=c') get: 'a b') equals: 'c'
]

{ #category : 'tests - constructor' }
WhatwgWptSearchParamsScriptTest >> testParseSurrogatePair [

	<wpt: 'urlsearchparams-constructor.any.js' title: 'Parse \uD83D\uDCA9'>
	self assert: ((self params: (self utf16: 'a=b\uD83D\uDCA9c')) get: 'a') equals: (self unicode: 'b\uD83D\uDCA9c').
	self assert: ((self params: (self utf16: 'a\uD83D\uDCA9b=c')) get: (self utf16: 'a\uD83D\uDCA9b')) equals: 'c'
]

{ #category : 'tests - append and delete' }
WhatwgWptSearchParamsScriptTest >> testRemovingNonExistentRemovesQuestionMark [

	<wpt: 'urlsearchparams-delete.any.js' title: 'Removing non-existent param removes ? from URL'>
	| url |
	url := self url: 'http://example.com/?'.
	url searchParams delete: 'param1'.
	self assert: url href equals: 'http://example.com/'.
	self assert: url search equals: ''
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testSerializeAmpersand [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'Serialize &'>
	self assertAppending: #( #( '&' 'a' ) #( 'b' '&' ) ) gives: #( '%26=a' '%26=a&b=%26' )
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testSerializeEmptyName [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'Serialize empty name'>
	self assertAppending: #( #( '' 'b' ) #( '' 'b' ) ) gives: #( '=b' '=b&=b' )
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testSerializeEmptyNameAndValue [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'Serialize empty name and value'>
	self assertAppending: #( #( '' '' ) #( '' '' ) ) gives: #( '=' '=&=' )
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testSerializeEmptyValue [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'Serialize empty value'>
	self
		assertAppending: #( #( 'a' '' ) #( 'a' '' ) #( '' 'b' ) #( '' '' ) #( '' '' ) )
		gives: #( 'a=' 'a=&a=' 'a=&a=&=b' 'a=&a=&=b&=' 'a=&a=&=b&=&=' )
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testSerializeEquals [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'Serialize ='>
	self assertAppending: #( #( '=' 'a' ) #( 'b' '=' ) ) gives: #( '%3D=a' '%3D=a&b=%3D' )
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testSerializeFirst256CodePoints [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'Serialize U+0000 to U+00FF'>
	0 to: 255 do: [ :codePoint |
			| character expected params |
			character := Character value: codePoint.
			expected := String streamContents: [ :out |
					            codePoint = 32
						            ifTrue: [ out nextPut: $+ ]
						            ifFalse: [
								            ('*-._' includes: character) | (codePoint < 128 and: [ character isAlphaNumeric ])
									            ifTrue: [ out nextPut: character ]
									            ifFalse: [
											            (ZnUTF8Encoder new encodeString: character asString) do: [ :byte |
													            out nextPut: $%.
													            byte
														            printOn: out
														            base: 16
														            length: 2
														            padded: true ] ] ] ].
			params := WhatwgUrlSearchParams new.
			params append: character asString value: character asString.
			self assert: params asString equals: expected , '=' , expected ]
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testSerializeNull [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'Serialize \\0'>
	self assertSerializing: (self unicode: '\0') gives: '%00'
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testSerializePercent [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'Serialize %'>
	self assertSerializing: '%' gives: '%25'.
	self assert: (self params: 'id=0&value=%') asString equals: 'id=0&value=%25'
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testSerializePlus [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'Serialize +'>
	self assertSerializing: '+' gives: '%2B'
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testSerializePunctuationThatStays [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'Serialize *-._'>
	self assertAppending: #( #( 'a' '*-._' ) ) gives: #( 'a=*-._' ).
	self assertAppending: #( #( '*-._' 'c' ) ) gives: #( '*-._=c' )
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testSerializeSpace [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'Serialize space'>
	self assertSerializing: ' ' gives: '+'
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testSerializeSurrogatePair [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'Serialize \uD83D\uDCA9'>
	self assertSerializing: (self utf16: '\uD83D\uDCA9') gives: '%F0%9F%92%A9'
]

{ #category : 'tests - set and sort' }
WhatwgWptSearchParamsScriptTest >> testSet [

	<wpt: 'urlsearchparams-set.any.js' title: 'URLSearchParams.set'>
	| params |
	params := self params: 'a=1&a=2&a=3'.
	self assert: (params has: 'a').
	self assert: (params get: 'a') equals: '1'.
	params set: 'first' value: 4.
	self assert: (params has: 'a').
	self assert: (params get: 'a') equals: '1'.
	params set: 'a' value: 4.
	self assert: (params has: 'a').
	self assert: (params get: 'a') equals: '4'
]

{ #category : 'tests - set and sort' }
WhatwgWptSearchParamsScriptTest >> testSetBasics [

	<wpt: 'urlsearchparams-set.any.js' title: 'Set basics'>
	| params |
	params := self params: 'a=b&c=d'.
	params set: 'a' value: 'B'.
	self assert: params asString equals: 'a=B&c=d'.
	params := self params: 'a=b&c=d&a=e'.
	params set: 'a' value: 'B'.
	self assert: params asString equals: 'a=B&c=d'.
	params set: 'e' value: 'f'.
	self assert: params asString equals: 'a=B&c=d&e=f'
]

{ #category : 'tests - reading' }
WhatwgWptSearchParamsScriptTest >> testSizeAndAddition [

	<wpt: 'urlsearchparams-size.any.js' title: 'URLSearchParams''s size and addition'>
	| params |
	params := self params: 'a=1&b=2&a=3'.
	self assert: params size equals: 3.
	params append: 'b' value: '4'.
	self assert: params size equals: 4
]

{ #category : 'tests - reading' }
WhatwgWptSearchParamsScriptTest >> testSizeAndDeletion [

	<wpt: 'urlsearchparams-size.any.js' title: 'URLSearchParams''s size and deletion'>
	| params |
	params := self params: 'a=1&b=2&a=3'.
	self assert: params size equals: 3.
	params delete: 'a'.
	self assert: params size equals: 1
]

{ #category : 'tests - reading' }
WhatwgWptSearchParamsScriptTest >> testSizeFromUrl [

	<wpt: 'urlsearchparams-size.any.js' title: 'URLSearchParams''s size when obtained from a URL'>
	| url |
	url := self url: 'http://localhost/query?a=1&b=2&a=3'.
	self assert: url searchParams size equals: 3.
	url searchParams delete: 'a'.
	self assert: url searchParams size equals: 1.
	url searchParams append: 'b' value: 4.
	self assert: url searchParams size equals: 2
]

{ #category : 'tests - reading' }
WhatwgWptSearchParamsScriptTest >> testSizeFromUrlAndSearch [

	<wpt: 'urlsearchparams-size.any.js' title: 'URLSearchParams''s size when obtained from a URL and using .search'>
	| url |
	url := self url: 'http://localhost/query?a=1&b=2&a=3'.
	self assert: url searchParams size equals: 3.
	url search: '?'.
	self assertEmpty: url searchParams
]

{ #category : 'tests - set and sort' }
WhatwgWptSearchParamsScriptTest >> testSortingRemovesQuestionMark [

	<wpt: 'urlsearchparams-sort.any.js' title: 'Sorting non-existent params removes ? from URL'>
	| url |
	url := self url: 'http://example.com/?'.
	url searchParams sort.
	self assert: url href equals: 'http://example.com/'.
	self assert: url search equals: ''
]

{ #category : 'tests - stringifier' }
WhatwgWptSearchParamsScriptTest >> testStringifier [

	<wpt: 'urlsearchparams-stringifier.any.js' title: 'URLSearchParams.toString'>
	#( #( 'a=b&c=d&&e&&' 'a=b&c=d&e=' ) #( 'a = b &a=b&c=d%20' 'a+=+b+&a=b&c=d+' ) #( 'a=&a=b' 'a=&a=b' ) #( 'b=%2sf%2a' 'b=%252sf*' )
	   #( 'b=%2%2af%2a' 'b=%252*f*' ) #( 'b=%%2a' 'b=%25*' ) ) do: [ :each |
		self assert: (self params: each first) asString equals: each second ]
]

{ #category : 'tests - set and sort' }
WhatwgWptSearchParamsScriptTest >> testUrlParseAndSort [

	<wpt: 'urlsearchparams-sort.any.js' title: 'URL parse and sort: '>
	self sortCases do: [ :each |
			| url |
			url := WhatwgUrl fromString: '?' , (self utf16: each first) base: 'https://example/'.
			url searchParams sort.
			self assert: (self params: url search) gives: each second ]
]

{ #category : 'tests - of an address' }
WhatwgWptSearchParamsScriptTest >> testUrlSearchParamsGetter [

	<wpt: 'url-searchparams.any.js' title: 'URL.searchParams getter'>
	| url |
	url := self url: 'http://example.org/?a=b'.
	self assert: url searchParams identicalTo: url searchParams
]

{ #category : 'tests - of an address' }
WhatwgWptSearchParamsScriptTest >> testUrlSearchParamsHasNoSetter [

	<wpt: 'url-searchparams.any.js' title: 'URL.searchParams setter, invalid values'>
	self deny: (WhatwgUrl canUnderstand: #searchParams:)
]

{ #category : 'tests - of an address' }
WhatwgWptSearchParamsScriptTest >> testUrlSearchParamsPropagation [

	<wpt: 'url-searchparams.any.js' title: 'URL.searchParams and URL.search setters, update propagation'>
	| url params |
	url := self url: 'http://example.org/file?a=b&c=d'.
	params := url searchParams.
	self assert: url search equals: '?a=b&c=d'.
	self assert: params asString equals: 'a=b&c=d'.
	url search: 'e=f&g=h'.
	self assert: url search equals: '?e=f&g=h'.
	self assert: params asString equals: 'e=f&g=h'.
	url search: '?e=f&g=h'.
	self assert: url search equals: '?e=f&g=h'.
	self assert: params asString equals: 'e=f&g=h'.
	params append: 'i' value: ' j '.
	self assert: url search equals: '?e=f&g=h&i=+j+'.
	self assert: url searchParams asString equals: 'e=f&g=h&i=+j+'.
	self assert: (params get: 'i') equals: ' j '.
	params set: 'e' value: 'updated'.
	self assert: url search equals: '?e=updated&g=h&i=+j+'.
	self assert: (params get: 'e') equals: 'updated'.
	url := self url: 'http://example.org/file??a=b&c=d'.
	self assert: url search equals: '??a=b&c=d'.
	self assert: url searchParams asString equals: '%3Fa=b&c=d'.
	url href: 'http://example.org/file??a=b'.
	self assert: url search equals: '??a=b'.
	self assert: url searchParams asString equals: '%3Fa=b'
]

{ #category : 'tests - of an address' }
WhatwgWptSearchParamsScriptTest >> testUrlSearchParamsUpdatingAndClearing [

	<wpt: 'url-searchparams.any.js' title: 'URL.searchParams updating, clearing'>
	| url params |
	url := self url: 'http://example.org/?a=b'.
	params := url searchParams.
	self assert: params asString equals: 'a=b'.
	params set: 'a' value: 'b'.
	self assert: url searchParams asString equals: 'a=b'.
	self assert: url search equals: '?a=b'.
	url search: ''.
	self assert: url searchParams asString equals: ''.
	self assert: url search equals: ''.
	self assert: params asString equals: ''
]

{ #category : 'tests - parser' }
WhatwgWptSearchParamsScriptTest >> testUrlencodedParser [

	<wpt: 'urlencoded-parser.any.js' title: 'URLSearchParams constructed with: '>
	self parserCases do: [ :each | self assert: (self params: (self unicode: each first)) gives: each second ]
]

{ #category : 'tests - parser' }
WhatwgWptSearchParamsScriptTest >> testUrlencodedParserInRequest [
	"There is no class Request here. Its method formData() reads the bytes of the body."

	<wpt: 'urlencoded-parser.any.js' title: 'request.formData() with input: '>
	self assertParsingBytes
]

{ #category : 'tests - parser' }
WhatwgWptSearchParamsScriptTest >> testUrlencodedParserInResponse [

	<wpt: 'urlencoded-parser.any.js' title: 'response.formData() with input: '>
	self assertParsingBytes
]
