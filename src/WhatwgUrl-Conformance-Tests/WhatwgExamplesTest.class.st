"
I run the examples of the class comments and of the Markdown files of the repository. An example is a block of code with a line that ends in >>> and the expected result.
"
Class {
	#name : 'WhatwgExamplesTest',
	#superclass : 'WhatwgConformanceTest',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'private' }
WhatwgExamplesTest >> blocksIn: aString [
	"Answer the blocks of code between two lines of three backticks. A block with a language is taken only when it is Smalltalk."

	| blocks block isCode |
	blocks := OrderedCollection new.
	block := nil.
	isCode := false.
	aString linesDo: [ :line |
			(line beginsWith: '```')
				ifTrue: [
						block
							ifNil: [
									isCode := #( '```' '```smalltalk' ) includes: line trimBoth.
									block := OrderedCollection new ]
							ifNotNil: [
									isCode ifTrue: [ blocks add: (String cr join: block) ].
									block := nil ] ]
				ifFalse: [ block ifNotNil: [ block add: line ] ] ].
	^ blocks
]

{ #category : 'tests' }
WhatwgExamplesTest >> classes [

	^ (self packageOrganizer packages select: [ :each | each name beginsWith: 'WhatwgUrl-' ]) flatCollect: [ :each |
		  each definedClasses asArray ]
]

{ #category : 'tests' }
WhatwgExamplesTest >> evaluate: aString [

	^ self class compiler evaluate: aString
]

{ #category : 'tests' }
WhatwgExamplesTest >> examplesIn: aString [

	^ (self blocksIn: aString) select: [ :each | each includesSubstring: ' >>> ' ]
]

{ #category : 'tests' }
WhatwgExamplesTest >> isRight: anExample [

	| parts |
	parts := anExample splitOn: ' >>> '.
	^ parts size = 2 and: [ (self evaluate: parts first) = (self evaluate: parts second) ]
]

{ #category : 'tests' }
WhatwgExamplesTest >> markdownFiles [

	| root |
	root := WhatwgTestData directory parent.
	^ { (root / 'README.md') } , (root / 'docs' allChildrenMatching: '*.md')
]

{ #category : 'tests' }
WhatwgExamplesTest >> testClassComments [

	| examples |
	examples := self classes flatCollect: [ :each | self examplesIn: each comment ].
	self denyEmpty: examples.
	examples do: [ :each | self assert: (self isRight: each) description: each ]
]

{ #category : 'tests' }
WhatwgExamplesTest >> testMarkdownFiles [

	| examples |
	examples := self markdownFiles flatCollect: [ :each | self examplesIn: each contents withInternalLineEndings ].
	self denyEmpty: examples.
	examples do: [ :each | self assert: (self isRight: each) description: each ]
]
