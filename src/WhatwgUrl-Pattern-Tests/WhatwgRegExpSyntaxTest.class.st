"
I test which regular expressions are right for ECMAScript with the flag v, and where the error is in the others.
"
Class {
	#name : 'WhatwgRegExpSyntaxTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Pattern-Tests',
	#package : 'WhatwgUrl-Pattern-Tests'
}

{ #category : 'private' }
WhatwgRegExpSyntaxTest >> assert: aString failsAt: aPosition [

	self
		should: [ WhatwgRegExp on: aString ]
		raise: WhatwgRegExpSyntaxError
		withExceptionDo: [ :error | self assert: error position equals: aPosition ]
]

{ #category : 'private' }
WhatwgRegExpSyntaxTest >> assertAccepted: anArray [

	anArray do: [ :each | self assert: (WhatwgRegExp on: each) source equals: each ]
]

{ #category : 'tests' }
WhatwgRegExpSyntaxTest >> testFormsOfOtherDialects [
	"They are refused, and never read as something else."

	#( '\Aa\z' '(?>a)' 'a++' '(?P<a>b)' '(?#a)' '\Qa\E' '(?i)a' '\h' ) do: [ :each |
		self should: [ WhatwgRegExp on: each ] raise: WhatwgRegExpSyntaxError ]
]

{ #category : 'tests' }
WhatwgRegExpSyntaxTest >> testGroups [

	self assert: '(a' failsAt: 3.
	self assert: 'a)' failsAt: 2.
	self assert: '(?<a>b)(?<a>c)' failsAt: 8.
	self assertAccepted: #( '(?<a>b)|(?<a>c)' ).
	self assert: '\k<a>' failsAt: 1.
	self assert: '(?ii:a)' failsAt: 3.
	self assert: '(?-:a)' failsAt: 3
]

{ #category : 'tests' }
WhatwgRegExpSyntaxTest >> testProperties [

	self assertAccepted: #( '\p{L}' '\p{Letter}' '\p{gc=Lu}' '\p{Script=Greek}' '\p{scx=Grek}' '\P{ASCII}' '\p{RGI_Emoji}' ).
	self assert: '\p{Nothing}' failsAt: 1.
	self assert: '\p{letter}' failsAt: 1.
	self assert: '\P{RGI_Emoji}' failsAt: 1.
	self assert: '\p' failsAt: 1
]

{ #category : 'tests' }
WhatwgRegExpSyntaxTest >> testQuantifiers [

	self assert: '*' failsAt: 1.
	self assert: 'a**' failsAt: 3.
	self assert: 'a{2,1}' failsAt: 2
]

{ #category : 'tests' }
WhatwgRegExpSyntaxTest >> testSets [

	self assertAccepted:
		#( '[a-z0-9_]' '[\w--\d]' '[\w&&[a-f]]' '[[a-z]--[aeiou]]' '[\q{abc|d|}]' '[\p{L}--\p{Lu}]' '[^\d]' '[\-\b]' ).
	self assert: '[a&&b--c]' failsAt: 6.
	self assert: '[z-a]' failsAt: 3.
	self assert: '[a' failsAt: 1.
	self assert: '[(]' failsAt: 2.
	self assert: '[a&&&b]' failsAt: 5.
	self assert: '[^\q{ab}]' failsAt: 1
]

{ #category : 'tests' }
WhatwgRegExpSyntaxTest >> testTheFlagVHasNoLooseForms [
	"Without the flag u or v, ECMAScript reads these as text."

	self assert: '\a' failsAt: 1.
	self assert: 'a{' failsAt: 2.
	self assert: '}' failsAt: 1.
	self assert: ']' failsAt: 1.
	self assert: '\1' failsAt: 1.
	self assert: '\01' failsAt: 1.
	self assert: '\u{110000}' failsAt: 1.
	self assert: '(?=a)*' failsAt: 6
]

{ #category : 'tests' }
WhatwgRegExpSyntaxTest >> testWhatIsAccepted [

	self assertAccepted:
		#( '' 'a|b||' 'a*?b+?c??d{2}e{2,}f{2,3}?' '(?:a)(b)(?<c>d)\k<c>\1' '(?=a)(?!b)(?<=c)(?<!d)' '^$\b\B' '\d\D\s\S\w\W.'
		   '\cA\x41\u0041\u{41}\0\t\/' '(?i:a)(?-i:b)(?ms-i:c)' '[]' '[^]' )
]
