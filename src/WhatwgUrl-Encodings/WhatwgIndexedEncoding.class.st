"
I am an encoding that finds a code point in an index, and writes its pointer in one or two bytes.
"
Class {
	#name : 'WhatwgIndexedEncoding',
	#superclass : 'WhatwgLegacyEncoding',
	#instVars : [
		'index'
	],
	#category : 'WhatwgUrl-Encodings',
	#package : 'WhatwgUrl-Encodings'
}

{ #category : 'encoding' }
WhatwgIndexedEncoding >> encodeCodePoint: aCodePoint byteDo: byteBlock unmappableDo: unmappableBlock [

	(self index pointerOf: aCodePoint)
		ifNil: [ unmappableBlock value: aCodePoint ]
		ifNotNil: [ :pointer | self encodePointer: pointer byteDo: byteBlock ]
]

{ #category : 'encoding' }
WhatwgIndexedEncoding >> encodePointer: aPointer byteDo: aBlock [
	"Evaluate aBlock with each byte of the character that has aPointer in my index."

	self subclassResponsibility
]

{ #category : 'accessing' }
WhatwgIndexedEncoding >> index [

	^ index ifNil: [ index := self readIndex ]
]

{ #category : 'private' }
WhatwgIndexedEncoding >> readIndex [

	^ self subclassResponsibility
]
