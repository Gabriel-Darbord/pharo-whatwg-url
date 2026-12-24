"
I am the plain text of a pattern, in its canonical form.

```
(WhatwgPatternParser partsOf: '/books') first text >>> '/books'
```

With a modifier, I come from text in braces: {/books}?.
"
Class {
	#name : 'WhatwgPatternTextPart',
	#superclass : 'WhatwgPatternPart',
	#instVars : [
		'text'
	],
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'instance creation' }
WhatwgPatternTextPart class >> text: aString modifier: aModifier [

	^ self new
		  text: aString;
		  modifier: aModifier;
		  yourself
]

{ #category : 'testing' }
WhatwgPatternTextPart >> endsWithPrefixOf: aPatternOptions [

	^ text isNotEmpty and: [ aPatternOptions isPrefix: text last asString ]
]

{ #category : 'testing' }
WhatwgPatternTextPart >> isText [

	^ true
]

{ #category : 'testing' }
WhatwgPatternTextPart >> looksLikeEndOfName [

	^ text isNotEmpty and: [ WhatwgPatternUnicodeData current isIdentifierPart: text first asInteger ]
]

{ #category : 'accessing' }
WhatwgPatternTextPart >> text [

	^ text
]

{ #category : 'accessing' }
WhatwgPatternTextPart >> text: aString [

	text := aString
]

{ #category : 'writing' }
WhatwgPatternTextPart >> writePatternOn: aStream after: previous before: next options: options [

	self hasModifier ifFalse: [ ^ aStream nextPutAll: (WhatwgPatternParser escape: text) ].
	aStream
		nextPut: ${;
		nextPutAll: (WhatwgPatternParser escape: text);
		nextPut: $};
		nextPutAll: modifier
]

{ #category : 'writing' }
WhatwgPatternTextPart >> writeRegExpOn: aWriter [

	self hasModifier ifFalse: [ ^ aWriter nextPutText: text ].
	aWriter
		nextPutAll: '(?:';
		nextPutText: text;
		nextPutAll: ')';
		nextPutAll: modifier
]
