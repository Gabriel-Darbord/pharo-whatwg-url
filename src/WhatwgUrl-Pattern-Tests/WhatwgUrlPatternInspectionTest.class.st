"
I test the panes that the inspector shows for a pattern, for a match and for an explanation.
"
Class {
	#name : 'WhatwgUrlPatternInspectionTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Pattern-Tests',
	#package : 'WhatwgUrl-Pattern-Tests'
}

{ #category : 'private' }
WhatwgUrlPatternInspectionTest >> column: anIndex of: aTable [

	| column |
	column := aTable columns at: anIndex.
	^ aTable items collect: [ :each | (column evaluation value: each) asString ] as: Array
]

{ #category : 'private' }
WhatwgUrlPatternInspectionTest >> pattern [

	^ WhatwgUrlPattern from: 'https://example.com/books/:id?'
]

{ #category : 'tests' }
WhatwgUrlPatternInspectionTest >> testExplanation [

	| table |
	table := (self pattern explain: 'https://example.com/shops/1') inspectionTrials: SpPresenter new.
	self assert: (self column: 2 of: table) equals: #( 'yes' 'yes' 'yes' 'yes' 'yes' 'no' 'yes' 'yes' ).
	self assert: (self column: 5 of: table) sixth equals: '/'
]

{ #category : 'tests' }
WhatwgUrlPatternInspectionTest >> testExplanationOfAnAddressThatIsNotValid [

	self assertEmpty: ((self pattern explain: 'nowhere') inspectionTrials: SpPresenter new) items
]

{ #category : 'tests' }
WhatwgUrlPatternInspectionTest >> testMatch [

	| table |
	table := (self pattern exec: 'https://example.com/books') inspectionGroups: SpPresenter new.
	self assert: (self column: 1 of: table) equals: #( 'username' 'password' 'pathname' 'search' 'hash' ).
	self assert: (self column: 2 of: table) equals: #( '0' '0' 'id' '0' '0' ).
	self assert: (self column: 3 of: table) equals: #( '''''' '''''' 'nil' '''''' '''''' )
]

{ #category : 'tests' }
WhatwgUrlPatternInspectionTest >> testPattern [

	| table |
	table := self pattern inspectionComponents: SpPresenter new.
	self assert: (self column: 1 of: table) equals: (WhatwgUrlPattern componentNames collect: [ :each | each asString ] as: Array).
	self assert: (self column: 2 of: table) equals: #( 'https' '*' '*' 'example.com' '' '/books/:id?' '*' '*' ).
	self assert: (self column: 3 of: table) equals: #( '' '0' '0' '' '' 'id' '0' '0' )
]

{ #category : 'tests' }
WhatwgUrlPatternInspectionTest >> testTheInspectorFindsThePanes [

	{
		WhatwgUrlPattern.
		WhatwgUrlPatternMatch.
		WhatwgUrlPatternExplanation } do: [ :each |
		self assert: (Pragma allNamed: #inspectorPresentationOrder:title: in: each) size equals: 1 ]
]
