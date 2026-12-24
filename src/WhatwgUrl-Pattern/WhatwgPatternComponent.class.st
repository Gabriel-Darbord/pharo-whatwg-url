"
I am the pattern of one component of an address, compiled.

```
((WhatwgUrlPattern from: 'https://example.com/users/:id') componentAt: #pathname) groupNames >>> #('id')
```

`pattern` is my canonical pattern string, and `regExp` is what does the work.
"
Class {
	#name : 'WhatwgPatternComponent',
	#superclass : 'Object',
	#instVars : [
		'name',
		'pattern',
		'regExp',
		'groupNames',
		'hasRegExpGroups'
	],
	#category : 'WhatwgUrl-Pattern-Pattern',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Pattern'
}

{ #category : 'instance creation' }
WhatwgPatternComponent class >> name: aName pattern: aString encoder: aBlock options: options location: aLocation [
	"Standard, compile a component. aBlock writes a piece of text in the canonical form of this component, or answers nil when it cannot be there."

	^ self new setName: aName pattern: aString encoder: aBlock options: options location: aLocation
]

{ #category : 'instance creation' }
WhatwgPatternComponent class >> protocol: aString location: aLocation [

	^ self
		  name: #protocol
		  pattern: aString
		  encoder: [ :text | WhatwgPatternCanonicalizer protocol: text ]
		  options: WhatwgPatternOptions default
		  location: aLocation
]

{ #category : 'accessing' }
WhatwgPatternComponent >> groupNames [
	"Answer the names of the groups, in the order of the pattern. Those without a name have a number from 0."

	^ groupNames
]

{ #category : 'testing' }
WhatwgPatternComponent >> hasRegExpGroups [

	^ hasRegExpGroups
]

{ #category : 'matching' }
WhatwgPatternComponent >> match: aString [
	"Answer a WhatwgUrlPatternComponentMatch, or nil when I do not match aString. A regular expression of the pattern can have groups of its own: they move the values of the groups after it, and the last ones have no name."

	| kept groups |
	kept := (regExp groupsOf: aString) ifNil: [ ^ nil ].
	groups := OrderedDictionary new: groupNames size.
	groupNames withIndexDo: [ :each :index | groups at: each put: (kept at: index) ].
	^ WhatwgUrlPatternComponentMatch name: name input: aString groups: groups
]

{ #category : 'matching' }
WhatwgPatternComponent >> matches: aString [

	^ regExp matches: aString
]

{ #category : 'testing' }
WhatwgPatternComponent >> matchesSpecialScheme [
	"Standard, protocol component matches a special scheme."

	^ WhatwgUrl specialSchemes anySatisfy: [ :each | self matches: each ]
]

{ #category : 'accessing' }
WhatwgPatternComponent >> name [

	^ name
]

{ #category : 'accessing' }
WhatwgPatternComponent >> pattern [
	"Answer the canonical pattern string."

	^ pattern
]

{ #category : 'private' }
WhatwgPatternComponent >> patternOf: parts options: options [
	"Standard, generate a pattern string."

	^ String streamContents: [ :stream |
		  parts withIndexDo: [ :part :index |
			  part
				  writePatternOn: stream
				  after: (parts at: index - 1 ifAbsent: [ nil ])
				  before: (parts at: index + 1 ifAbsent: [ nil ])
				  options: options ] ]
]

{ #category : 'printing' }
WhatwgPatternComponent >> printOn: aStream [

	aStream
		nextPutAll: name;
		nextPutAll: ': ';
		nextPutAll: pattern
]

{ #category : 'accessing' }
WhatwgPatternComponent >> regExp [

	^ regExp
]

{ #category : 'initialization' }
WhatwgPatternComponent >> setName: aName pattern: aString encoder: aBlock options: options location: aLocation [

	| parts writer |
	name := aName.
	parts := WhatwgPatternParser partsOf: aString options: options encoder: aBlock location: aLocation.
	pattern := self patternOf: parts options: options.
	writer := WhatwgPatternRegExpWriter options: options.
	writer writeParts: parts.
	groupNames := writer names asArray.
	hasRegExpGroups := parts anySatisfy: [ :each | each isRegExp ].
	regExp := [ WhatwgRegExp on: writer contents ignoringCase: options ignoresCase ]
		          on: WhatwgRegExpSyntaxError
		          do: [ :error | aLocation fail: error messageText at: (writer positionInPatternOf: error position) ]
]

{ #category : 'matching' }
WhatwgPatternComponent >> try: aString [
	"Answer a WhatwgUrlPatternTrial, which says how far I can read aString."

	^ WhatwgUrlPatternTrial
		  component: name
		  pattern: pattern
		  input: aString
		  readStart: ((self matches: aString) ifFalse: [ regExp startReadIn: aString ])
]
