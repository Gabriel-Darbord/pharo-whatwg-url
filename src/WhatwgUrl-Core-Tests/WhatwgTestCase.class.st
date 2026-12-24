"
I am what the tests of the packages share. The sources of the tests are in ASCII: #unicode: gives the other characters.
"
Class {
	#name : 'WhatwgTestCase',
	#superclass : 'TestCase',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'testing' }
WhatwgTestCase class >> isAbstract [

	^ self == WhatwgTestCase
]

{ #category : 'private' }
WhatwgTestCase >> assert: aString parsesTo: expected [

	self assert: (WhatwgUrl fromString: aString) asString equals: expected
]

{ #category : 'private' }
WhatwgTestCase >> assertRefused: aString [

	self assert: (WhatwgUrl parse: aString) isNil
]

{ #category : 'private' }
WhatwgTestCase >> unicode: aString [
	"Answer aString with a character for each \uXXXX, or for a pair of surrogates. A surrogate that is alone becomes U+FFFD."

	^ WhatwgUtf8Encoding scalarValueString: (self utf16: aString)
]

{ #category : 'private' }
WhatwgTestCase >> utf16: aString [
	"Answer aString with a character for each \uXXXX, a surrogate too, and for \0."

	^ '\\0|\\u[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]' asRegex copy: aString translatingMatchesUsing: [ :match |
			  (Character value: (match = '\0'
					    ifTrue: [ 0 ]
					    ifFalse: [ Integer readFrom: (match allButFirst: 2) base: 16 ])) asString ]
]
