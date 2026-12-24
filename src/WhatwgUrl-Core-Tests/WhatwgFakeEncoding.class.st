"
I am an encoding for the tests of the core, which has only UTF-8: I write the code points below 256 as one byte, and I refuse the others.
"
Class {
	#name : 'WhatwgFakeEncoding',
	#superclass : 'WhatwgEncoding',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'encoding' }
WhatwgFakeEncoding >> encode: aString byteDo: byteBlock unmappableDo: unmappableBlock [

	aString do: [ :each |
			(each asInteger < 256
				 ifTrue: [ byteBlock ]
				 ifFalse: [ unmappableBlock ]) value: each asInteger ]
]

{ #category : 'accessing' }
WhatwgFakeEncoding >> name [

	^ 'fake'
]
