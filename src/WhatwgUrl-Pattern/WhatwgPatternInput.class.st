"
I hold the components of an address to match, given one by one. A component that is missing is empty, and each is written in its canonical form.

```
(WhatwgPatternInput from: { 'protocol' -> 'HTTPS:' . 'port' -> '443' } asDictionary) process at: #port >>> ''
```

When a component cannot be written in this form, my result is nil: such an address matches no pattern.
"
Class {
	#name : 'WhatwgPatternInput',
	#superclass : 'WhatwgPatternInit',
	#category : 'WhatwgUrl-Pattern-Parser',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'Parser'
}

{ #category : 'processing' }
WhatwgPatternInput >> addDefaults [

	self class componentNames do: [ :each | result at: each put: '' ]
]

{ #category : 'base' }
WhatwgPatternInput >> escapeBase: aString [

	^ aString
]

{ #category : 'base' }
WhatwgPatternInput >> inherit [
	"Unlike a pattern, an address takes the username and the password of its base."

	super inherit.
	self inherit: #( #protocol #hostname #port #username #password )
]

{ #category : 'base' }
WhatwgPatternInput >> isAbsolutePathname: aString [

	^ aString beginsWith: '/'
]

{ #category : 'processing' }
WhatwgPatternInput >> process [
	"Answer nil when a component is refused."

	super process ifNil: [ ^ nil ].
	^ (result includes: nil) ifFalse: [ result ]
]

{ #category : 'components' }
WhatwgPatternInput >> processHash: aString [

	^ WhatwgPatternCanonicalizer hash: aString
]

{ #category : 'components' }
WhatwgPatternInput >> processHostname: aString [

	^ WhatwgPatternCanonicalizer hostname: aString
]

{ #category : 'components' }
WhatwgPatternInput >> processPassword: aString [

	^ WhatwgPatternCanonicalizer password: aString
]

{ #category : 'components' }
WhatwgPatternInput >> processPathname: aString protocol: aProtocol [
	"Without a protocol, the address is taken for one with a special scheme, as those of the web are."

	aProtocol ifNil: [ ^ nil ].
	^ (aProtocol isEmpty or: [ WhatwgUrl isSpecialScheme: aProtocol ])
		  ifTrue: [ WhatwgPatternCanonicalizer pathname: aString ]
		  ifFalse: [ WhatwgPatternCanonicalizer opaquePathname: aString ]
]

{ #category : 'components' }
WhatwgPatternInput >> processPort: aString protocol: aProtocol [
	"A protocol that is refused already refuses the address."

	^ aProtocol ifNotNil: [ WhatwgPatternCanonicalizer port: aString scheme: aProtocol ]
]

{ #category : 'components' }
WhatwgPatternInput >> processProtocol: aString [

	^ WhatwgPatternCanonicalizer protocol: (super processProtocol: aString)
]

{ #category : 'components' }
WhatwgPatternInput >> processSearch: aString [

	^ WhatwgPatternCanonicalizer search: aString
]

{ #category : 'components' }
WhatwgPatternInput >> processUsername: aString [

	^ WhatwgPatternCanonicalizer username: aString
]

{ #category : 'base' }
WhatwgPatternInput >> readBase: aString [

	^ WhatwgUrl parse: aString
]
