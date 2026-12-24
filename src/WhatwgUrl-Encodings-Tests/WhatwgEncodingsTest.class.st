"
I test the encoders of the Encoding Standard that the query of an address can use.
"
Class {
	#name : 'WhatwgEncodingsTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Encodings-Tests',
	#package : 'WhatwgUrl-Encodings-Tests'
}

{ #category : 'tests' }
WhatwgEncodingsTest >> assert: aString in: aLabel gives: hexString [

	| bytes |
	bytes := ByteArray streamContents: [ :out |
			         (WhatwgEncoding named: aLabel)
				         encode: (self unicode: aString)
				         byteDo: [ :byte | out nextPut: byte ]
				         unmappableDo: [ :codePoint | self fail: codePoint printString ] ].
	self assert: bytes hex asLowercase equals: hexString
]

{ #category : 'tests' }
WhatwgEncodingsTest >> deny: aString in: aLabel [

	| refused |
	refused := 0.
	(WhatwgEncoding named: aLabel)
		encode: (self unicode: aString)
		byteDo: [ :byte | self fail ]
		unmappableDo: [ :codePoint | refused := refused + 1 ].
	self assert: refused equals: 1
]

{ #category : 'tests' }
WhatwgEncodingsTest >> testChinese [

	self assert: '\u4E2D\u20AC\uD83D\uDE00' in: 'gb18030' gives: 'd6d0a2e39439fc36'.
	self assert: '\u1E3F\uE7C7' in: 'gb18030' gives: 'a8bc8135f437'.
	self deny: '\uE5E5' in: 'gb18030'.
	self assert: '\u4E2D\u20AC' in: 'gb2312' gives: 'd6d080'.
	self deny: '\uD83D\uDE00' in: 'gbk'.
	self assert: 'a\u4E2D' in: 'big5' gives: '61a4a4'.
	self deny: '\u20AD' in: 'big5'
]

{ #category : 'tests' }
WhatwgEncodingsTest >> testDecodeOnly [

	#( 'utf-16' 'utf-16be' 'replacement' ) do: [ :each |
			self deny: (WhatwgEncoding named: each) isUtf8.
			self assert: (WhatwgEncoding named: each) outputEncoding isUtf8.
			self
				assert: (WhatwgPercentEncodeSet specialQuery encode: (self unicode: '\u00E9') using: (WhatwgEncoding named: each))
				equals: '%C3%A9' ]
]

{ #category : 'tests' }
WhatwgEncodingsTest >> testEveryIndexFindsItsCodePoints [
	"The pointer of a code point is a pointer that has this code point."

	#( 'big5' 'euc-kr' 'gb18030' 'jis0208' 'iso-2022-jp-katakana' 'ibm866' 'x-mac-cyrillic' ) do: [ :each |
			| index |
			index := WhatwgEncodingIndex named: each.
			index pointers keysAndValuesDo: [ :codePoint :pointer | self assert: (index codePointAt: pointer) equals: codePoint ] ]
]

{ #category : 'tests' }
WhatwgEncodingsTest >> testExamplesOfTheStandard [
	"URL Standard, 1.3 Percent-encoded bytes, the examples in other encodings."

	| shiftJis |
	shiftJis := WhatwgEncoding named: 'shift_jis'.
	self assert: (WhatwgPercentEncodeSet userinfo encode: ' ' using: shiftJis) equals: '%20'.
	self assert: (WhatwgPercentEncodeSet userinfo encode: (self unicode: '\u2261') using: shiftJis) equals: '%81%DF'.
	self assert: (WhatwgPercentEncodeSet userinfo encode: (self unicode: '\u203D') using: shiftJis) equals: '%26%238253%3B'.
	self
		assert: (WhatwgPercentEncodeSet userinfo encode: (self unicode: '\u00A5') using: (WhatwgEncoding named: 'iso-2022-jp'))
		equals: '%1B(J%5C%1B(B'.
	self
		assert: (WhatwgPercentEncodeSet formUrlencoded encode: (self unicode: '1+1 \u2261 2%20\u203D') using: shiftJis)
		equals: '1%2B1+%81%DF+2%2520%26%238253%3B'
]

{ #category : 'tests' }
WhatwgEncodingsTest >> testIso2022Jp [
	"The encoder writes an escape sequence when the set of characters changes, and at the end goes back to ASCII."

	self assert: 'a\u3042b' in: 'iso-2022-jp' gives: '611b244224221b284262'.
	self assert: '\u3042' in: 'iso-2022-jp' gives: '1b244224221b2842'.
	self assert: '\u00A5a\u203E' in: 'iso-2022-jp' gives: '1b284a5c617e1b2842'.
	self assert: '\uFF71' in: 'iso-2022-jp' gives: '1b244225221b2842'.
	self deny: '\u001B' in: 'iso-2022-jp'
]

{ #category : 'tests' }
WhatwgEncodingsTest >> testJapanese [

	self assert: 'a\u3042\uFF71' in: 'euc-jp' gives: '61a4a28eb1'.
	self assert: 'a\u3042\uFF71' in: 'shift_jis' gives: '6182a0b1'.
	self assert: '\u00A5\u203E' in: 'shift_jis' gives: '5c7e'.
	self assert: '\u2212' in: 'euc-jp' gives: 'a1dd'.
	self deny: '\u20AC' in: 'shift_jis'
]

{ #category : 'tests' }
WhatwgEncodingsTest >> testKorean [

	self assert: '\uAC00\uAC02' in: 'euc-kr' gives: 'b0a18141'.
	self deny: '\u20AD' in: 'euc-kr'
]

{ #category : 'tests' }
WhatwgEncodingsTest >> testLabels [
	"Encoding Standard, 4.2 Names and labels: 40 encodings with 228 labels. UTF-8 is in the core."

	| rows labels |
	rows := WhatwgLegacyEncoding allSubclasses flatCollect: [ :each |
			        (each class includesSelector: #labelsByName)
				        ifTrue: [ each labelsByName asArray ]
				        ifFalse: [ #(  ) ] ].
	labels := rows flatCollect: [ :each | each allButFirst ].
	self assert: rows size equals: 39.
	self assert: labels asSet size equals: labels size.
	labels do: [ :each |
		self
			assert: (WhatwgEncoding named: each asUppercase) name
			equals: (rows detect: [ :row | row allButFirst includes: each ]) first ]
]

{ #category : 'tests' }
WhatwgEncodingsTest >> testQueryOfAnAddress [

	self
		assert: (WhatwgUrl
				 fromString: (self unicode: 'https://x/\u4E2D?\u4E2D')
				 base: nil
				 encoding: (WhatwgEncoding named: 'gbk')
				 ifError: [ self fail ]) asString
		equals: 'https://x/%E4%B8%AD?%D6%D0'
]

{ #category : 'tests' }
WhatwgEncodingsTest >> testSingleByte [

	self assert: 'a\u00E9\u20AC' in: 'windows-1252' gives: '61e980'.
	self assert: 'a\u00E9' in: 'latin1' gives: '61e9'.
	self assert: '\u0416' in: 'koi8-r' gives: 'f6'.
	self assert: '\u05D0' in: 'iso-8859-8' gives: 'e0'.
	self assert: '\u0E01' in: 'windows-874' gives: 'a1'.
	self assert: '\u00E9' in: 'macintosh' gives: '8e'.
	self deny: '\u4E2D' in: 'windows-1252'.
	self deny: '\u20AC' in: 'iso-8859-2'
]

{ #category : 'tests' }
WhatwgEncodingsTest >> testUserDefined [

	self assert: 'a\uF780\uF7FF' in: 'x-user-defined' gives: '6180ff'.
	self deny: '\u0080' in: 'x-user-defined'
]
