"
I cut a pattern string into components as Node 26 does, with the mistakes that my WhatwgNodeDeviations name.
"
Class {
	#name : 'WhatwgNodePatternConstructorParser',
	#superclass : 'WhatwgPatternConstructorParser',
	#instVars : [
		'deviations'
	],
	#category : 'WhatwgUrl-Tools',
	#package : 'WhatwgUrl-Tools'
}

{ #category : 'initialization' }
WhatwgNodePatternConstructorParser >> deviations: aWhatwgNodeDeviations [

	deviations := aWhatwgNodeDeviations
]

{ #category : 'private' }
WhatwgNodePatternConstructorParser >> hasSpecialProtocol [

	| protocol |
	protocol := WhatwgPatternComponent
		            name: #protocol
		            pattern: self componentString
		            encoder: [ :text | deviations protocol: text ]
		            options: WhatwgPatternOptions default
		            location: (self locationOf: #protocol).
	^ deviations matchesSpecialScheme: protocol
]

{ #category : 'parsing' }
WhatwgNodePatternConstructorParser >> readToken [
	"After an opening brace, Node also passes over the token after it. When this one is the end, it keeps nothing of the component."

	((deviations includes: #openBrace) and: [ (tokens at: index) is: #open ]) ifFalse: [ ^ super readToken ].
	groupDepth := groupDepth + 1.
	index := index + 1.
	((tokens at: index) is: #end) ifTrue: [
			state := #doneState.
			^ isMoved := true ].
	((tokens at: index) is: #close) ifFalse: [ ^ self ].
	groupDepth := groupDepth - 1.
	self perform: state
]
