"
I am a pattern that makes the mistakes of Node 26 which my WhatwgNodeDeviations name. See this class.

```
(WhatwgNodeUrlPattern
	from: { #hostname -> '1' } asDictionary
	base: nil
	ignoreCase: false
	deviations: WhatwgNodeDeviations all) hostname >>> '1'
```
"
Class {
	#name : 'WhatwgNodeUrlPattern',
	#superclass : 'WhatwgUrlPattern',
	#instVars : [
		'deviations'
	],
	#category : 'WhatwgUrl-Tools',
	#package : 'WhatwgUrl-Tools'
}

{ #category : 'instance creation' }
WhatwgNodeUrlPattern class >> from: aStringOrDictionary base: aBaseUrlOrNil ignoreCase: aBoolean deviations: aWhatwgNodeDeviations [

	| init |
	init := aStringOrDictionary isString
		        ifTrue: [
				        self
					        initFrom: (WhatwgNodePatternConstructorParser new
							         deviations: aWhatwgNodeDeviations;
							         setInput: aStringOrDictionary;
							         parse)
					        of: aStringOrDictionary
					        base: aBaseUrlOrNil ]
		        ifFalse: [ self initFrom: aStringOrDictionary base: aBaseUrlOrNil ].
	^ self new
		  setInit: init isIgnoringCase: aBoolean deviations: aWhatwgNodeDeviations;
		  yourself
]

{ #category : 'initialization' }
WhatwgNodeUrlPattern >> setInit: anInit isIgnoringCase: aBoolean deviations: aWhatwgNodeDeviations [

	deviations := aWhatwgNodeDeviations.
	self setComponents: (WhatwgNodePatternCompiler new
			 setInit: anInit isIgnoringCase: aBoolean deviations: aWhatwgNodeDeviations;
			 components)
]

{ #category : 'private' }
WhatwgNodeUrlPattern >> valuesOf: anAddress base: aBaseUrlOrNil [

	anAddress isDictionary ifFalse: [ ^ deviations componentsOf: anAddress base: aBaseUrlOrNil ].
	aBaseUrlOrNil ifNotNil: [ ^ super valuesOf: anAddress base: aBaseUrlOrNil ].
	^ ((WhatwgNodePatternInput from: anAddress)
		   deviations: deviations;
		   process) ifNotNil: [ :values | WhatwgPatternInit componentNames collect: [ :each | values at: each ] ]
]
