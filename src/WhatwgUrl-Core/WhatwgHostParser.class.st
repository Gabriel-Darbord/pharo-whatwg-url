"
I am the host parser of the URL Standard, with the parsers for IPv4, IPv6, opaque hosts and domains. I answer a WhatwgHost, or nil when the input is refused.

```
(WhatwgHostParser new parse: 'EXAMPLE.org' isOpaque: false) serialized >>> 'example.org'
```
"
Class {
	#name : 'WhatwgHostParser',
	#superclass : 'WhatwgValidatingParser',
	#classVars : [
		'ForbiddenDomainCodePoints',
		'ForbiddenHostCodePoints'
	],
	#category : 'WhatwgUrl-Core-Parser',
	#package : 'WhatwgUrl-Core',
	#tag : 'Parser'
}

{ #category : 'class initialization' }
WhatwgHostParser class >> initialize [
	"Standard, forbidden host code points and forbidden domain code points."

	| forbiddenHost |
	forbiddenHost := (#( 0 9 10 13 ) collect: [ :each | Character value: each ] as: String) , ' #/:<>?@[\]^|'.
	ForbiddenHostCodePoints := WhatwgCodePointSet with: forbiddenHost.
	ForbiddenDomainCodePoints := WhatwgCodePointSet new
		                             includeAll: forbiddenHost;
		                             includeAll: '%';
		                             includeFrom: 0 to: 16r1F;
		                             includeFrom: 16r7F to: 16r7F;
		                             yourself
]

{ #category : 'IPv4' }
WhatwgHostParser >> endsInNumber: aString [
	"Standard, ends in a number checker."

	| stop start |
	stop := aString size.
	(aString at: stop) = $. ifTrue: [ stop := stop - 1 ].
	(stop = 0 or: [ (aString at: stop) = $. ]) ifTrue: [ ^ false ].
	start := aString lastIndexOf: $. startingAt: stop ifAbsent: [ 0 ].
	^ self isNumber: (aString copyFrom: start + 1 to: stop)
]

{ #category : 'IPv4' }
WhatwgHostParser >> isNumber: aString [
	"Only digits are a number, even 09, which the IPv4 parser refuses later."

	(aString allSatisfy: [ :each | each between: $0 and: $9 ]) ifTrue: [ ^ true ].
	^ (self parseIPv4Number: aString) isNotNil
]

{ #category : 'parsing' }
WhatwgHostParser >> parse: aString isOpaque: aBoolean [
	"Standard, host parser. aBoolean says if aString comes from an address whose scheme is not special."

	(aString beginsWith: '[') ifTrue: [ ^ self parseBracketed: aString ].
	^ aBoolean
		  ifTrue: [ self parseOpaque: aString ]
		  ifFalse: [ self parseDomainOrIPv4: aString ]
]

{ #category : 'parsing' }
WhatwgHostParser >> parseBracketed: aString [
	"The first step of the host parser of the standard."

	| parser |
	aString last = $] ifFalse: [ ^ self fail: #'IPv6-unclosed' ].
	parser := WhatwgIPv6Parser new.
	parser recordErrorsIn: errors.
	^ (parser parse: (aString copyFrom: 2 to: aString size - 1)) ifNil: [ self failAs: parser ]
]

{ #category : 'domains' }
WhatwgHostParser >> parseDomain: aString [
	"Standard, domain parser, with beStrict false. Answer the domain in ASCII, or nil.
	A domain that is in ASCII is taken as it is, even when UTS #46 refuses it. Then the strict check gives only a validation error."

	| isAscii idna domain |
	isAscii := WhatwgCodePointSet isAscii: aString.
	isAscii
		ifTrue: [ domain := aString asLowercase asOctetString ]
		ifFalse: [
				idna := WhatwgIdna lenient toAscii: aString.
				idna hasErrors ifTrue: [ ^ self fail: #'domain-to-ASCII' details: idna errors ].
				domain := idna domain ].
	(domain isEmpty or: [ ForbiddenDomainCodePoints isFoundIn: domain ]) ifTrue: [
		^ self fail: #'domain-to-ASCII' details: (self strictErrorsIn: aString) ].
	self isRecording ifTrue: [
		(self strictErrorsIn: aString) ifNotEmpty: [ :details | self report: #'domain-to-ASCII' details: details ] ].
	^ domain
]

{ #category : 'parsing' }
WhatwgHostParser >> parseDomainOrIPv4: aString [
	"The last steps of the host parser of the standard."

	| domain ascii |
	domain := aString.
	(aString includes: $%) ifTrue: [
			self reportPercentEncodedByteIn: aString.
			domain := WhatwgPercentEncodeSet decode: aString ].
	ascii := (self parseDomain: domain) ifNil: [ ^ nil ].
	(self endsInNumber: ascii) ifFalse: [ ^ WhatwgDomain named: ascii ].
	(WhatwgCodePointSet isAscii: domain) ifFalse: [ self report: #'IPv4-non-ASCII-input' ].
	^ self parseIPv4: ascii
]

{ #category : 'IPv4' }
WhatwgHostParser >> parseIPv4: aString [
	"Standard, IPv4 parser. aString ends in a number."

	| parts numbers last |
	parts := aString splitOn: $..
	parts last ifEmpty: [
			self report: #'IPv4-empty-part'.
			parts := parts allButLast ].
	parts size < 4 ifTrue: [ self report: #'IPv4-too-few-parts' ].
	parts size > 4 ifTrue: [ ^ self fail: #'IPv4-too-many-parts' ].
	numbers := parts collect: [ :each | (self parseIPv4Part: each) ifNil: [ ^ self fail: #'IPv4-non-numeric-part' ] ].
	last := numbers last.
	numbers := numbers allButLast.
	((numbers anySatisfy: [ :each | each > 255 ]) or: [ last >= (256 raisedTo: 4 - numbers size) ]) ifTrue: [
		^ self fail: #'IPv4-out-of-range-part' ].
	last > 255 ifTrue: [ self report: #'IPv4-out-of-range-part' ].
	numbers withIndexDo: [ :each :index | last := last + (each * (256 raisedTo: 4 - index)) ].
	^ WhatwgIPv4Address value: last
]

{ #category : 'IPv4' }
WhatwgHostParser >> parseIPv4Number: aString [
	"Standard, IPv4 number parser. Answer nil when aString is no number. A number that is too great for an address is not computed to its end."

	| radix start value digit |
	aString ifEmpty: [ ^ nil ].
	radix := 10.
	start := 1.
	(aString size > 1 and: [ aString first = $0 ]) ifTrue: [
			('xX' includes: aString second)
				ifTrue: [
						radix := 16.
						start := 3 ]
				ifFalse: [
						radix := 8.
						start := 2 ] ].
	value := 0.
	start to: aString size do: [ :index |
			digit := WhatwgPercentEncodeSet hexValueOf: (aString at: index) asInteger.
			(digit between: 0 and: radix - 1) ifFalse: [ ^ nil ].
			value := value * radix + digit min: 16r100000000 ].
	^ value
]

{ #category : 'IPv4' }
WhatwgHostParser >> parseIPv4Part: aString [
	"Read a number, and report one that is not decimal: a zero before other characters says that it is octal or hexadecimal."

	| number |
	number := (self parseIPv4Number: aString) ifNil: [ ^ nil ].
	(aString size > 1 and: [ aString first = $0 ]) ifTrue: [ self report: #'IPv4-non-decimal-part' ].
	^ number
]

{ #category : 'parsing' }
WhatwgHostParser >> parseOpaque: aString [
	"Standard, opaque-host parser. The empty string gives the empty host."

	aString ifEmpty: [ ^ WhatwgEmptyHost default ].
	(ForbiddenHostCodePoints isFoundIn: aString) ifTrue: [ ^ self fail: #'host-invalid-code-point' ].
	self reportOpaqueUnitsIn: aString.
	^ WhatwgOpaqueHost named: (WhatwgPercentEncodeSet c0Control encode: aString)
]

{ #category : 'errors' }
WhatwgHostParser >> reportOpaqueUnitsIn: aString [
	"The standard reports a wrong character once, and a wrong percent sign once."

	| wrongIndexes |
	errors ifNil: [ ^ self ].
	wrongIndexes := (1 to: aString size) reject: [ :index | self isUrlUnitIn: aString at: index ].
	(wrongIndexes anySatisfy: [ :index | (aString at: index) ~= $% ]) ifTrue: [ self report: #'invalid-URL-unit' ].
	(wrongIndexes anySatisfy: [ :index | (aString at: index) = $% ]) ifTrue: [ self report: #'invalid-URL-unit' ]
]

{ #category : 'errors' }
WhatwgHostParser >> reportPercentEncodedByteIn: aString [

	errors ifNil: [ ^ self ].
	aString withIndexDo: [ :each :index |
		(each = $% and: [ self isPercentEncodedByteIn: aString at: index ]) ifTrue: [ ^ self report: #'domain-percent-encoded' ] ]
]

{ #category : 'domains' }
WhatwgHostParser >> strictErrorsIn: aString [
	"The first step of the domain parser of the standard."

	^ (WhatwgIdna strict toAscii: aString) errors
]
