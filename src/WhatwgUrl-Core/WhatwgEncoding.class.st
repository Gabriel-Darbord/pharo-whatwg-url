"
I am a character encoding, as the Encoding Standard (https://encoding.spec.whatwg.org/) defines it. The query of an address can be written in another encoding than UTF-8, for a page that has another one.

I only encode. Ask for an encoding by one of its labels:

```
(WhatwgEncoding named: 'UTF8') name >>> 'UTF-8'
```

UTF-8 is in the core. The package WhatwgUrl-Encodings adds the others as subclasses of me: I ask each of my subclasses for the label.
"
Class {
	#name : 'WhatwgEncoding',
	#superclass : 'Object',
	#category : 'WhatwgUrl-Core-Encoding',
	#package : 'WhatwgUrl-Core',
	#tag : 'Encoding'
}

{ #category : 'accessing' }
WhatwgEncoding class >> instanceForLabel: aLabel [
	"Answer my instance that has aLabel, in lowercase, or nil."

	^ nil
]

{ #category : 'accessing' }
WhatwgEncoding class >> named: aLabel [
	"Encoding Standard, get an encoding: answer the encoding that has aLabel. Signal NotFound when no loaded package has it."

	^ self named: aLabel ifNone: [
			  NotFound new
				  messageText:
					  'No encoding has the label ' , aLabel printString , '. The package WhatwgUrl-Encodings has all of them but UTF-8.';
				  signal ]
]

{ #category : 'accessing' }
WhatwgEncoding class >> named: aLabel ifNone: aBlock [
	"Encoding Standard, get an encoding: case does not count, nor space around the label."

	| label |
	label := aLabel asString trimBoth asLowercase.
	self allSubclassesDo: [ :each | (each instanceForLabel: label) ifNotNil: [ :encoding | ^ encoding ] ].
	^ aBlock value
]

{ #category : 'encoding' }
WhatwgEncoding >> encode: aString byteDo: byteBlock unmappableDo: unmappableBlock [
	"Encoding Standard, encode or fail, as many times as it takes: evaluate byteBlock with each byte, and unmappableBlock with each code point that I cannot write."

	self subclassResponsibility
]

{ #category : 'testing' }
WhatwgEncoding >> isUtf8 [

	^ false
]

{ #category : 'accessing' }
WhatwgEncoding >> name [
	"Answer my name in the Encoding Standard."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
WhatwgEncoding >> outputEncoding [
	"Encoding Standard, get an output encoding: some encodings are only for reading, and UTF-8 writes in their place."

	^ self
]

{ #category : 'printing' }
WhatwgEncoding >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		nextPutAll: self name
]
