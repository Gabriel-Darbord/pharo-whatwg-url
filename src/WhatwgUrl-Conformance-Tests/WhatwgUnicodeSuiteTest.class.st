"
I run the test files of Unicode, in data/unicode/: IdnaTestV2.txt for UTS #46, in both directions, and NormalizationTest.txt for the normalization form NFC.
"
Class {
	#name : 'WhatwgUnicodeSuiteTest',
	#superclass : 'WhatwgConformanceTest',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'private' }
WhatwgUnicodeSuiteTest >> idnaCases [
	"Answer an array for each line: the source, then the text and the codes of toUnicode, toAsciiN and toAsciiT. An empty column means the value of the column before it for the same thing."

	^ (self rowsOf: 'unicode/IdnaTestV2.txt') collect: [ :columns |
			  | case |
			  case := Array new: 7.
			  case at: 1 put: (self unescape: columns first).
			  #( 2 4 6 ) with: #( 1 2 4 ) do: [ :column :previous |
				  case at: column put: ((columns at: column) ifEmpty: [ case at: previous ] ifNotEmpty: [ :text | self unescape: text ]) ].
			  case at: 3 put: (self statusIn: columns third).
			  #( 5 7 ) do: [ :column |
				  case at: column put: ((columns at: column) ifEmpty: [ case at: column - 2 ] ifNotEmpty: [ :text | self statusIn: text ]) ].
			  case ]
]

