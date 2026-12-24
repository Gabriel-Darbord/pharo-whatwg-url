"
I write the regular expression of a component, from its parts. I collect the names of the groups, in the order of the captures.

```
(WhatwgPatternRegExpWriter options: WhatwgPatternOptions pathname)
	writeParts: (WhatwgPatternParser partsOf: '/a/:id?');
	contents
>>> '^\/a(?:\/([^\/]+?))?$'
```

I also remember where I put each regular expression of the pattern: #positionInPatternOf: finds the place of an error again.
"
Class {
	#name : 'WhatwgPatternRegExpWriter',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'options',
		'names',
		'origins'
	],
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'instance creation' }
WhatwgPatternRegExpWriter class >> options: aPatternOptions [

	^ self new
		  options: aPatternOptions;
		  yourself
]

{ #category : 'writing' }
WhatwgPatternRegExpWriter >> addName: aString [

	names add: aString
]

{ #category : 'accessing' }
WhatwgPatternRegExpWriter >> contents [

	^ stream contents
]

{ #category : 'initialization' }
WhatwgPatternRegExpWriter >> initialize [

	super initialize.
	stream := String new writeStream.
	names := OrderedCollection new.
	origins := OrderedCollection new
]

{ #category : 'accessing' }
WhatwgPatternRegExpWriter >> names [
	"The names of the groups. A regular expression in the pattern can have captures of its own: then the names go to the first captures, as in the standard."

	^ names asArray
]

{ #category : 'writing' }
WhatwgPatternRegExpWriter >> nextPutAll: aString [

	stream nextPutAll: aString
]

{ #category : 'writing' }
WhatwgPatternRegExpWriter >> nextPutRegExp: aString from: anInteger [
	"The regular expression begins at anInteger in the pattern."

	origins add: {
			(stream position + 1).
			aString size.
			anInteger }.
	stream nextPutAll: aString
]

{ #category : 'writing' }
WhatwgPatternRegExpWriter >> nextPutSegment [

	stream nextPutAll: options segmentRegExp
]

{ #category : 'writing' }
WhatwgPatternRegExpWriter >> nextPutText: aString [
	"Standard, escape a regexp string."

	aString do: [ :each |
			('.+*?^${}()[]|/\' includes: each) ifTrue: [ stream nextPut: $\ ].
			stream nextPut: each ]
]

{ #category : 'initialization' }
WhatwgPatternRegExpWriter >> options: aPatternOptions [

	options := aPatternOptions
]

{ #category : 'accessing' }
WhatwgPatternRegExpWriter >> positionInPatternOf: anInteger [
	"Answer the place in the pattern of the character anInteger of my contents. What the pattern does not have comes from the group before it."

	origins reverseDo: [ :origin |
		origin first <= anInteger ifTrue: [ ^ origin third + (anInteger - origin first min: origin second) ] ].
	^ 1
]

{ #category : 'writing' }
WhatwgPatternRegExpWriter >> writeParts: aCollection [

	self nextPutAll: '^'.
	aCollection do: [ :each | each writeRegExpOn: self ].
	self nextPutAll: '$'
]
