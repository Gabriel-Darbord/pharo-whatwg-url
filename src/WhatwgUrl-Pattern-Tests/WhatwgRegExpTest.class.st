"
I test the matches of the regular expressions. The expected groups are those that ECMAScript gives.
"
Class {
	#name : 'WhatwgRegExpTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Pattern-Tests',
	#package : 'WhatwgUrl-Pattern-Tests'
}

{ #category : 'private' }
WhatwgRegExpTest >> assert: aSource on: aString gives: groups [
	"groups is nil when there is no match."

	self assert: ((WhatwgRegExp on: aSource) groupsOf: aString) equals: groups.
	self assert: ((WhatwgRegExp on: aSource) matches: aString) equals: groups isNotNil
]

{ #category : 'private' }
WhatwgRegExpTest >> assertIgnoringCase: aSource matches: aString [

	self assert: ((WhatwgRegExp on: aSource ignoringCase: true) matches: aString)
]

{ #category : 'private' }
WhatwgRegExpTest >> denyIgnoringCase: aSource matches: aString [

	self deny: ((WhatwgRegExp on: aSource ignoringCase: true) matches: aString)
]

{ #category : 'tests - groups' }
WhatwgRegExpTest >> testARepeatForgetsItsGroups [
	"ECMAScript, RepeatMatcher: each turn begins without the groups of the turn before."

	self assert: '^(z)((a+)?(b+)?(c))*$' on: 'zaacbbbcac' gives: #( 'z' 'ac' 'a' nil 'c' )
]

{ #category : 'tests - groups' }
WhatwgRegExpTest >> testAlternativesInOrder [

	self assert: '^(a|ab)(c|bcd)?' on: 'abcd' gives: #( 'a' 'bcd' ).
	self assert: '^(?:a|(b))$' on: 'a' gives: #( nil )
]

{ #category : 'tests - groups' }
WhatwgRegExpTest >> testAnEmptyGroupIsNotNil [

	self assert: '^(a*)(b)?$' on: '' gives: #( '' nil )
]

{ #category : 'tests - groups' }
WhatwgRegExpTest >> testAnEmptyTurnEndsARepeat [

	self assert: '^(a*)*$' on: 'b' gives: nil.
	self assert: '^(?:a?)*?b' on: 'aab' gives: #(  ).
	self assert: '^(a?b??)*$' on: 'ab' gives: #( 'b' )
]

{ #category : 'tests - groups' }
WhatwgRegExpTest >> testBackreferences [

	self assert: '^(a+)-\1$' on: 'aa-aa' gives: #( 'aa' ).
	self assert: '^(a+)-\1$' on: 'aa-a' gives: nil.
	self assert: '^(?<x>.)\k<x>$' on: 'bb' gives: #( 'b' ).
	self assert: '^\1(a)$' on: 'a' gives: #( 'a' )
]

{ #category : 'tests - groups' }
WhatwgRegExpTest >> testGreedyAndLazy [

	self assert: '^(a+)(a*)$' on: 'aaa' gives: #( 'aaa' '' ).
	self assert: '^(a+?)(a*)$' on: 'aaa' gives: #( 'a' 'aa' ).
	self assert: '^(a{2})(a{0,1})(a*)$' on: 'aaaa' gives: #( 'aa' 'a' 'a' )
]

{ #category : 'tests - case' }
WhatwgRegExpTest >> testIgnoringCase [

	self assertIgnoringCase: '^caf[A-Z]$' matches: 'CAFe'.
	self assertIgnoringCase: '^(a)\1$' matches: 'aA'.
	self denyIgnoringCase: '^(?-i:a)$' matches: 'A'.
	self assert: '^(?i:a)b$' on: 'Ab' gives: #(  ).
	self assert: '^(?i:a)b$' on: 'AB' gives: nil
]

{ #category : 'tests - assertions' }
WhatwgRegExpTest >> testLinesAndWords [

	self assert: '^a$' on: 'a' gives: #(  ).
	self assert: '^a\b.\Bb?' on: 'a--' gives: #(  ).
	self assert: '^a$' on: (String with: $a with: Character lf) gives: nil.
	self assert: '^(?m:a$)' on: (String with: $a with: Character lf) gives: #(  ).
	self assert: '^.$' on: Character lf asString gives: nil.
	self assert: '^(?s:.)$' on: Character lf asString gives: #(  )
]

{ #category : 'tests - assertions' }
WhatwgRegExpTest >> testLookingAhead [

	self assert: '^(?=(a+))a*b\1' on: 'aabaac' gives: #( 'aa' ).
	self assert: '^(?!(a)b)a' on: 'ac' gives: #( nil ).
	self assert: '^(?!(a)b)a' on: 'ab' gives: nil
]

{ #category : 'tests - assertions' }
WhatwgRegExpTest >> testLookingBehind [
	"What is behind is read from the right to the left, so the second group is the greedy one."

	self assert: '^\d+(?<=(\d+)(\d+))$' on: '1053' gives: #( '1' '053' ).
	self assert: '^a.(?<!b)$' on: 'ab' gives: nil
]

{ #category : 'tests - sets' }
WhatwgRegExpTest >> testOperationsOnSets [

	self assert: '^[\w--\d]+' on: 'ab1' gives: #(  ).
	self assert: '^[\w--\d]+$' on: 'ab1' gives: nil.
	self assert: '^[[a-f]&&[d-z]]+$' on: 'def' gives: #(  ).
	self assert: '^[[a-f]&&[d-z]]+$' on: 'cd' gives: nil.
	self assert: '^[^]$' on: 'a' gives: #(  ).
	self assert: '^[]' on: 'a' gives: nil
]

{ #category : 'tests - sets' }
WhatwgRegExpTest >> testProperties [

	self assert: '^\p{Lu}\p{Ll}\p{Nd}\P{L}$' on: 'Ab1-' gives: #(  ).
	self assert: '^\p{Script=Latin}+$' on: 'ab' gives: #(  ).
	self assert: '^\p{Script=Greek}' on: 'a' gives: nil.
	self assert: '^\p{ASCII_Hex_Digit}+$' on: 'beef0' gives: #(  )
]

{ #category : 'tests - case' }
WhatwgRegExpTest >> testSetsIgnoringCase [
	"The standard folds what is in \q{}, and it does not fold a general category that stands alone."

	self assertIgnoringCase: '^[\q{A}]$' matches: 'a'.
	self assertIgnoringCase: '^\P{Lu}$' matches: 'A'.
	self denyIgnoringCase: '^[^\P{Lu}]$' matches: 'A'
]

{ #category : 'tests - case' }
WhatwgRegExpTest >> testSimpleCaseFolding [
	"U+017F is a long s and U+212A is the sign for kelvin: they fold to s and k."

	self assertIgnoringCase: '^\u017F$' matches: 'S'.
	self assertIgnoringCase: '^\u212A$' matches: 'k'.
	self assert: '^\u212A$' on: 'k' gives: nil
]

{ #category : 'tests - sets' }
WhatwgRegExpTest >> testStringsInASet [
	"The longest string is tried first."

	self assert: '^([\q{a|abc|ab}])(.*)$' on: 'abcd' gives: #( 'abc' 'd' ).
	self assert: '^([[[a-c]\q{ab}]--\q{ab}])b$' on: 'ab' gives: #( 'a' )
]

{ #category : 'tests' }
WhatwgRegExpTest >> testTextThatIsNotAscii [

	self
		should: [ (WhatwgRegExp on: '^.') matches: (self unicode: '\u00E9') ]
		raise: Error
		whoseDescriptionIncludes: 'ASCII'
		description: 'A canonical component is always in ASCII'
]
