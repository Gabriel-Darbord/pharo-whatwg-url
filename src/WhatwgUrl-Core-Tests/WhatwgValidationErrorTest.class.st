"
I test each validation error with the examples that the URL Standard gives in its table, 1.1 Writing.
"
Class {
	#name : 'WhatwgValidationErrorTest',
	#superclass : 'WhatwgTestCase',
	#category : 'WhatwgUrl-Core-Tests',
	#package : 'WhatwgUrl-Core-Tests'
}

{ #category : 'tests' }
WhatwgValidationErrorTest >> errorsIn: aStringOrPair [

	^ aStringOrPair isString
		  ifTrue: [ WhatwgUrl validationErrorsIn: (self unicode: aStringOrPair) ]
		  ifFalse: [ WhatwgUrl validationErrorsIn: (self unicode: aStringOrPair first) base: aStringOrPair second ]
]

{ #category : 'tests' }
WhatwgValidationErrorTest >> examples [
	"The examples of the table, in its order: the name, whether the parser fails, and the inputs. An array is an input and its base."

	^ #( #( #'domain-to-ASCII' true 'https://exa%23mple.org' ) #( #'domain-percent-encoded' false 'https://exam%70le.org' )
	     #( #'host-invalid-code-point' true 'foo://exa[mple.org' ) #( #'IPv4-empty-part' false 'https://127.0.0.1./' )
	     #( #'IPv4-too-few-parts' false 'https://1.2.3/' ) #( #'IPv4-too-many-parts' true 'https://1.2.3.4.5/' )
	     #( #'IPv4-non-numeric-part' true 'https://test.42' ) #( #'IPv4-non-decimal-part' false 'https://127.0.0x0.1' )
	     #( #'IPv4-out-of-range-part' true 'https://255.255.4000.1' ) #( #'IPv4-non-ASCII-input' false 'https://\u2460.\u2461.\u2462.\u2463' )
	     #( #'IPv6-unclosed' true 'https://[::1' ) #( #'IPv6-invalid-compression' true 'https://[:1]' )
	     #( #'IPv6-too-many-pieces' true 'https://[1:2:3:4:5:6:7:8:9]' )
	     #( #'IPv6-multiple-compression' true 'https://[1::1::1]' ) #( #'IPv6-invalid-code-point' true 'https://[1:2:3!:4]'
	        'https://[1:2:3:]' ) #( #'IPv6-too-few-pieces' true 'https://[1:2:3]' )
	     #( #'IPv6-piece-leading-zero' false 'https://[::01]' ) #( #'IPv4-in-IPv6-too-many-pieces' true 'https://[1:1:1:1:1:1:1:127.0.0.1]' )
	     #( #'IPv4-in-IPv6-invalid-code-point' true 'https://[ffff::.0.0.1]' 'https://[ffff::127.0.xyz.1]'
	        'https://[ffff::127.0xyz]' 'https://[ffff::127.00.0.1]' 'https://[ffff::127.0.0.1.2]' )
	     #( #'IPv4-in-IPv6-out-of-range-part' true 'https://[ffff::127.0.0.4000]' )
	     #( #'IPv4-in-IPv6-too-few-parts' true 'https://[ffff::127.0.0]' )
	     #( #'invalid-URL-unit' false 'https://example.org/>' ' https://example.org ' 'ht\u000Atps://example.org'
	        'https://example.org/%s' )
	     #( #'special-scheme-missing-following-solidus' false 'file:c:/my-secret-folder' 'https:example.org' #( 'https:foo.html'
	           'https://example.org/' ) )
	     #( #'missing-scheme-non-relative-URL' true '\uD83D\uDCA9' #( '\uD83D\uDCA9' 'mailto:user@example.org' ) )
	     #( #'invalid-reverse-solidus' false 'https://example.org\path\to\file' )
	     #( #'invalid-credentials' false 'https://user@example.org' 'ssh://user@example.org' )
	     #( #'host-missing' true 'https://#fragment' 'https://:443' 'https://user:pass@' )
	     #( #'port-out-of-range' true 'https://example.org:70000' ) #( #'port-invalid' true 'https://example.org:7z' )
	     #( #'file-invalid-Windows-drive-letter' false #( 'c|/path/to/file' 'file:///d:/' ) )
	     #( #'file-invalid-Windows-drive-letter-host' false 'file://c:' ) )
]

{ #category : 'tests' }
WhatwgValidationErrorTest >> testAFailureIsTheLastError [

	| errors |
	errors := self errorsIn: 'https://a@1.2.0x3.4.5\b'.
	self assert: errors last name equals: #'IPv4-too-many-parts'.
	self assert: errors last isFailure.
	self denyEmpty: errors allButLast.
	errors allButLast do: [ :each | self deny: each isFailure ]
]

{ #category : 'tests' }
WhatwgValidationErrorTest >> testDescriptions [

	WhatwgValidationError names do: [ :each | self denyEmpty: (WhatwgValidationError named: each) description ]
]

{ #category : 'tests' }
WhatwgValidationErrorTest >> testDetailsOfADomain [

	| error |
	error := (self errorsIn: 'https://a_b-.example/') first.
	self assert: error name equals: #'domain-to-ASCII'.
	self deny: error isFailure.
	self assertCollection: error details hasSameElements: #( 'U1' 'V3' )
]

{ #category : 'tests' }
WhatwgValidationErrorTest >> testEveryNameHasAnExample [

	self assert: (self examples collect: [ :each | each first ]) equals: WhatwgValidationError names asArray
]

{ #category : 'tests' }
WhatwgValidationErrorTest >> testExamplesOfTheStandard [

	self examples do: [ :each |
			(each allButFirst: 2) do: [ :input |
					| error |
					error := (self errorsIn: input) detect: [ :one | one name = each first ] ifNone: [ self fail: each first ].
					self assert: error isFailure equals: each second ] ]
]

{ #category : 'tests' }
WhatwgValidationErrorTest >> testValidAddressesHaveNoError [

	#( 'https://example.org/' 'https://example.org/a/b.c?d=e&f#g' 'mailto:a@b' 'file:///C:/a' 'https://[2001:db8::1]/'
	   'https://127.0.0.1:8080/' 'data:text/plain,a%20b' 'https://xn--fa-hia.example/' ) do: [ :each |
		self assertEmpty: (self errorsIn: each) ]
]
