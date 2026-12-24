"
I am an encoding that is older than UTF-8. The address standard uses me only for the query, and only for a page that has me.

```
WhatwgPercentEncodeSet specialQuery encode: '≡‽' using: (WhatwgEncoding named: 'shift_jis') >>> '%81%DF%26%238253%3B'
```

Each subclass is one encoder of the Encoding Standard. It has the names and the labels of its encodings in #labelsByName on the class side, and writes one code point in #encodeCodePoint:byteDo:unmappableDo:. ASCII is the same in all of them, so I write it.

There are no decoders: no address needs one.
"
Class {
	#name : 'WhatwgLegacyEncoding',
	#superclass : 'WhatwgEncoding',
	#instVars : [
		'name'
	],
	#classInstVars : [
		'instances'
	],
	#category : 'WhatwgUrl-Encodings',
	#package : 'WhatwgUrl-Encodings'
}

{ #category : 'accessing' }
WhatwgLegacyEncoding class >> instanceForLabel: aLabel [

	^ (self labelsByName detect: [ :each | each allButFirst includes: aLabel ] ifNone: [ nil ]) ifNotNil: [ :names |
		  self instances at: names first ifAbsentPut: [ self new name: names first ] ]
]

{ #category : 'private' }
WhatwgLegacyEncoding class >> instances [

	^ instances ifNil: [ instances := Dictionary new ]
]

{ #category : 'testing' }
WhatwgLegacyEncoding class >> isAbstract [

	^ self == WhatwgLegacyEncoding
]

{ #category : 'accessing' }
WhatwgLegacyEncoding class >> labelsByName [
	"Encoding Standard, names and labels: answer an array for each encoding that I write, with its name and then its labels."

	^ #(  )
]

{ #category : 'class initialization' }
WhatwgLegacyEncoding class >> reset [
	"Forget the encodings that are in memory with their indexes. They are read again when somebody asks for them."

	self withAllSubclassesDo: [ :each | each resetInstances ].
	WhatwgEncodingIndex reset
]

{ #category : 'initialization' }
WhatwgLegacyEncoding class >> resetInstances [

	instances := nil
]

{ #category : 'encoding' }
WhatwgLegacyEncoding >> encode: aString byteDo: byteBlock unmappableDo: unmappableBlock [

	aString do: [ :each |
			| codePoint |
			codePoint := each asInteger.
			codePoint < 16r80
				ifTrue: [ byteBlock value: codePoint ]
				ifFalse: [ self encodeCodePoint: codePoint byteDo: byteBlock unmappableDo: unmappableBlock ] ]
]

{ #category : 'encoding' }
WhatwgLegacyEncoding >> encodeCodePoint: aCodePoint byteDo: byteBlock unmappableDo: unmappableBlock [
	"Evaluate byteBlock with each byte of aCodePoint, which is not ASCII, or unmappableBlock with aCodePoint."

	self subclassResponsibility
]

{ #category : 'accessing' }
WhatwgLegacyEncoding >> name [

	^ name
]

{ #category : 'accessing' }
WhatwgLegacyEncoding >> name: aString [

	name := aString
]
