"
I test the builders of the tables of Unicode: they write all the tables or none, and only from files of one version. My files are in memory, and are those of a version 1.0.0 with one or two characters: the files of Unicode are not in the repository.

Two tests write the tables of the image. #tearDown puts the true ones back.
"
Class {
	#name : 'WhatwgTableBuilderTest',
	#superclass : 'TestCase',
	#instVars : [
		'directory',
		'sources'
	],
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'private' }
WhatwgTableBuilderTest >> generatedSources [
	"Answer the sources of the generated methods of each class."

	^ self targetClasses collect: [ :class |
		  (class class methods select: [ :each | each protocolName = 'generated' ] thenCollect: [ :each | each sourceCode ]) sorted ]
]

{ #category : 'running' }
WhatwgTableBuilderTest >> setUp [

	super setUp.
	sources := self generatedSources.
	directory := FileSystem memory root.
	self
		write: '# Version: 1.0.0' , String lf , '0041 ; mapped ; 0061' to: 'IdnaMappingTable.txt';
		write: '0041;LATIN CAPITAL LETTER A;Lu;0;L;;;;;N;;;;0061;' to: 'UnicodeData.txt';
		write: '# Version: 1.0' to: 'emoji-data.txt'.
	#( 'DerivedGeneralCategory' '0041 ; Lu' 'DerivedNormalizationProps' '0340 ; NFC_QC; N' 'DerivedBidiClass' '0041 ; L' 'DerivedJoiningType'
	   '0640 ; C' 'DerivedCoreProperties' '0041 ; ID_Start' 'PropertyValueAliases' 'gc ; Lu ; Uppercase_Letter'
	   'DerivedBinaryProperties' '' 'Scripts' '' 'ScriptExtensions' '' ) pairsDo: [ :name :line |
		self writeVersion: '1.0.0' and: line to: name ].
	self
		writeVersion: '1.0.0'
		and: (String lf join: (WhatwgPatternTableBuilder new binaryPropertyNames collect: [ :each | '0041 ; ' , each first ]))
		to: 'PropList'
]

{ #category : 'private' }
WhatwgTableBuilderTest >> shouldNotBuildWith: aString [
	"Building must fail with an error that has aString, and change nothing."

	self
		should: [ WhatwgUnicodeTableBuilder buildFrom: directory ]
		raise: Error
		whoseDescriptionIncludes: aString
		description: 'No error with ' , aString.
	self assert: self generatedSources equals: sources
]

{ #category : 'private' }
WhatwgTableBuilderTest >> targetClasses [

	^ {
		  WhatwgUnicodeData.
		  WhatwgPatternUnicodeData }
]

{ #category : 'running' }
WhatwgTableBuilderTest >> tearDown [
	"When a test fails, the tables of the image may be those of my files."

	self generatedSources = sources ifFalse: [
			self targetClasses with: sources do: [ :class :each |
					each do: [ :source | class class compile: source classified: 'generated' ].
					class reset ] ].
	super tearDown
]

{ #category : 'tests' }
WhatwgTableBuilderTest >> testBuild [
	"A builder alone changes its own class. That of the patterns refuses another version than the one of WhatwgUnicodeData."

	| pattern |
	pattern := WhatwgPatternTableBuilder new directory: directory.
	self should: [ pattern build ] raise: AssertionFailure.
	(WhatwgUnicodeTableBuilder new directory: directory) build.
	self assert: WhatwgUnicodeData unicodeVersion equals: '1.0.0'.
	self assert: self generatedSources second equals: sources second.
	pattern build.
	self assertEmpty: pattern outdatedMethods
]

{ #category : 'tests' }
WhatwgTableBuilderTest >> testBuildFrom [
	"Both classes answer for the tables of both, before and after."

	| builders |
	builders := {
		            WhatwgUnicodeTableBuilder.
		            WhatwgPatternTableBuilder }.
	builders do: [ :each |
			self
				assertCollection: (each outdatedMethodsFrom: directory)
				hasSameElements: #( propertiesData mappingsData decompositionsData identifiersData membersData ) ].
	WhatwgPatternTableBuilder buildFrom: directory.
	builders do: [ :each | self assertEmpty: (each outdatedMethodsFrom: directory) ].
	self assert: WhatwgUnicodeData unicodeVersion equals: '1.0.0'
]

{ #category : 'tests' }
WhatwgTableBuilderTest >> testFileOfAnotherVersion [

	#( 'DerivedNormalizationProps' 'DerivedBidiClass' 'DerivedJoiningType' 'DerivedGeneralCategory' 'DerivedCoreProperties'
	   'PropertyValueAliases' 'Scripts' 'ScriptExtensions' 'PropList' 'DerivedBinaryProperties' ) do: [ :each |
			| contents |
			contents := (directory / (each , '.txt')) contents.
			self writeVersion: '2.0.0' and: '' to: each.
			self shouldNotBuildWith: each , '.txt is not of Unicode 1.0.0'.
			self write: contents to: each , '.txt' ].
	self write: '# Version: 2.0' to: 'emoji-data.txt'.
	self shouldNotBuildWith: 'emoji-data.txt is not of Unicode 1.0.0'
]

{ #category : 'tests' }
WhatwgTableBuilderTest >> testMissingFile [

	(directory / 'DerivedCoreProperties.txt') delete.
	self shouldNotBuildWith: 'DerivedCoreProperties.txt'
]

{ #category : 'tests' }
WhatwgTableBuilderTest >> testUnicodeDataOfAnotherVersion [
	"This file does not say its version. Here it has a character less."

	self write: '' to: 'UnicodeData.txt'.
	self shouldNotBuildWith: 'UnicodeData.txt is not of Unicode 1.0.0'
]

{ #category : 'private' }
WhatwgTableBuilderTest >> write: aString to: aFileName [
	"Writing alone would leave the end of a longer file."

	(directory / aFileName)
		ensureDelete;
		writeStreamDo: [ :out | out nextPutAll: aString ]
]

{ #category : 'private' }
WhatwgTableBuilderTest >> writeVersion: aVersion and: aString to: aName [
	"The first line of most files of Unicode is their name with their version."

	self write: '# ' , aName , '-' , aVersion , '.txt' , String lf , aString to: aName , '.txt'
]
