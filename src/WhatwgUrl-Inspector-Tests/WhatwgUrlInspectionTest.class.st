"
I test the pane that the inspector shows for an address.
"
Class {
	#name : 'WhatwgUrlInspectionTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Inspector-Tests',
	#package : 'WhatwgUrl-Inspector-Tests'
}

{ #category : 'tests' }
WhatwgUrlInspectionTest >> rowsOf: aString [

	^ (WhatwgUrlPartList on: (WhatwgUrl fromString: aString)) rows asArray
]

{ #category : 'tests' }
WhatwgUrlInspectionTest >> testAllParts [

	self assert: (self rowsOf: 'https://me%40:pw@xn--fa-hia.example:81/a%20b/c?d=e+f&g#h') equals: {
			('Scheme' -> 'https').
			('User name' -> 'me@').
			('Password' -> 'pw').
			('Host' -> 'xn--fa-hia.example').
			('Host in Unicode' -> (self unicode: 'fa\u00DF.example')).
			('Port' -> '81').
			('Path' -> '/a%20b/c').
			('    Segment 1' -> 'a b').
			('    Segment 2' -> 'c').
			('Query' -> 'd=e+f&g').
			('    d' -> 'e f').
			('    g' -> '').
			('Fragment' -> 'h').
			('Origin' -> 'https://xn--fa-hia.example:81') }
]

{ #category : 'tests' }
WhatwgUrlInspectionTest >> testFewParts [

	self assert: (self rowsOf: 'http://x/') equals: {
			('Scheme' -> 'http').
			('Host' -> 'x').
			('Port' -> '80 (default)').
			('Path' -> '/').
			('Origin' -> 'http://x') }
]

{ #category : 'tests' }
WhatwgUrlInspectionTest >> testPane [

	| url table |
	url := WhatwgUrl fromString: 'mailto:a@b'.
	table := url inspectionParts: SpPresenter new.
	self assert: table items size equals: 3.
	self assert: (table columns collect: [ :each | each title ] as: Array) equals: #( 'Part' 'Value' )
]

{ #category : 'tests' }
WhatwgUrlInspectionTest >> testTheInspectorFindsThePane [

	self assert: ((Pragma allNamed: #inspectorPresentationOrder:title: in: WhatwgUrl) anySatisfy: [ :each |
			 each methodSelector = #inspectionParts: ])
]
