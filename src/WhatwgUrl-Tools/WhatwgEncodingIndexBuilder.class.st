"
I write the generated methods of WhatwgEncodingIndex from the index files of the Encoding Standard. The script scripts/encodings.sh of the repository gets them. See my superclass for the way to use me.

Each table has the code points in the order of their pointers, as the difference with the code point before, and the code point 0 where the index has none. The ranges of gb18030 are pairs of a pointer and a code point.
"
Class {
	#name : 'WhatwgEncodingIndexBuilder',
	#superclass : 'WhatwgTableBuilder',
	#category : 'WhatwgUrl-Tools',
	#package : 'WhatwgUrl-Tools'
}

{ #category : 'tables' }
WhatwgEncodingIndexBuilder >> differencesOf: rows [

	| codePoints last |
	codePoints := Array new: rows last first + 1 withAll: 0.
	rows do: [ :each | codePoints at: each first + 1 put: each last ].
	last := 0.
	^ codePoints collect: [ :each |
			  | difference |
			  difference := each - last.
			  last := each.
			  difference ]
]

{ #category : 'accessing' }
WhatwgEncodingIndexBuilder >> indexNames [

	^ #( 'big5' 'euc-kr' 'gb18030' 'ibm866' 'iso-2022-jp-katakana' 'iso-8859-10' 'iso-8859-13' 'iso-8859-14' 'iso-8859-15'
	     'iso-8859-16' 'iso-8859-2' 'iso-8859-3' 'iso-8859-4' 'iso-8859-5' 'iso-8859-6' 'iso-8859-7' 'iso-8859-8' 'jis0208' 'koi8-r'
	     'koi8-u' 'macintosh' 'windows-1250' 'windows-1251' 'windows-1252' 'windows-1253' 'windows-1254' 'windows-1255'
	     'windows-1256' 'windows-1257' 'windows-1258' 'windows-874' 'x-mac-cyrillic' )
]

{ #category : 'accessing' }
WhatwgEncodingIndexBuilder >> origin [

	^ 'the index files of the Encoding Standard'
]

{ #category : 'reading' }
WhatwgEncodingIndexBuilder >> rowsOf: anIndexName [
	"Answer the pairs of a pointer and a code point."

	^ (self linesOf: 'index-' , anIndexName , '.txt')
		  select: [ :each | each isNotEmpty and: [ each first ~= $# ] ]
		  thenCollect: [ :each |
				  | fields |
				  fields := each trimBoth substrings.
				  {
					  fields first asInteger.
					  (self codePointFrom: (fields second withoutPrefix: '0x')) } ]
]

{ #category : 'building' }
WhatwgEncodingIndexBuilder >> tables [

	| tables |
	tables := OrderedDictionary new.
	self indexNames do: [ :each |
		tables at: (self targetClass selectorFor: each) put: (WhatwgCompactData bytesOf: (self differencesOf: (self rowsOf: each))) ].
	tables
		at: (self targetClass selectorFor: 'gb18030-ranges')
		put: (WhatwgCompactData bytesOf: ((self rowsOf: 'gb18030-ranges') flatCollect: [ :each | each ])).
	^ tables
]

{ #category : 'accessing' }
WhatwgEncodingIndexBuilder >> targetClass [

	^ WhatwgEncodingIndex
]
