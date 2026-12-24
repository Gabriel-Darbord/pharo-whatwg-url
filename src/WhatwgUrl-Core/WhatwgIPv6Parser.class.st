"
I am the IPv6 parser of the URL Standard. WhatwgHostParser gives me what is between the brackets of a host. I answer a WhatwgIPv6Address, or nil when the input is refused.

- pieces has the eight pieces of the address.
- pieceIndex counts the pieces that were read.
- compress is the number of pieces before the ::, or nil.
"
Class {
	#name : 'WhatwgIPv6Parser',
	#superclass : 'WhatwgValidatingParser',
	#instVars : [
		'input',
		'position',
		'pieces',
		'pieceIndex',
		'compress'
	],
	#category : 'WhatwgUrl-Core-Parser',
	#package : 'WhatwgUrl-Core',
	#tag : 'Parser'
}

{ #category : 'testing' }
WhatwgIPv6Parser >> atEnd [

	^ position > input size
]

{ #category : 'parsing' }
WhatwgIPv6Parser >> expandCompression [
	"Move the pieces that follow the :: to the end."

	| moved |
	moved := pieceIndex - compress.
	pieces
		replaceFrom: 9 - moved
		to: 8
		with: (pieces copyFrom: compress + 1 to: pieceIndex)
		startingAt: 1;
		from: compress + 1 to: 8 - moved put: 0
]

{ #category : 'testing' }
WhatwgIPv6Parser >> isAt: aCharacter [

	^ position <= input size and: [ (input at: position) = aCharacter ]
]

{ #category : 'testing' }
WhatwgIPv6Parser >> isAtDigit [

	^ position <= input size and: [ (input at: position) between: $0 and: $9 ]
]

{ #category : 'parsing' }
WhatwgIPv6Parser >> parse: aString [
	"Standard, IPv6 parser."

	input := aString.
	position := 1.
	pieces := Array new: 8 withAll: 0.
	pieceIndex := 0.
	self parseLeadingCompression.
	[ failed or: [ self atEnd ] ] whileFalse: [ self parsePiece ].
	failed ifTrue: [ ^ nil ].
	compress ifNil: [ pieceIndex = 8 ifFalse: [ ^ self fail: #'IPv6-too-few-pieces' ] ] ifNotNil: [ self expandCompression ].
	^ WhatwgIPv6Address pieces: pieces
]

{ #category : 'parsing' }
WhatwgIPv6Parser >> parseCompression [
	"The colon before this one ended a piece."

	compress ifNotNil: [ ^ self fail: #'IPv6-multiple-compression' ].
	position := position + 1.
	pieceIndex := pieceIndex + 1.
	compress := pieceIndex
]

{ #category : 'parsing' }
WhatwgIPv6Parser >> parseHexadecimal [
	"Read four hex digits at most."

	| value digit limit |
	value := 0.
	limit := position + 4.
	[
	position < limit and: [
		self atEnd not and: [ (digit := WhatwgPercentEncodeSet hexValueOf: (input at: position) asInteger) >= 0 ] ] ] whileTrue: [
			value := value * 16 + digit.
			position := position + 1 ].
	^ value
]

{ #category : 'parsing' }
WhatwgIPv6Parser >> parseIPv4 [
	"Read an IPv4 address, which takes the last two pieces."

	| numbersSeen |
	pieceIndex > 6 ifTrue: [ ^ self fail: #'IPv4-in-IPv6-too-many-pieces' ].
	numbersSeen := 0.
	[ self atEnd ] whileFalse: [
			numbersSeen > 0 ifTrue: [
					((self isAt: $.) and: [ numbersSeen < 4 ]) ifFalse: [ ^ self fail: #'IPv4-in-IPv6-invalid-code-point' ].
					position := position + 1 ].
			self parseIPv4Number
				ifNil: [ ^ self ]
				ifNotNil: [ :number | pieces at: pieceIndex + 1 put: (pieces at: pieceIndex + 1) * 256 + number ].
			numbersSeen := numbersSeen + 1.
			numbersSeen even ifTrue: [ pieceIndex := pieceIndex + 1 ] ].
	numbersSeen = 4 ifFalse: [ self fail: #'IPv4-in-IPv6-too-few-parts' ]
]

{ #category : 'parsing' }
WhatwgIPv6Parser >> parseIPv4Number [
	"Read a decimal number of 255 at most, without a zero before it. Answer nil when there is another thing."

	| number |
	self isAtDigit ifFalse: [ ^ self fail: #'IPv4-in-IPv6-invalid-code-point' ].
	number := nil.
	[ self isAtDigit ] whileTrue: [
			number = 0 ifTrue: [ ^ self fail: #'IPv4-in-IPv6-invalid-code-point' ].
			number := (number ifNil: [ 0 ]) * 10 + (input at: position) digitValue.
			number > 255 ifTrue: [ ^ self fail: #'IPv4-in-IPv6-out-of-range-part' ].
			position := position + 1 ].
	^ number
]

{ #category : 'parsing' }
WhatwgIPv6Parser >> parseLeadingCompression [

	(self isAt: $:) ifFalse: [ ^ self ].
	position := position + 1.
	(self isAt: $:) ifFalse: [ ^ self fail: #'IPv6-invalid-compression' ].
	position := position + 1.
	pieceIndex := 1.
	compress := 1
]

{ #category : 'parsing' }
WhatwgIPv6Parser >> parsePiece [

	| start value length |
	pieceIndex = 8 ifTrue: [ ^ self fail: #'IPv6-too-many-pieces' ].
	(self isAt: $:) ifTrue: [ ^ self parseCompression ].
	start := position.
	value := self parseHexadecimal.
	length := position - start.
	(self isAt: $.) ifTrue: [
			length = 0 ifTrue: [ ^ self fail: #'IPv4-in-IPv6-invalid-code-point' ].
			position := start.
			^ self parseIPv4 ].
	self atEnd ifFalse: [
			(self isAt: $:) ifFalse: [ ^ self fail: #'IPv6-invalid-code-point' ].
			position := position + 1.
			self atEnd ifTrue: [ ^ self fail: #'IPv6-invalid-code-point' ] ].
	(length > 1 and: [ value < (16 raisedTo: length - 1) ]) ifTrue: [ self report: #'IPv6-piece-leading-zero' ].
	pieceIndex := pieceIndex + 1.
	pieces at: pieceIndex put: value
]
