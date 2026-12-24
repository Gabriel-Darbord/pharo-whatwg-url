"
I test WhatwgIdna beside the suites of Unicode and of web-platform-tests.
"
Class {
	#name : 'WhatwgIdnaTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'private' }
WhatwgIdnaTest >> assert: aString toAscii: expected errors: codes [

	| result |
	result := WhatwgIdna strict toAscii: (self unicode: aString).
	self assert: result domain equals: expected.
	self assertCollection: result errors hasSameElements: codes
]

{ #category : 'tests' }
WhatwgIdnaTest >> testDirection [

	self assert: '\u05D0\u05D1.example' toAscii: 'xn--4dbc.example' errors: #(  ).
	self assert: (WhatwgIdna strict toAscii: (self unicode: '\u05D0a')) hasErrors.
	self assert: (WhatwgIdna strict toAscii: (self unicode: '1\u05D0')) hasErrors
]

{ #category : 'tests' }
WhatwgIdnaTest >> testJoiners [
	"RFC 5892, Appendix A: the two joiners stand after a virama, and U+200C also between letters that join."

	self assert: '\u0915\u094D\u200D\u0937' toAscii: 'xn--11b2ezcw70k' errors: #(  ).
	self assert: (WhatwgIdna strict toAscii: (self unicode: 'a\u200Db')) errors asArray equals: #( 'C2' ).
	self assert: (WhatwgIdna strict toAscii: (self unicode: 'a\u200Cb')) errors asArray equals: #( 'C1' )
]

{ #category : 'tests' }
WhatwgIdnaTest >> testJoinersCanBeAllowed [

	| idna |
	idna := WhatwgIdna strict checksJoiners: false.
	self deny: (idna toAscii: (self unicode: 'a\u200Db')) hasErrors
]

{ #category : 'tests' }
WhatwgIdnaTest >> testLengths [

	| label |
	label := String new: 63 withAll: $a.
	self assert: label toAscii: label errors: #(  ).
	self assert: label , 'a' toAscii: label , 'a' errors: #( 'A4_2' ).
	self assert: (WhatwgIdna strict toAscii: 'a..b') errors asArray equals: #( 'A4_2' ).
	self deny: (WhatwgIdna strict toAscii: ('.' join: {
					  label.
					  label.
					  label.
					  (label first: 61) })) hasErrors.
	self
		assert: (WhatwgIdna strict toAscii: ('.' join: {
						  label.
						  label.
						  label.
						  (label first: 62) })) errors asArray
		equals: #( 'A4_1' )
]

{ #category : 'tests' }
WhatwgIdnaTest >> testLenient [
	"Standard, domain to ASCII with beStrict false: the lengths, the hyphens and the rules of STD3 are free."

	{
		'a_b'.
		'-a-'.
		'ab--c'.
		(String new: 64 withAll: $a).
		'a..b' } do: [ :each |
			| result |
			result := WhatwgIdna lenient toAscii: each.
			self assert: result domain equals: each.
			self deny: result hasErrors.
			self assert: (WhatwgIdna strict toAscii: each) hasErrors ]
]

{ #category : 'tests' }
WhatwgIdnaTest >> testToAscii [

	self assert: 'Fa\u00DF.Example' toAscii: 'xn--fa-hia.example' errors: #(  ).
	self assert: 'B\u00FCcher.de' toAscii: 'xn--bcher-kva.de' errors: #(  ).
	self assert: 'Bu\u0308cher.de' toAscii: 'xn--bcher-kva.de' errors: #(  ).
	self assert: '\u65E5\u672C\u8A9E\u3002\uFF2A\uFF30' toAscii: 'xn--wgv71a119e.jp' errors: #(  )
]

{ #category : 'tests' }
WhatwgIdnaTest >> testToUnicode [

	| result |
	result := WhatwgIdna strict toUnicode: 'XN--Bcher-KVA.example'.
	self assert: result domain equals: (self unicode: 'b\u00FCcher.example').
	self deny: result hasErrors
]

{ #category : 'tests' }
WhatwgIdnaTest >> testToUnicodeKeepsALabelThatIsWrong [

	| result |
	result := WhatwgIdna strict toUnicode: 'xn--99999999.xn--bcher-kva'.
	self assert: result domain equals: (self unicode: 'xn--99999999.b\u00FCcher').
	self assert: result errors asArray equals: #( 'P4' )
]