{ #category : 'private' }
WhatwgUnicodeSuiteTest >> is: aResult expected: aString errors: codes [
	"The errors must be the same, but for two codes.
	X4_2: the file says that it stands where a toASCII error code was formerly being generated in toUnicode due to an empty label. UTS #46 has no such step.
	V4: UTS #46, 4.1, criterion 4 says: If not CheckHyphens, the label must not begin with 'xn--'. The file gives this error with CheckHyphens too, beside V2, for two names. It says of its codes that an implementation need only record that there is an error."

	^ aResult domain = aString and: [ aResult errors asSet = (codes copyWithoutAll: #( 'X4_2' 'V4' )) asSet ]
]

{ #category : 'private' }
WhatwgUnicodeSuiteTest >> normalizationCases [
	"Answer the five strings of each line."

	^ (self rowsOf: 'unicode/NormalizationTest.txt')
		  reject: [ :columns | columns first beginsWith: '@' ]
		  thenCollect: [ :columns | (columns first: 5) collect: [ :codePoints | self stringOf: codePoints ] ]
]

{ #category : 'private' }
WhatwgUnicodeSuiteTest >> rowsOf: aPath [
	"Answer the columns of each line, without the comments."

	^ Array streamContents: [ :out |
			  (WhatwgTestData linesOf: aPath) do: [ :each |
					  | line |
					  line := (each copyUpTo: $#) trimBoth.
					  line ifNotEmpty: [ out nextPut: ((line splitOn: $;) collect: [ :column | column trimBoth ]) ] ] ]
]

{ #category : 'private' }
WhatwgUnicodeSuiteTest >> statusIn: aString [
	"[B5, B6] gives two codes."

	^ aString substrings: '[], '
]

{ #category : 'private' }
WhatwgUnicodeSuiteTest >> stringOf: codePoints [

	^ codePoints substrings collect: [ :each | Character value: (Integer readFrom: each radix: 16) ] as: String
]

{ #category : 'tests' }
WhatwgUnicodeSuiteTest >> testEveryMappedCharacterHasItsMapping [
	"The statuses and the mappings are in two tables. A character that is mapped or a deviation in the first one must be in the second."

	| data |
	data := WhatwgUnicodeData current.
	self assertEmpty: ((0 to: 16r10FFFF) select: [ :each |
				 (#( 2 4 ) includes: (data statusOf: each)) and: [
						 [
							 data mappingOf: each.
							 false ]
							 on: KeyNotFound
							 do: [ :error | error return: true ] ] ])
]

{ #category : 'tests' }
WhatwgUnicodeSuiteTest >> testIdnaToAscii [
	"IdnaTestV2.txt, columns 4 and 5."

	self
		assertCases: self idnaCases
		count: 6396
		satisfy: [ :case | self is: (WhatwgIdna strict toAscii: case first) expected: (case at: 4) errors: (case at: 5) ]
]

{ #category : 'tests' }
WhatwgUnicodeSuiteTest >> testIdnaToAsciiTransitional [
	"IdnaTestV2.txt, columns 6 and 7."

	| idna |
	idna := WhatwgIdna strict
		        isTransitional: true;
		        yourself.
	self
		assertCases: self idnaCases
		count: 6396
		satisfy: [ :case | self is: (idna toAscii: case first) expected: (case at: 6) errors: (case at: 7) ]
]

{ #category : 'tests' }
WhatwgUnicodeSuiteTest >> testIdnaToUnicode [
	"IdnaTestV2.txt, columns 2 and 3."

	self
		assertCases: self idnaCases
		count: 6396
		satisfy: [ :case | self is: (WhatwgIdna strict toUnicode: case first) expected: (case at: 2) errors: (case at: 3) ]
]

{ #category : 'tests' }
WhatwgUnicodeSuiteTest >> testNormalization [
	"NormalizationTest.txt, the two lines for NFC under CONFORMANCE 1."

	self assertCases: self normalizationCases count: 20171 satisfy: [ :case |
			((1 to: 3) allSatisfy: [ :column | (WhatwgNormalizer nfc: (case at: column)) = case second ]) and: [
					((4 to: 5) allSatisfy: [ :column | (WhatwgNormalizer nfc: (case at: column)) = case fourth ]) and: [
						WhatwgNormalizer isNfc: case second ] ] ]
]

{ #category : 'tests' }
WhatwgUnicodeSuiteTest >> testNormalizationOfOtherCharacters [
	"NormalizationTest.txt, CONFORMANCE 2: a character that part 1 does not list stays as it is."

	| listed changed |
	listed := (self normalizationCases select: [ :case | case first size = 1 ] thenCollect: [ :case | case first first asInteger ])
		          asSet.
	changed := (0 to: 16r10FFFF) reject: [ :each |
			           (listed includes: each) or: [
					           (each between: 16rD800 and: 16rDFFF) or: [
							           | string |
							           string := (Character value: each) asString.
							           (WhatwgNormalizer nfc: string) = string ] ] ].
	self assertEmpty: changed
]

{ #category : 'tests' }
WhatwgUnicodeSuiteTest >> testUnicodeVersion [
	"Each generated method, and each file that tests them, must be of one version of Unicode. A generated method says its version in its comment."

	| version |
	version := WhatwgUnicodeData unicodeVersion.
	{
		(WhatwgUnicodeData -> #( propertiesData mappingsData decompositionsData unicodeVersion )).
		(WhatwgPatternUnicodeData -> #( identifiersData membersData )) } do: [ :each |
			each value do: [ :selector |
					self
						assert: ((each key class >> selector) sourceCode includesSubstring: ' from the data files of Unicode ' , version , '. ')
						description: selector , ' is not of Unicode ' , version ] ].
	self
		assert: ((WhatwgTestData linesOf: 'unicode/IdnaTestV2.txt') detect: [ :each | each beginsWith: '# Version: ' ])
		equals: '# Version: ' , version.
	self assert: (WhatwgTestData linesOf: 'unicode/NormalizationTest.txt') first equals: '# NormalizationTest-' , version , '.txt'
]

{ #category : 'private' }
WhatwgUnicodeSuiteTest >> unescape: aString [
	"The file writes some characters as \uXXXX or \x{XXXX}, and the empty string as two quotes."

	| input |
	aString = '""' ifTrue: [ ^ '' ].
	input := aString readStream.
	^ String streamContents: [ :out |
			  [ input atEnd ] whileFalse: [
					  out nextPutAll: (input upTo: $\).
					  input atEnd ifFalse: [
							  out nextPut: (Character value: (Integer
										    readFrom: (input next = $u
												     ifTrue: [ input next: 4 ]
												     ifFalse: [
														     input next.
														     input upTo: $} ])
										    radix: 16)) ] ] ]
]
