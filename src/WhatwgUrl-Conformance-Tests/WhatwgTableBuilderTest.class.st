"
I test that the builders of the tables of Unicode change no method when a file is missing or of another version. My files are in memory, and have one line of data each: the files of Unicode are not in the repository.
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
	"The files that WhatwgUnicodeTableBuilder reads itself. Those that only its subclass reads are missing."

	super setUp.
	sources := self generatedSources.
	directory := FileSystem memory root.
	self
		write: '# Version: 1.0.0' , String lf , '0041 ; mapped ; 0061' to: 'IdnaMappingTable.txt';
		write: '0041;LATIN CAPITAL LETTER A;Lu;0;L;;;;;N;;;;0061;' to: 'UnicodeData.txt';
		write: '0340 ; NFC_QC; N' to: 'DerivedNormalizationProps.txt';
		write: '0041 ; L' to: 'DerivedBidiClass.txt';
		write: '0640 ; C' to: 'DerivedJoiningType.txt'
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
WhatwgTableBuilderTest >> testFilesOfTwoVersions [

	self write: '# DerivedCoreProperties-2.0.0.txt' to: 'DerivedCoreProperties.txt'.
	self should: [ WhatwgUnicodeTableBuilder buildFrom: directory ] raise: AssertionFailure.
	self assert: self generatedSources equals: sources
]

{ #category : 'tests' }
WhatwgTableBuilderTest >> testMissingFile [

	{
		WhatwgUnicodeTableBuilder.
		WhatwgPatternTableBuilder } do: [ :each |
			self should: [ each buildFrom: directory ] raise: FileDoesNotExistException.
			self assert: self generatedSources equals: sources ]
]

{ #category : 'private' }
WhatwgTableBuilderTest >> write: aString to: aFileName [

	directory / aFileName writeStreamDo: [ :out | out nextPutAll: aString ]
]
