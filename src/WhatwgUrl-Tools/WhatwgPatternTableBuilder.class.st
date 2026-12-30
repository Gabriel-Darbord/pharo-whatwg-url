"
I write the generated methods of WhatwgPatternUnicodeData from the files of the Unicode Character Database. The script scripts/unicode.sh of the repository gets them. See WhatwgTableBuilder for the way to use me.

- DerivedCoreProperties.txt gives the characters that can be in the name of a group.
- PropertyValueAliases.txt gives the names of the categories and of the scripts.
- The other files give the members of each property that ECMAScript knows: see #binaryPropertyNames and #filesOfBinaryProperties.
"
Class {
	#name : 'WhatwgPatternTableBuilder',
	#superclass : 'WhatwgUnicodeTableBuilder',
	#category : 'WhatwgUrl-Tools',
	#package : 'WhatwgUrl-Tools'
}

{ #category : 'building' }
WhatwgPatternTableBuilder class >> buildFrom: aDirectory [
	"My tables and those of my superclass must be of one version of Unicode, so nobody can build mine alone."

	self superclass buildFrom: aDirectory
]

{ #category : 'building' }
WhatwgPatternTableBuilder class >> outdatedMethodsFrom: aDirectory [
	"Answer all the methods that #buildFrom: would change, so those of my superclass too."

	^ self superclass outdatedMethodsFrom: aDirectory
]

{ #category : 'reading' }
WhatwgPatternTableBuilder >> aliasesOf: aProperty do: aBlock [
	"Evaluate aBlock with the names of each value of a property, and with the short names of the values that it is made of."

	(self linesOf: 'PropertyValueAliases.txt') do: [ :line |
			| fields |
			fields := ((line copyUpTo: $#) splitOn: $;) collect: [ :each | each trimBoth ].
			fields first = aProperty ifTrue: [
					aBlock value: fields allButFirst asArray value: (((line includes: $#)
							  ifTrue: [ (line copyAfter: $#) splitOn: $| ]
							  ifFalse: [ { fields second } ]) collect: [ :each | each trimBoth ]) ] ]
]

{ #category : 'accessing' }
WhatwgPatternTableBuilder >> binaryPropertyNames [
	"ECMAScript, table Binary Unicode property aliases and their canonical property names. An implementation must know these names and no other."

	^ #( #( 'ASCII' ) #( 'ASCII_Hex_Digit' 'AHex' ) #( 'Alphabetic' 'Alpha' ) #( 'Any' ) #( 'Assigned' ) #( 'Bidi_Control'
	        'Bidi_C' ) #( 'Bidi_Mirrored' 'Bidi_M' ) #( 'Case_Ignorable' 'CI' ) #( 'Cased' ) #( 'Changes_When_Casefolded'
	        'CWCF' ) #( 'Changes_When_Casemapped' 'CWCM' ) #( 'Changes_When_Lowercased' 'CWL' ) #( 'Changes_When_NFKC_Casefolded'
	        'CWKCF' ) #( 'Changes_When_Titlecased' 'CWT' ) #( 'Changes_When_Uppercased' 'CWU' ) #( 'Dash' ) #( 'Default_Ignorable_Code_Point'
	        'DI' ) #( 'Deprecated' 'Dep' ) #( 'Diacritic' 'Dia' ) #( 'Emoji' ) #( 'Emoji_Component' 'EComp' )
	     #( 'Emoji_Modifier' 'EMod' ) #( 'Emoji_Modifier_Base' 'EBase' ) #( 'Emoji_Presentation' 'EPres' )
	     #( 'Extended_Pictographic' 'ExtPict' ) #( 'Extender' 'Ext' ) #( 'Grapheme_Base' 'Gr_Base' ) #( 'Grapheme_Extend'
	        'Gr_Ext' ) #( 'Hex_Digit' 'Hex' ) #( 'IDS_Binary_Operator' 'IDSB' ) #( 'IDS_Trinary_Operator' 'IDST' )
	     #( 'ID_Continue' 'IDC' ) #( 'ID_Start' 'IDS' ) #( 'Ideographic' 'Ideo' ) #( 'Join_Control' 'Join_C' )
	     #( 'Logical_Order_Exception' 'LOE' ) #( 'Lowercase' 'Lower' ) #( 'Math' ) #( 'Noncharacter_Code_Point'
	        'NChar' ) #( 'Pattern_Syntax' 'Pat_Syn' ) #( 'Pattern_White_Space' 'Pat_WS' ) #( 'Quotation_Mark' 'QMark' )
	     #( 'Radical' ) #( 'Regional_Indicator' 'RI' ) #( 'Sentence_Terminal' 'STerm' ) #( 'Soft_Dotted' 'SD' )
	     #( 'Terminal_Punctuation' 'Term' ) #( 'Unified_Ideograph' 'UIdeo' ) #( 'Uppercase' 'Upper' ) #( 'Variation_Selector'
	        'VS' ) #( 'White_Space' 'space' ) #( 'XID_Continue' 'XIDC' ) #( 'XID_Start' 'XIDS' ) )
]

{ #category : 'reading' }
WhatwgPatternTableBuilder >> bitsFrom: firstCodePoint to: lastCodePoint [
	"Answer the bits of the members of WhatwgPatternUnicodeData that are between these two."

	| result |
	result := 0.
	self targetClass members withIndexDo: [ :each :index |
		(each between: firstCodePoint and: lastCodePoint) ifTrue: [ result := result bitOr: (1 bitShift: index - 1) ] ].
	^ result
]

{ #category : 'building' }
WhatwgPatternTableBuilder >> build [
	"This leaves the methods of WhatwgUnicodeData as they are, so they must be of the same version."

	self assert: self version = WhatwgUnicodeData unicodeVersion.
	super build
]

{ #category : 'accessing' }
WhatwgPatternTableBuilder >> filesOfBinaryProperties [

	^ #( 'PropList.txt' 'DerivedCoreProperties.txt' 'DerivedBinaryProperties.txt' 'DerivedNormalizationProps.txt'
	     'emoji-data.txt' )
]

{ #category : 'tables' }
WhatwgPatternTableBuilder >> identifiersTable [
	"The form that WhatwgPatternUnicodeData>>#readIdentifiers: reads."

	| kinds last |
	kinds := ByteArray new: 16r110000.
	self fieldsOf: 'DerivedCoreProperties.txt' do: [ :first :end :fields |
			fields first = 'ID_Continue' ifTrue: [ first to: end do: [ :each | kinds at: each + 1 put: (1 max: (kinds at: each + 1)) ] ].
			fields first = 'ID_Start' ifTrue: [ kinds from: first + 1 to: end + 1 put: 2 ] ].
	last := 0.
	^ ByteArray streamContents: [ :out |
			  0 to: 16r10FFFF do: [ :codePoint |
					  (codePoint = 0 or: [ (kinds at: codePoint + 1) ~= (kinds at: codePoint) ]) ifTrue: [
							  WhatwgCompactData writeInteger: codePoint - last on: out.
							  out nextPut: (kinds at: codePoint + 1).
							  last := codePoint ] ] ]
]

{ #category : 'reading' }
WhatwgPatternTableBuilder >> membersIn: fileNames [
	"Answer a dictionary from each value or property that these files name to its members."

	| result |
	result := Dictionary new.
	fileNames do: [ :fileName |
			self fieldsOf: fileName do: [ :first :end :fields |
				result at: fields first put: ((result at: fields first ifAbsent: [ 0 ]) bitOr: (self bitsFrom: first to: end)) ] ].
	^ result
]

{ #category : 'tables' }
WhatwgPatternTableBuilder >> membersTable [
	"The form that WhatwgPatternUnicodeData>>#readMembers reads."

	^ (String streamContents: [ :out |
			   self writeCategoriesOn: out.
			   self writeScriptsOn: out.
			   self writeBinaryPropertiesOn: out ]) utf8Encoded
]

{ #category : 'building' }
WhatwgPatternTableBuilder >> tables [

	^ OrderedDictionary new
		  at: #identifiersData put: self identifiersTable;
		  at: #membersData put: self membersTable;
		  yourself
]

{ #category : 'accessing' }
WhatwgPatternTableBuilder >> targetClass [

	^ WhatwgPatternUnicodeData
]

{ #category : 'building' }
WhatwgPatternTableBuilder >> values [
	"The version is the one of WhatwgUnicodeData, which comes from the same files: write no method for it."

	^ super values
		  removeKey: #unicodeVersion;
		  yourself
]

{ #category : 'accessing' }
WhatwgPatternTableBuilder >> versionedFiles [

	^ super versionedFiles , #( 'PropertyValueAliases.txt' 'Scripts.txt' 'ScriptExtensions.txt' ) , self filesOfBinaryProperties
]

{ #category : 'tables' }
WhatwgPatternTableBuilder >> writeBinaryPropertiesOn: aStream [

	| members all |
	members := self membersIn: self filesOfBinaryProperties.
	all := self bitsFrom: 0 to: 16r10FFFF.
	members
		at: 'Any' put: all;
		at: 'Assigned' put: all;
		at: 'ASCII' put: (self bitsFrom: 0 to: 127).
	self binaryPropertyNames do: [ :names | self writeNames: names members: (members at: names first) on: aStream ]
]

{ #category : 'tables' }
WhatwgPatternTableBuilder >> writeCategoriesOn: aStream [

	| members |
	members := self membersIn: #( 'DerivedGeneralCategory.txt' ).
	self aliasesOf: 'gc' do: [ :names :parts |
			self
				writeNames: (names collect: [ :each | 'gc=' , each ])
				members: (parts inject: 0 into: [ :sum :each | sum bitOr: (members at: each ifAbsent: [ 0 ]) ])
				on: aStream ]
]

{ #category : 'tables' }
WhatwgPatternTableBuilder >> writeNames: names members: anInteger on: aStream [

	names do: [ :each |
			aStream
				nextPutAll: each;
				space ].
	aStream
		nextPutAll: (anInteger printStringBase: 16);
		lf
]

{ #category : 'tables' }
WhatwgPatternTableBuilder >> writeScriptsOn: aStream [
	"No member of WhatwgPatternUnicodeData is in ScriptExtensions.txt, so its extensions are its script."

	| members |
	self fieldsOf: 'ScriptExtensions.txt' do: [ :first :end :fields | self assert: (self bitsFrom: first to: end) = 0 ].
	members := self membersIn: #( 'Scripts.txt' ).
	self aliasesOf: 'sc' do: [ :names :parts |
			self
				writeNames: (names flatCollect: [ :each |
							 {
								 ('sc=' , each).
								 ('scx=' , each) } ])
				members: (members at: names second ifAbsent: [ 0 ])
				on: aStream ]
]
