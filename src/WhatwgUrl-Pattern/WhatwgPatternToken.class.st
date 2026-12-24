"
I am a piece of a pattern string: WhatwgPatternTokenizer makes me.

```
(WhatwgPatternTokenizer tokensOf: ':id+') first value >>> 'id'
```

#type is one of #open, #close, #regexp, #name, #char, #escapedChar, #otherModifier, #asterisk, #end and #invalidChar. #index is where I begin in the string. #value is my text without the character that announces it, such as the colon of a name.
"
Class {
	#name : 'WhatwgPatternToken',
	#superclass : 'Object',
	#instVars : [
		'type',
		'index',
		'value'
	],
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'instance creation' }
WhatwgPatternToken class >> type: aSymbol index: anInteger value: aString [

	^ self new
		  type: aSymbol index: anInteger value: aString;
		  yourself
]

{ #category : 'testing' }
WhatwgPatternToken >> canHaveModifier [
	"Is a question mark after me a modifier? It is, after a group."

	^ #( #name #regexp #close #asterisk ) includes: type
]

{ #category : 'accessing' }
WhatwgPatternToken >> index [

	^ index
]

{ #category : 'testing' }
WhatwgPatternToken >> is: aSymbol [

	^ type == aSymbol
]

{ #category : 'testing' }
WhatwgPatternToken >> isPlain: aString [
	"Standard, is a non-special pattern char: am I this character, without a meaning for the pattern?"

	^ value = aString and: [ #( #char #escapedChar #invalidChar ) includes: type ]
]

{ #category : 'printing' }
WhatwgPatternToken >> printOn: aStream [

	aStream
		nextPutAll: type;
		space;
		print: value;
		nextPutAll: ' at ';
		print: index
]

{ #category : 'accessing' }
WhatwgPatternToken >> type [

	^ type
]

{ #category : 'initialization' }
WhatwgPatternToken >> type: aSymbol index: anInteger value: aString [

	type := aSymbol.
	index := anInteger.
	value := aString
]

{ #category : 'accessing' }
WhatwgPatternToken >> value [

	^ value
]
