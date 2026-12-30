"
I write the generated methods of WhatwgUnicodeData from the files of the Unicode Character Database. The script scripts/unicode.sh of the repository gets them. See my superclass for the way to use me.

- IdnaMappingTable.txt gives the status and the mapping of each character.
- UnicodeData.txt gives the marks, the combining classes and the decompositions.
- DerivedNormalizationProps.txt gives the characters that are always in the form NFC, and the decompositions that are no composition.
- DerivedBidiClass.txt and DerivedJoiningType.txt give the properties for the rules on direction and on joiners.
- DerivedGeneralCategory.txt only shows that UnicodeData.txt, which does not say its version, is of the same one.

I refuse files that are not all of the version of the mapping table: see #checkFiles.
"
Class {
	#name : 'WhatwgUnicodeTableBuilder',
	#superclass : 'WhatwgTableBuilder',
	#instVars : [
		'properties'
	],
	#category : 'WhatwgUrl-Tools',
	#package : 'WhatwgUrl-Tools'
}

{ #category : 'reading' }
WhatwgUnicodeTableBuilder >> categories [
	"Answer the General_Category of each code point, from the file that says its version."

	| categories |
	categories := Array new: 16r110000 withAll: 'Cn'.
	self
		fieldsOf: 'DerivedGeneralCategory.txt'
		do: [ :first :last :fields | categories from: first + 1 to: last + 1 put: fields first ].
	^ categories
]

{ #category : 'reading' }
WhatwgUnicodeTableBuilder >> categoriesOfUnicodeData [
	"The same from UnicodeData.txt."

	| categories |
	categories := Array new: 16r110000 withAll: 'Cn'.
	self unicodeDataDo: [ :first :last :fields | categories from: first + 1 to: last + 1 put: fields third ].
	^ categories
]

{ #category : 'building' }
WhatwgUnicodeTableBuilder >> checkFiles [
	"The files must be of the version that the mapping table says. UnicodeData.txt does not say its version, so its categories must be those of DerivedGeneralCategory.txt: a new version of Unicode has new characters."

	self versionedFiles do: [ :each |
		(self versionOf: each) = self version ifFalse: [ self error: each , ' is not of Unicode ' , self version ] ].
	self categoriesOfUnicodeData = self categories ifFalse: [ self error: 'UnicodeData.txt is not of Unicode ' , self version ]
]

{ #category : 'reading' }
WhatwgUnicodeTableBuilder >> codePointsFrom: aString [

	^ aString substrings collect: [ :each | self codePointFrom: each ]
]

{ #category : 'tables' }
WhatwgUnicodeTableBuilder >> decompositionsTable [
	"The form that WhatwgUnicodeData>>#readDecompositions: reads. A decomposition with a name in angle brackets is not canonical."

	| excluded last |
	excluded := Set new.
	self
		fieldsOf: 'DerivedNormalizationProps.txt'
		do: [ :first :end :fields | fields first = 'Full_Composition_Exclusion' ifTrue: [ excluded addAll: (first to: end) ] ].
	last := 0.
	^ ByteArray streamContents: [ :out |
			  self unicodeDataDo: [ :first :end :fields |
					  | decomposition |
					  decomposition := fields sixth.
					  (decomposition isEmpty or: [ decomposition beginsWith: '<' ]) ifFalse: [
							  WhatwgCompactData writeInteger: first - last on: out.
							  self
								  writeCodePoints: (self codePointsFrom: decomposition)
								  near: first
								  flag: ((excluded includes: first)
										   ifTrue: [ 128 ]
										   ifFalse: [ 0 ])
								  on: out.
							  last := first ] ] ]
]

{ #category : 'reading' }
WhatwgUnicodeTableBuilder >> fieldsOf: aFileName do: aBlock [
	"Evaluate aBlock with the first code point, the last one, and the fields after them, for each line of data."

	(self linesOf: aFileName) do: [ :each | self parse: (each copyUpTo: $#) do: aBlock ]
]

{ #category : 'tables' }
WhatwgUnicodeTableBuilder >> mappingsTable [
	"The form that WhatwgUnicodeData>>#readMappings: reads."

	| last |
	last := 0.
	^ ByteArray streamContents: [ :out |
			  self fieldsOf: 'IdnaMappingTable.txt' do: [ :first :end :fields |
					  (#( 'mapped' 'deviation' ) includes: fields first) ifTrue: [
							  first to: end do: [ :codePoint |
									  WhatwgCompactData writeInteger: codePoint - last on: out.
									  self
										  writeCodePoints: (self codePointsFrom: fields second)
										  near: codePoint
										  flag: 0
										  on: out.
									  last := codePoint ] ] ] ]
]

{ #category : 'reading' }
WhatwgUnicodeTableBuilder >> missingFieldsOf: aFileName do: aBlock [
	"The same as #fieldsOf:do:, for the lines that give the value of the characters that the file does not list."

	(self linesOf: aFileName) do: [ :each |
		(each beginsWith: '# @missing: ') ifTrue: [ self parse: (each withoutPrefix: '# @missing: ') do: aBlock ] ]
]

{ #category : 'accessing' }
WhatwgUnicodeTableBuilder >> origin [

	^ 'the data files of Unicode ' , self version
]

{ #category : 'reading' }
WhatwgUnicodeTableBuilder >> parse: aString do: aBlock [

	| fields bounds |
	aString trimBoth ifEmpty: [ ^ self ].
	fields := (aString splitOn: $;) collect: [ :each | each trimBoth ].
	bounds := (fields first splitOn: '..') collect: [ :each | self codePointFrom: each ].
	aBlock value: bounds first value: bounds last value: fields allButFirst asArray
]

{ #category : 'tables' }
WhatwgUnicodeTableBuilder >> propertiesTable [
	"The form that WhatwgUnicodeData>>#readProperties: reads."

	| combinations rows runs start |
	combinations := OrderedDictionary new.
	rows := properties values asArray.
	runs := OrderedCollection new.
	start := 1.
	2 to: 16r110001 do: [ :index |
			(index > 16r110000 or: [ rows anySatisfy: [ :row | (row at: index) ~= (row at: start) ] ]) ifTrue: [
					| combination |
					combination := rows collect: [ :row | row at: start ].
					runs add: index - start -> (combinations at: combination ifAbsentPut: [ combinations size ]).
					start := index ] ].
	self assert: combinations size < 256.
	^ ByteArray streamContents: [ :out |
			  WhatwgCompactData writeInteger: combinations size on: out.
			  1 to: rows size do: [ :column | combinations keysDo: [ :each | out nextPut: (each at: column) ] ].
			  runs do: [ :each |
					  WhatwgCompactData writeInteger: each key on: out.
					  out nextPut: each value ] ]
]

{ #category : 'properties' }
WhatwgUnicodeTableBuilder >> readBidiClasses [
	"The lines for missing characters have the long names of the classes. A later line is stronger than one before it."

	| names longNames |
	names := WhatwgUnicodeData bidiClassNames.
	longNames := Dictionary newFromPairs:
		             #( 'Left_To_Right' 'L' 'Right_To_Left' 'R' 'Arabic_Letter' 'AL' 'European_Terminator' 'ET' ).
	self missingFieldsOf: 'DerivedBidiClass.txt' do: [ :first :last :fields |
			self
				set: #bidiClasses
				from: first
				to: last
				put: (names indexOf: (longNames at: fields first)) - 1 ].
	self fieldsOf: 'DerivedBidiClass.txt' do: [ :first :last :fields |
			self
				set: #bidiClasses
				from: first
				to: last
				put: (names indexOf: fields first ifAbsent: [ names size + 1 ]) - 1 ]
]

{ #category : 'properties' }
WhatwgUnicodeTableBuilder >> readProperties [
	"Each property is a row of one byte for each code point."

	properties := OrderedDictionary new.
	#( statuses marks bidiClasses joiningTypes combiningClasses quickChecks ) do: [ :each |
		properties at: each put: (ByteArray new: 16r110000) ].
	self readStatuses.
	self readBidiClasses.
	self fieldsOf: 'DerivedJoiningType.txt' do: [ :first :last :fields |
			self
				set: #joiningTypes
				from: first
				to: last
				put: (WhatwgUnicodeData joiningTypeNames indexOf: fields first) - 1 ].
	self fieldsOf: 'DerivedNormalizationProps.txt' do: [ :first :last :fields |
			fields first = 'NFC_QC' ifTrue: [
					self
						set: #quickChecks
						from: first
						to: last
						put: 1 ] ].
	self unicodeDataDo: [ :first :last :fields |
			(fields third beginsWith: 'M') ifTrue: [
					self
						set: #marks
						from: first
						to: last
						put: 1 ].
			self
				set: #combiningClasses
				from: first
				to: last
				put: fields fourth asInteger ]
]

{ #category : 'properties' }
WhatwgUnicodeTableBuilder >> readStatuses [

	self fieldsOf: 'IdnaMappingTable.txt' do: [ :first :last :fields |
			| status |
			status := WhatwgUnicodeData statusNames indexOf: fields first.
			status = 0 ifTrue: [ self error: 'Unknown status ' , fields first ].
			self
				set: #statuses
				from: first
				to: last
				put: status - 1 ]
]

{ #category : 'properties' }
WhatwgUnicodeTableBuilder >> set: aName from: first to: last put: aByte [

	(properties at: aName) from: first + 1 to: last + 1 put: aByte
]

{ #category : 'building' }
WhatwgUnicodeTableBuilder >> tables [
	"Answer the bytes that each generated method has."

	self readProperties.
	^ OrderedDictionary new
		  at: #propertiesData put: self propertiesTable;
		  at: #mappingsData put: self mappingsTable;
		  at: #decompositionsData put: self decompositionsTable;
		  yourself
]

{ #category : 'accessing' }
WhatwgUnicodeTableBuilder >> targetClass [

	^ WhatwgUnicodeData
]

{ #category : 'reading' }
WhatwgUnicodeTableBuilder >> unicodeDataDo: aBlock [
	"UnicodeData.txt has a form of its own: a range is two lines, named First and Last."

	| first |
	(self linesOf: 'UnicodeData.txt') do: [ :line |
			| fields codePoint |
			fields := line splitOn: $;.
			codePoint := self codePointFrom: fields first.
			(fields second endsWith: ', First>')
				ifTrue: [ first := codePoint ]
				ifFalse: [
						aBlock value: (first ifNil: [ codePoint ]) value: codePoint value: fields.
						first := nil ] ]
]

{ #category : 'building' }
WhatwgUnicodeTableBuilder >> values [

	^ super values
		  at: #unicodeVersion put: self version;
		  yourself
]

{ #category : 'reading' }
WhatwgUnicodeTableBuilder >> version [
	"Answer the version of Unicode that my files are of."

	^ self versionOf: 'IdnaMappingTable.txt'
]

{ #category : 'reading' }
WhatwgUnicodeTableBuilder >> versionOf: aFileName [
	"A file says its version in the name that is its first line, or in a line of its own. emoji-data.txt can leave out the last zero, as in 17.0."

	| lines title version |
	lines := self linesOf: aFileName.
	title := '# ' , (aFileName withoutSuffix: '.txt') , '-'.
	(lines first beginsWith: title) ifTrue: [ ^ (lines first withoutPrefix: title) withoutSuffix: '.txt' ].
	version := (lines detect: [ :each | each beginsWith: '# Version: ' ]) withoutPrefix: '# Version: '.
	^ (version occurrencesOf: $.) = 1
		  ifTrue: [ version , '.0' ]
		  ifFalse: [ version ]
]

{ #category : 'accessing' }
WhatwgUnicodeTableBuilder >> versionedFiles [
	"Answer the files that say their version, without the mapping table."

	^ #( 'DerivedNormalizationProps.txt' 'DerivedBidiClass.txt' 'DerivedJoiningType.txt' 'DerivedGeneralCategory.txt' )
]

{ #category : 'tables' }
WhatwgUnicodeTableBuilder >> writeCodePoints: codePoints near: aCodePoint flag: anInteger on: aStream [

	aStream nextPut: codePoints size + anInteger.
	codePoints do: [ :each | WhatwgCompactData writeSignedInteger: each - aCodePoint on: aStream ]
]
