"
I am what the URL parser and the host parser share: how they refuse their input, and how they record validation errors.

The errors are recorded on request, because most of them take time to find: see #recordErrorsIn:. The name of the error that makes me refuse is always known.
"
Class {
	#name : 'WhatwgValidatingParser',
	#superclass : 'Object',
	#instVars : [
		'errors',
		'failure',
		'failed'
	],
	#category : 'WhatwgUrl-Core-Parser',
	#package : 'WhatwgUrl-Core',
	#tag : 'Parser'
}

{ #category : 'accessing' }
WhatwgValidatingParser >> errors [
	"Answer the validation errors in the order in which they were found, or nil when I do not record them."

	^ errors
]

{ #category : 'errors' }
WhatwgValidatingParser >> fail [
	"Refuse the input."

	failed := true
]

{ #category : 'errors' }
WhatwgValidatingParser >> fail: aName [
	"Refuse the input for a validation error. Answer nil, as the parse messages do for such an input."

	^ self fail: aName details: #(  )
]

{ #category : 'errors' }
WhatwgValidatingParser >> fail: aName details: aCollection [

	failure := (WhatwgValidationError named: aName details: aCollection)
		           beFailure;
		           yourself.
	errors ifNotNil: [ errors add: failure ].
	self fail.
	^ nil
]

{ #category : 'errors' }
WhatwgValidatingParser >> failAs: aParser [
	"Refuse the input because aParser, which reads a part of it for me, refused that part."

	failure := aParser failure.
	self fail.
	^ nil
]

{ #category : 'accessing' }
WhatwgValidatingParser >> failure [
	"Answer the validation error that made me refuse the input, or nil. A setter of an address can also refuse without one."

	^ failure
]

{ #category : 'testing' }
WhatwgValidatingParser >> hasFailed [

	^ failed
]

{ #category : 'initialization' }
WhatwgValidatingParser >> initialize [

	super initialize.
	failed := false
]

{ #category : 'url units' }
WhatwgValidatingParser >> isPercentEncodedByteIn: aString at: index [
	"Standard, percent-encoded byte: answer true if two hex digits follow the % at index."

	^ index + 2 <= aString size and: [
			  (WhatwgPercentEncodeSet hexValueOf: (aString at: index + 1) asInteger) >= 0 and: [
				  (WhatwgPercentEncodeSet hexValueOf: (aString at: index + 2) asInteger) >= 0 ] ]
]

{ #category : 'testing' }
WhatwgValidatingParser >> isRecording [

	^ errors isNotNil
]

{ #category : 'url units' }
WhatwgValidatingParser >> isUrlCodePoint: aCodePoint [
	"Standard, URL code points."

	aCodePoint < 16r80 ifTrue: [
			(aCodePoint between: 97 and: 122) ifTrue: [ ^ true ].
			(aCodePoint between: 48 and: 57) ifTrue: [ ^ true ].
			(aCodePoint between: 65 and: 90) ifTrue: [ ^ true ].
			^ '!$&''()*+,-./:;=?@_~' includes: (Character value: aCodePoint) ].
	aCodePoint < 16rA0 ifTrue: [ ^ false ].
	(aCodePoint between: 16rFDD0 and: 16rFDEF) ifTrue: [ ^ false ].
	^ (aCodePoint bitAnd: 16rFFFE) ~= 16rFFFE
]

{ #category : 'url units' }
WhatwgValidatingParser >> isUrlUnitIn: aString at: index [
	"Standard, URL units: a URL code point, or a % that begins a percent-encoded byte."

	| character |
	character := aString at: index.
	^ character = $%
		  ifTrue: [ self isPercentEncodedByteIn: aString at: index ]
		  ifFalse: [ self isUrlCodePoint: character asInteger ]
]

{ #category : 'accessing' }
WhatwgValidatingParser >> recordErrorsIn: aCollection [
	"From now on, add each validation error to aCollection. With nil, record none."

	errors := aCollection
]

{ #category : 'errors' }
WhatwgValidatingParser >> report: aName [
	"Record a validation error, and go on."

	self report: aName details: #(  )
]

{ #category : 'errors' }
WhatwgValidatingParser >> report: aName details: aCollection [

	errors ifNotNil: [ errors add: (WhatwgValidationError named: aName details: aCollection) ]
]

{ #category : 'url units' }
WhatwgValidatingParser >> reportUnitsIn: aString from: start to: stop [
	"Record an error for each character that is no URL unit."

	errors ifNil: [ ^ self ].
	start to: stop do: [ :index | (self isUrlUnitIn: aString at: index) ifFalse: [ self report: #'invalid-URL-unit' ] ]
]
