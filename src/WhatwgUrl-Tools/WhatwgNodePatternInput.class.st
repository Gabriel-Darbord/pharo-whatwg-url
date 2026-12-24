"
I process an address that is a dictionary as Node 26 does, with the mistakes that my WhatwgNodeDeviations name.
"
Class {
	#name : 'WhatwgNodePatternInput',
	#superclass : 'WhatwgPatternInput',
	#instVars : [
		'deviations'
	],
	#category : 'WhatwgUrl-Tools',
	#package : 'WhatwgUrl-Tools'
}

{ #category : 'initialization' }
WhatwgNodePatternInput >> deviations: aWhatwgNodeDeviations [

	deviations := aWhatwgNodeDeviations
]

{ #category : 'base' }
WhatwgNodePatternInput >> inherit [
	"Node takes the hash of the base with its first character, and does not remove it."

	super inherit.
	((deviations includes: #hashOfBase) and: [ base fragment isNotNil and: [ base fragment isNotEmpty ] ]) ifFalse: [ ^ self ].
	(#( #protocol #hostname #port #pathname #search #hash ) noneSatisfy: [ :each | values includesKey: each ]) ifTrue: [
		result at: #hash put: '#' , base fragment ]
]

{ #category : 'components' }
WhatwgNodePatternInput >> processHash: aString [

	^ deviations hash: aString
]

{ #category : 'components' }
WhatwgNodePatternInput >> processHostname: aString [

	^ deviations hostname: aString
]

{ #category : 'components' }
WhatwgNodePatternInput >> processPathname: aString protocol: aProtocol [

	aProtocol ifNil: [ ^ nil ].
	^ (aProtocol isEmpty or: [ WhatwgUrl isSpecialScheme: aProtocol ])
		  ifTrue: [ deviations pathname: aString ]
		  ifFalse: [ deviations opaquePathname: aString ]
]

{ #category : 'components' }
WhatwgNodePatternInput >> processPort: aString protocol: aProtocol [

	^ aProtocol ifNotNil: [ deviations port: aString scheme: aProtocol ]
]

{ #category : 'components' }
WhatwgNodePatternInput >> processProtocol: aString [

	^ deviations protocol: (aString withoutSuffix: ':')
]

{ #category : 'components' }
WhatwgNodePatternInput >> processSearch: aString [
	"Node removes the question mark once more after the search is in its canonical form."

	^ deviations withoutMark: '?' of: (deviations search: aString)
]
