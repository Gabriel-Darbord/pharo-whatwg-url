"
I am the query of an address as a list of names and values: the class URLSearchParams of the standard. A name can come several times, and the order counts.

```
(WhatwgUrlSearchParams fromString: 'a=1&b=2&a=3') getAll: 'a' >>> #('1' '3')
```
```
(WhatwgUrlSearchParams fromString: '?q=a+b%26c') get: 'q' >>> 'a b&c'
```

When I come from WhatwgUrl>>#searchParams, the address changes with me, and I change with it.

```
| url | url := WhatwgUrl fromString: 'https://example.org/?a=1'. url searchParams append: 'b' value: 'é &'. url asString >>> 'https://example.org/?a=1&b=%C3%A9+%26'
```

I write application/x-www-form-urlencoded, which encodes more characters than an address does. So a change of mine can write the whole query in another way: a space that was %20 is a + then.

#get: answers nil for a name that is not there. #size counts the pairs.
"
Class {
	#name : 'WhatwgUrlSearchParams',
	#superclass : 'Object',
	#instVars : [
		'pairs',
		'url'
	],
	#category : 'WhatwgUrl-Core-Search params',
	#package : 'WhatwgUrl-Core',
	#tag : 'Search params'
}

{ #category : 'instance creation' }
WhatwgUrlSearchParams class >> fromString: aString [
	"Standard, the constructor with a string, which can begin with a ?."

	^ self withAssociations: (WhatwgFormUrlencoded parse: (aString withoutPrefix: '?'))
]

{ #category : 'instance creation' }
WhatwgUrlSearchParams class >> on: aUrl [
	"Use WhatwgUrl>>#searchParams."

	^ self new
		  setUrl: aUrl;
		  yourself
]

{ #category : 'instance creation' }
WhatwgUrlSearchParams class >> withAssociations: associations [
	"Standard, the constructor with a sequence of pairs. aDictionary associations gives them too."

	^ self new
		  setAssociations: associations;
		  yourself
]

{ #category : 'comparing' }
WhatwgUrlSearchParams >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ self associations = anObject associations ]
]

{ #category : 'changing' }
WhatwgUrlSearchParams >> append: name value: value [
	"Standard, append(name, value)."

	pairs add: (self pair: name with: value).
	self update
]

{ #category : 'converting' }
WhatwgUrlSearchParams >> asString [
	"Standard, the stringification behavior: application/x-www-form-urlencoded, without a ?."

	^ WhatwgFormUrlencoded serialize: pairs
]

{ #category : 'accessing' }
WhatwgUrlSearchParams >> associations [
	"Answer copies of the pairs."

	^ pairs collect: [ :each | each copy ] as: Array
]

{ #category : 'changing' }
WhatwgUrlSearchParams >> delete: name [
	"Standard, delete(name): remove all the pairs that have name."

	| key |
	key := self scalarValueString: name.
	pairs removeAllSuchThat: [ :each | each key = key ].
	self update
]

{ #category : 'changing' }
WhatwgUrlSearchParams >> delete: name value: value [
	"Standard, delete(name, value)."

	| pair |
	pair := self pair: name with: value.
	pairs removeAllSuchThat: [ :each | each = pair ].
	self update
]

{ #category : 'accessing' }
WhatwgUrlSearchParams >> get: name [
	"Standard, get(name): answer the first value of name, or nil."

	^ self get: name ifAbsent: [ nil ]
]

{ #category : 'accessing' }
WhatwgUrlSearchParams >> get: name ifAbsent: aBlock [

	| key |
	key := self scalarValueString: name.
	^ pairs detect: [ :each | each key = key ] ifFound: [ :each | each value ] ifNone: aBlock
]

{ #category : 'accessing' }
WhatwgUrlSearchParams >> getAll: name [
	"Standard, getAll(name): answer all the values of name, in their order."

	| key |
	key := self scalarValueString: name.
	^ Array streamContents: [ :out | pairs do: [ :each | each key = key ifTrue: [ out nextPut: each value ] ] ]
]

{ #category : 'testing' }
WhatwgUrlSearchParams >> has: name [
	"Standard, has(name)."

	| key |
	key := self scalarValueString: name.
	^ pairs anySatisfy: [ :each | each key = key ]
]

{ #category : 'testing' }
WhatwgUrlSearchParams >> has: name value: value [
	"Standard, has(name, value)."

	^ pairs includes: (self pair: name with: value)
]

{ #category : 'comparing' }
WhatwgUrlSearchParams >> hash [

	^ self associations hash
]

{ #category : 'initialization' }
WhatwgUrlSearchParams >> initialize [

	super initialize.
	pairs := OrderedCollection new
]

{ #category : 'testing' }
WhatwgUrlSearchParams >> isEmpty [

	^ pairs isEmpty
]

{ #category : 'private' }
WhatwgUrlSearchParams >> isName: aString before: anotherString [
	"Infra Standard, code unit less than: compare as UTF-16 does. There, a code point above U+FFFF is a pair of surrogates, which comes before U+E000."

	1 to: (aString size min: anotherString size) do: [ :index |
			| a b |
			a := (aString at: index) asInteger.
			b := (anotherString at: index) asInteger.
			a = b ifFalse: [
					a > 16rFFFF = (b > 16rFFFF) ifTrue: [ ^ a < b ].
					^ (a > 16rFFFF
						   ifTrue: [ 16rD800 ]
						   ifFalse: [ a ]) < (b > 16rFFFF
						   ifTrue: [ 16rD800 ]
						   ifFalse: [ b ]) ] ].
	^ aString size < anotherString size
]

{ #category : 'accessing' }
WhatwgUrlSearchParams >> keys [
	"Standard, keys(): a name comes as many times as it has values."

	^ pairs collect: [ :each | each key ] as: Array
]

{ #category : 'enumerating' }
WhatwgUrlSearchParams >> keysAndValuesDo: aBlock [
	"Standard, forEach(callback) and the iteration of the standard: a pair that aBlock adds comes too, and after a pair that it removes, the next one moves to its place."

	| index |
	index := 1.
	[ index <= pairs size ] whileTrue: [
			| pair |
			pair := pairs at: index.
			aBlock value: pair key value: pair value.
			index := index + 1 ]
]

{ #category : 'private' }
WhatwgUrlSearchParams >> pair: name with: value [

	^ (self scalarValueString: name) -> (self scalarValueString: value)
]

{ #category : 'copying' }
WhatwgUrlSearchParams >> postCopy [
	"The copy belongs to no address."

	super postCopy.
	url := nil.
	pairs := pairs collect: [ :each | each copy ]
]

{ #category : 'printing' }
WhatwgUrlSearchParams >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPut: $(;
		nextPutAll: self asString;
		nextPut: $)
]

{ #category : 'private' }
WhatwgUrlSearchParams >> scalarValueString: anObject [
	"The standard takes strings without surrogates. A number or a symbol is good too."

	^ WhatwgUtf8Encoding scalarValueString: anObject asString
]

{ #category : 'changing' }
WhatwgUrlSearchParams >> set: name value: value [
	"Standard, set(name, value): change the first pair that has name, and remove the others. Without one, add a pair at the end."

	| pair first |
	pair := self pair: name with: value.
	first := pairs detect: [ :each | each key = pair key ] ifNone: [ ^ self append: name value: value ].
	first value: pair value.
	pairs removeAllSuchThat: [ :each | each ~~ first and: [ each key = pair key ] ].
	self update
]

{ #category : 'initialization' }
WhatwgUrlSearchParams >> setAssociations: associations [

	associations do: [ :each | pairs add: (self pair: each key with: each value) ]
]

{ #category : 'initialization' }
WhatwgUrlSearchParams >> setUrl: aUrl [

	url := aUrl.
	self updateFromUrl
]

{ #category : 'accessing' }
WhatwgUrlSearchParams >> size [
	"Standard, the size getter: the number of pairs."

	^ pairs size
]

{ #category : 'changing' }
WhatwgUrlSearchParams >> sort [
	"Standard, sort(): sort by name, in the order of JavaScript. Pairs with the same name stay in their order."

	pairs sort: [ :a :b | (self isName: b key before: a key) not ].
	self update
]

{ #category : 'private' }
WhatwgUrlSearchParams >> update [
	"Standard, update a URLSearchParams object: an empty list leaves no query."

	url ifNil: [ ^ self ].
	url setQuery: (pairs ifNotEmpty: [ self asString ] ifEmpty: [ nil ])
]

{ #category : 'private' }
WhatwgUrlSearchParams >> updateFromUrl [
	"The query of my address has changed."

	pairs := WhatwgFormUrlencoded parse: (url query ifNil: [ '' ])
]

{ #category : 'accessing' }
WhatwgUrlSearchParams >> values [

	^ pairs collect: [ :each | each value ] as: Array
]
