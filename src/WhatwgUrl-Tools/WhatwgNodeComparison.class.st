"
I compare WhatwgUrl with the class URL of Node, on the addresses that the script scripts/node-cases.mjs of the repository makes at random.

	node scripts/node-cases.mjs 100000 1 > cases.jsonl

	(WhatwgNodeComparison on: 'cases.jsonl' asFileReference) differences

- engine has the versions of Node, of its Unicode and of its parser, and the seed of the addresses.
- count is the number of addresses, and refusals how many of them Node refuses.
- differences has an array for each address on which the two do not agree: the input, the base, the parts in Node, and the parts here. nil in place of the parts is a refusal.
"
Class {
	#name : 'WhatwgNodeComparison',
	#superclass : 'Object',
	#instVars : [
		'engine',
		'count',
		'refusals',
		'differences'
	],
	#category : 'WhatwgUrl-Tools',
	#package : 'WhatwgUrl-Tools'
}

{ #category : 'instance creation' }
WhatwgNodeComparison class >> on: aFileReference [

	^ self new
		  compareFile: aFileReference;
		  yourself
]

{ #category : 'comparing' }
WhatwgNodeComparison >> compareCase: anArray [
	"anArray has the input, the base or nil, and the parts in Node or nil."

	| url parts |
	url := anArray second ifNil: [ WhatwgUrl parse: anArray first ] ifNotNil: [ :base | WhatwgUrl parse: anArray first base: base ].
	parts := url ifNotNil: [ self partsOf: url ].
	count := count + 1.
	anArray third ifNil: [ refusals := refusals + 1 ].
	parts = anArray third ifFalse: [ differences add: (anArray copyWith: parts) ]
]

{ #category : 'comparing' }
WhatwgNodeComparison >> compareFile: aFileReference [

	| lines |
	lines := (WhatwgUtf8Encoding decode: (aFileReference binaryReadStreamDo: [ :in | in upToEnd ])) lines.
	engine := STONJSON fromString: lines first.
	lines allButFirstDo: [ :each | self compareCase: (STONJSON fromString: each) ]
]

{ #category : 'accessing' }
WhatwgNodeComparison >> count [

	^ count
]

{ #category : 'accessing' }
WhatwgNodeComparison >> differences [

	^ differences
]

{ #category : 'accessing' }
WhatwgNodeComparison >> engine [

	^ engine
]

{ #category : 'explaining' }
WhatwgNodeComparison >> explanationOf: aDifference [
	"Answer nil when nothing explains it. The three explanations are places where Node 26 does not do what the standard says."

	| base |
	base := aDifference second ifNotNil: [ :string | WhatwgUrl parse: string ].
	(self isAsciiDomain: aDifference base: base) ifTrue: [ ^ #asciiDomain ].
	base ifNil: [ ^ nil ].
	(self isOpaqueBase: aDifference base: base) ifTrue: [ ^ #opaqueBase ].
	(self isDriveLetter: base) ifTrue: [ ^ #driveLetter ].
	^ nil
]

{ #category : 'explaining' }
WhatwgNodeComparison >> explanations [
	"Answer a dictionary from each explanation, or nil, to how many differences it has."

	^ (differences collect: [ :each | self explanationOf: each ] as: Bag) valuesAndCounts
]

{ #category : 'initialization' }
WhatwgNodeComparison >> initialize [

	super initialize.
	count := 0.
	refusals := 0.
	differences := OrderedCollection new
]

{ #category : 'explaining' }
WhatwgNodeComparison >> isAsciiDomain: aDifference base: aBaseOrNil [
	"Standard, domain to ASCII: 'When beStrict is false and domain is an ASCII string, the algorithm returns domain lowercased regardless of Unicode ToASCII's outcome'. Node refuses such a domain when it has an xn-- label that is wrong. When the domain is inside a blob: address, only the origin tells: Node answers null."

	| url |
	url := WhatwgUrl parse: aDifference first base: aBaseOrNil.
	aDifference third ifNil: [
			^ {
				  aBaseOrNil.
				  url } anySatisfy: [ :each | self isRefusedDomainIn: each ] ].
	^ url isNotNil and: [ url scheme = 'blob' and: [ self isRefusedDomainIn: (WhatwgUrl parse: url pathname) ] ]
]

{ #category : 'explaining' }
WhatwgNodeComparison >> isDriveLetter: aBase [
	"Standard, file slash state: the first segment of the base is taken when it 'is a normalized Windows drive letter', which has two code points. Node also takes a longer segment that begins like one."

	^ aBase scheme = 'file' and: [
		  aBase segments isNotEmpty and: [ aBase segments first size > 2 and: [ aBase segments first second = $: ] ] ]
]

{ #category : 'explaining' }
WhatwgNodeComparison >> isOpaqueBase: aDifference base: aBase [
	"Standard, no scheme state: 'If base is null, or base has an opaque path and c is not U+0023 (#), missing-scheme-non-relative-URL validation error, return failure.' Node takes such an input when it has a # later."

	^ aDifference fourth isNil and: [
		  aBase hasOpaquePath and: [ (aDifference first includes: $#) and: [ aDifference first trimBoth first ~= $# ] ] ]
]

{ #category : 'explaining' }
WhatwgNodeComparison >> isRefusedDomainIn: aUrlOrNil [
	"Answer whether the host is a domain that Unicode ToASCII finds wrong."

	^ aUrlOrNil isNotNil and: [
			  aUrlOrNil parsedHost isNotNil and: [
				  aUrlOrNil parsedHost isDomain and: [ (WhatwgIdna lenient toAscii: aUrlOrNil hostname) hasErrors ] ] ]
]

{ #category : 'comparing' }
WhatwgNodeComparison >> partsOf: aUrl [
	"The parts in the order of the script."

	^ {
		  aUrl href.
		  aUrl origin asString.
		  aUrl protocol.
		  aUrl username.
		  aUrl password.
		  aUrl host.
		  aUrl hostname.
		  aUrl port.
		  aUrl pathname.
		  aUrl search.
		  aUrl hashPart }
]

{ #category : 'accessing' }
WhatwgNodeComparison >> refusals [

	^ refusals
]

{ #category : 'explaining' }
WhatwgNodeComparison >> unexplained [

	^ differences select: [ :each | (self explanationOf: each) isNil ]
]
