"
I say how the pattern of one component is read. A group such as :name matches up to my #delimiter. My #prefix, right before a group, belongs to the group: so in a path the slash of /:name? is optional too.

```
WhatwgPatternOptions pathname segmentRegExp >>> '[^\/]+?'
```
"
Class {
	#name : 'WhatwgPatternOptions',
	#superclass : 'Object',
	#instVars : [
		'delimiter',
		'prefix',
		'ignoresCase'
	],
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'accessing' }
WhatwgPatternOptions class >> default [

	^ self delimiter: '' prefix: ''
]

{ #category : 'instance creation' }
WhatwgPatternOptions class >> delimiter: aString prefix: aPrefix [

	^ self new
		  delimiter: aString prefix: aPrefix;
		  yourself
]

{ #category : 'accessing' }
WhatwgPatternOptions class >> hostname [

	^ self delimiter: '.' prefix: ''
]

{ #category : 'accessing' }
WhatwgPatternOptions class >> pathname [

	^ self delimiter: '/' prefix: '/'
]

{ #category : 'accessing' }
WhatwgPatternOptions >> delimiter [

	^ delimiter
]

{ #category : 'initialization' }
WhatwgPatternOptions >> delimiter: aString prefix: aPrefix [

	delimiter := aString.
	prefix := aPrefix.
	ignoresCase := false
]

{ #category : 'accessing' }
WhatwgPatternOptions >> ignoresCase [

	^ ignoresCase
]

{ #category : 'accessing' }
WhatwgPatternOptions >> ignoresCase: aBoolean [

	ignoresCase := aBoolean
]

{ #category : 'testing' }
WhatwgPatternOptions >> isPrefix: aString [
	"An empty string is no prefix, also when I have none."

	^ aString isNotEmpty and: [ aString = prefix ]
]

{ #category : 'testing' }
WhatwgPatternOptions >> needsBracesFor: aPrefix [
	"Would a group lose aPrefix without braces? My own prefix belongs to a group that is right after it."

	^ aPrefix isNotEmpty and: [ (self isPrefix: aPrefix) not ]
]

{ #category : 'accessing' }
WhatwgPatternOptions >> prefix [

	^ prefix
]

{ #category : 'accessing' }
WhatwgPatternOptions >> segmentRegExp [
	"Standard, generate a segment wildcard regexp."

	^ delimiter ifEmpty: [ '[^]+?' ] ifNotEmpty: [ '[^\' , delimiter , ']+?' ]
]
