"
I am a pattern for addresses, as the URL Pattern Standard defines them. A browser and a server that use the same pattern agree on what matches, and on the text of each group.

I have one pattern for each of the eight components of an address: protocol, username, password, hostname, port, pathname, search and hash.

```
(WhatwgUrlPattern from: 'https://example.com/users/:id') test: 'https://example.com/users/42' >>> true
```
```
((WhatwgUrlPattern from: 'https://example.com/users/:id') exec: 'https://example.com/users/a%2Fb') pathname at: 'id' >>> 'a%2Fb'
```
```
((WhatwgUrlPattern from: { #pathname -> '/files/*' } asDictionary) exec: 'https://example.com/files/a/b') pathname at: 0 >>> 'a/b'
```

A pattern that is wrong signals a WhatwgUrlPatternError, which knows the place of the error. An address that is wrong matches nothing.

I do not change once I am made, so several processes can use me.

To match an address does not make it safe: the standard has no rule for it. Decide about access after the match, with what the groups hold.
"
Class {
	#name : 'WhatwgUrlPattern',
	#superclass : 'Object',
	#instVars : [
		'components'
	],
	#category : 'WhatwgUrl-Pattern-Pattern',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Pattern'
}

{ #category : 'private' }
WhatwgUrlPattern class >> baseTextOf: aBaseUrl [
	"A base is a string or a WhatwgUrl. A dictionary there is a mistake in the order of the arguments."

	aBaseUrl isDictionary ifTrue: [ WhatwgUrlPatternError signal: 'the base is a string or a WhatwgUrl' ].
	^ WhatwgUtf8Encoding scalarValueString: aBaseUrl asString
]

{ #category : 'components' }
WhatwgUrlPattern class >> componentNames [
	"Answer the names of the components, in the order of an address. They are those of the standard: elsewhere in this library, the search is the query and the hash is the fragment."

	^ WhatwgPatternInit componentNames
]

{ #category : 'instance creation' }
WhatwgUrlPattern class >> from: aStringOrDictionary [
	"See from:base:ignoreCase:."

	^ self from: aStringOrDictionary base: nil ignoreCase: false
]

{ #category : 'instance creation' }
WhatwgUrlPattern class >> from: aString base: aBaseUrl [
	"See from:base:ignoreCase:."

	^ self from: aString base: aBaseUrl ignoreCase: false
]

{ #category : 'instance creation' }
WhatwgUrlPattern class >> from: aStringOrDictionary base: aBaseUrlOrNil ignoreCase: aBoolean [
	"Standard, create a URL pattern. Signal a WhatwgUrlPatternError when it cannot be made.

	A string is a pattern for a whole address, or for its end when there is a base. A dictionary has a pattern for each component, by name: protocol, username, password, hostname, port, pathname, search and hash. It can have a baseURL, and then cannot get another base here.

	aBoolean says whether the pathname, the search and the hash match without looking at the case of letters."

	^ self new setComponents:
		  (WhatwgPatternCompiler componentsOf: (self initFrom: aStringOrDictionary base: aBaseUrlOrNil) ignoringCase: aBoolean)
]

{ #category : 'instance creation' }
WhatwgUrlPattern class >> from: aStringOrDictionary ignoreCase: aBoolean [
	"See from:base:ignoreCase:."

	^ self from: aStringOrDictionary base: nil ignoreCase: aBoolean
]

{ #category : 'private' }
WhatwgUrlPattern class >> initFrom: aStringOrDictionary base: aBaseUrlOrNil [

	aStringOrDictionary isDictionary ifTrue: [
			aBaseUrlOrNil ifNotNil: [
				WhatwgUrlPatternError signal: 'a dictionary has its base in the key baseURL, and cannot get another one' ].
			^ WhatwgPatternInit from: aStringOrDictionary ].
	aStringOrDictionary isString ifFalse: [ WhatwgUrlPatternError signal: 'a pattern is a string or a dictionary' ].
	^ self
		  initFrom: (WhatwgPatternConstructorParser parse: (WhatwgUtf8Encoding scalarValueString: aStringOrDictionary))
		  of: aStringOrDictionary
		  base: aBaseUrlOrNil
]

{ #category : 'private' }
WhatwgUrlPattern class >> initFrom: anInit of: aString base: aBaseUrlOrNil [
	"anInit has the components of aString. Give it its base."

	aBaseUrlOrNil ifNotNil: [ :base |
			| text |
			text := self baseTextOf: base.
			^ anInit at: #baseURL put: text location: (WhatwgPatternLocation component: #baseURL text: text offset: 0) ].
	(anInit includes: #protocol) ifFalse: [
			WhatwgUrlPatternError new
				component: nil
				input: aString
				position: nil
				reason: 'it has no protocol, and there is no base';
				signal ].
	^ anInit
]

{ #category : 'accessing' }
WhatwgUrlPattern >> componentAt: aName [
	"Answer the WhatwgPatternComponent with this name, one of WhatwgUrlPattern componentNames."

	^ components detect: [ :each | each name = aName ] ifNone: [ KeyNotFound signalFor: aName ]
]

{ #category : 'accessing' }
WhatwgUrlPattern >> components [
	"Answer the eight WhatwgPatternComponents, in the order of an address."

	^ components
]

{ #category : 'matching' }
WhatwgUrlPattern >> exec: anAddress [
	"See exec:base:."

	^ self exec: anAddress base: nil
]

{ #category : 'matching' }
WhatwgUrlPattern >> exec: anAddress base: aBaseUrlOrNil [
	"Answer a WhatwgUrlPatternMatch with what each group matched, or nil when anAddress does not match. The arguments are those of test:base:."

	| values matches |
	values := self valuesOf: anAddress base: aBaseUrlOrNil.
	values ifNil: [ ^ nil ].
	matches := components with: values collect: [ :component :value | (component match: value) ifNil: [ ^ nil ] ].
	^ WhatwgUrlPatternMatch inputs: (self inputsFrom: anAddress base: aBaseUrlOrNil) components: matches
]

{ #category : 'matching' }
WhatwgUrlPattern >> explain: anAddress [
	"See explain:base:."

	^ self explain: anAddress base: nil
]

{ #category : 'matching' }
WhatwgUrlPattern >> explain: anAddress base: aBaseUrlOrNil [
	"Answer a WhatwgUrlPatternExplanation, which says for each component whether it matches. The arguments are those of test:base:."

	| values |
	values := self valuesOf: anAddress base: aBaseUrlOrNil.
	^ WhatwgUrlPatternExplanation
		  inputs: (self inputsFrom: anAddress base: aBaseUrlOrNil)
		  trials: (values ifNotNil: [ components with: values collect: [ :component :value | component try: value ] ])
]

{ #category : 'testing' }
WhatwgUrlPattern >> hasRegExpGroups [
	"Does one of my components have a regular expression, as /(\d+)? The standard wants to know, because not every server can evaluate them."

	^ components anySatisfy: [ :each | each hasRegExpGroups ]
]

{ #category : 'accessing' }
WhatwgUrlPattern >> hashPart [
	"Answer the pattern of the hash. A message named hash would hide the one of Object."

	^ (self componentAt: #hash) pattern
]

{ #category : 'accessing' }
WhatwgUrlPattern >> hostname [

	^ (self componentAt: #hostname) pattern
]

{ #category : 'private' }
WhatwgUrlPattern >> inputsFrom: anAddress base: aBaseUrlOrNil [

	^ aBaseUrlOrNil
		  ifNil: [ { anAddress } ]
		  ifNotNil: [
			  {
				  anAddress.
				  aBaseUrlOrNil } ]
]

{ #category : 'accessing' }
WhatwgUrlPattern >> password [

	^ (self componentAt: #password) pattern
]

{ #category : 'accessing' }
WhatwgUrlPattern >> pathname [

	^ (self componentAt: #pathname) pattern
]

{ #category : 'accessing' }
WhatwgUrlPattern >> port [

	^ (self componentAt: #port) pattern
]

{ #category : 'printing' }
WhatwgUrlPattern >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	(components reject: [ :each | each pattern = '*' ])
		do: [ :each | aStream print: each ]
		separatedBy: [ aStream nextPutAll: '  ' ].
	aStream nextPut: $)
]

{ #category : 'accessing' }
WhatwgUrlPattern >> protocol [

	^ (self componentAt: #protocol) pattern
]

{ #category : 'private' }
WhatwgUrlPattern >> removeDefaultPortFrom: values [
	"In an address, the default port of a special scheme is not written."

	| protocol |
	protocol := values at: #protocol ifAbsent: [ ^ self ].
	((WhatwgUrl isSpecialScheme: protocol) and: [
		 (values at: #port ifAbsent: [ ^ self ]) = (WhatwgUrl defaultPortOf: protocol) asString ]) ifTrue: [ values at: #port put: '' ]
]

{ #category : 'accessing' }
WhatwgUrlPattern >> search [

	^ (self componentAt: #search) pattern
]

{ #category : 'initialization' }
WhatwgUrlPattern >> setComponents: someComponents [

	components := someComponents
]

{ #category : 'matching' }
WhatwgUrlPattern >> test: anAddress [
	"See test:base:."

	^ self test: anAddress base: nil
]

{ #category : 'matching' }
WhatwgUrlPattern >> test: anAddress base: aBaseUrlOrNil [
	"Answer whether anAddress matches. It is a string, a WhatwgUrl or a dictionary of components, and only a string can have a base. An address that is not valid does not match."

	| values |
	values := self valuesOf: anAddress base: aBaseUrlOrNil.
	values ifNil: [ ^ false ].
	components with: values do: [ :component :value | (component matches: value) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'accessing' }
WhatwgUrlPattern >> username [

	^ (self componentAt: #username) pattern
]

{ #category : 'private' }
WhatwgUrlPattern >> valuesOf: anAddress base: aBaseUrlOrNil [
	"Standard, perform a match: answer the canonical components of anAddress, or nil when it is not valid."

	| base |
	anAddress isDictionary ifTrue: [
		aBaseUrlOrNil ifNotNil: [ WhatwgUrlPatternError signal: 'a dictionary has its base in the key baseURL, and cannot get another one' ].
		^ (WhatwgPatternInput from: anAddress) process ifNotNil: [ :values |
			  WhatwgPatternInit componentNames collect: [ :each | values at: each ] ] ].
	anAddress isString ifFalse: [ ^ WhatwgPatternInit componentsOf: anAddress ].
	aBaseUrlOrNil ifNotNil: [ base := (WhatwgUrl parse: aBaseUrlOrNil asString) ifNil: [ ^ nil ] ].
	^ (WhatwgUrl parse: anAddress base: base) ifNotNil: [ :url | WhatwgPatternInit componentsOf: url ]
]
