"
I compile a pattern as Node 26 does, with the mistakes that my WhatwgNodeDeviations name.
"
Class {
	#name : 'WhatwgNodePatternCompiler',
	#superclass : 'WhatwgPatternCompiler',
	#instVars : [
		'deviations'
	],
	#category : 'WhatwgUrl-Tools',
	#package : 'WhatwgUrl-Tools'
}

{ #category : 'private' }
WhatwgNodePatternCompiler >> compile: aName options: options encoder: aBlock [

	^ super
		  compile: aName
		  options: ((deviations includes: #prefixInBraces)
				   ifTrue: [ WhatwgNodePatternOptions from: options ]
				   ifFalse: [ options ])
		  encoder: ((#( #protocol #port #search #hash ) includes: aName)
				   ifTrue: [ [ :text | deviations perform: (aName , ':') asSymbol with: text ] ]
				   ifFalse: [ aBlock ])
]

{ #category : 'private' }
WhatwgNodePatternCompiler >> hostname [

	self hasIpv6Hostname ifTrue: [ ^ super hostname ].
	^ self compile: #hostname options: WhatwgPatternOptions hostname encoder: [ :text | deviations hostname: text ]
]

{ #category : 'private' }
WhatwgNodePatternCompiler >> keepMark: aMark of: aName [
	"Node takes the search and the hash of a base with their first character, and removes it later."

	| text |
	((deviations includes: #secondMark) and: [ (init includes: aName) not ]) ifFalse: [ ^ self ].
	text := strings at: aName ifAbsent: [ ^ self ].
	text ifNotEmpty: [ strings at: aName put: aMark , text ]
]

{ #category : 'private' }
WhatwgNodePatternCompiler >> pathnameAfter: aProtocolComponent [

	(deviations matchesSpecialScheme: aProtocolComponent) ifTrue: [
			^ self
				  compile: #pathname
				  options: (WhatwgPatternOptions pathname ignoresCase: isIgnoringCase)
				  encoder: [ :text | deviations pathname: text ] ].
	^ self compile: #pathname options: self caseOptions encoder: [ :text | deviations opaquePathname: text ]
]

{ #category : 'private' }
WhatwgNodePatternCompiler >> removeDefaultPort [
	"For Node, the scheme file has the default port 0."

	super removeDefaultPort.
	((deviations includes: #portOfFile) and: [
		 (strings at: #protocol ifAbsent: [ nil ]) = 'file' and: [ (strings at: #port ifAbsent: [ nil ]) = '0' ] ]) ifTrue: [
		strings at: #port put: '' ]
]

{ #category : 'initialization' }
WhatwgNodePatternCompiler >> setInit: anInit isIgnoringCase: aBoolean deviations: aWhatwgNodeDeviations [

	deviations := aWhatwgNodeDeviations.
	self setInit: anInit isIgnoringCase: aBoolean.
	self keepMark: '\?' of: #search.
	self keepMark: '#' of: #hash
]
