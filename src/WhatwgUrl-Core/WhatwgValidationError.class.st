"
I am a validation error of the URL Standard, by its name there. I say that the input is not as it should be written. Only some of me make the parser refuse the input: see #isFailure.

```
(WhatwgUrl validationErrorsIn: 'https://example.org\a') first name >>> #'invalid-reverse-solidus'
```

- description says in a sentence what is wrong.
- details has the status codes of UTS #46 for the error domain-to-ASCII, such as V7. It is empty for the others.

My class side knows the names of all the errors of the standard: see #names.

I am no Exception. WhatwgUrlParseError is signalled when an address is refused.
"
Class {
	#name : 'WhatwgValidationError',
	#superclass : 'Object',
	#instVars : [
		'name',
		'description',
		'details',
		'failure'
	],
	#classVars : [
		'Descriptions'
	],
	#category : 'WhatwgUrl-Core-Parser',
	#package : 'WhatwgUrl-Core',
	#tag : 'Parser'
}

{ #category : 'class initialization' }
WhatwgValidationError class >> initialize [
	"URL Standard, 1.1 Writing: the names of the table there, in its order, with descriptions of our own."

	Descriptions := OrderedDictionary new.
	#( #'domain-to-ASCII' 'The domain is not a valid international host name.' #'domain-percent-encoded' 'The domain has a percent-encoded byte.'
	   #'host-invalid-code-point' 'An opaque host has a character that no host can have.'
	   #'IPv4-empty-part' 'An IPv4 address ends with a dot.' #'IPv4-too-few-parts' 'An IPv4 address has fewer than four parts.'
	   #'IPv4-too-many-parts' 'An IPv4 address has more than four parts.' #'IPv4-non-numeric-part' 'A part of an IPv4 address is not a number.'
	   #'IPv4-non-decimal-part' 'An IPv4 address has a hexadecimal or octal number.'
	   #'IPv4-out-of-range-part' 'A part of an IPv4 address is over 255.' #'IPv4-non-ASCII-input' 'An IPv4 address is written with characters that are not ASCII.'
	   #'IPv6-unclosed' 'An IPv6 address has no closing bracket.' #'IPv6-invalid-compression' 'An IPv6 address begins with a single colon.'
	   #'IPv6-too-many-pieces' 'An IPv6 address has more than eight pieces.' #'IPv6-multiple-compression'
	   'An IPv6 address has :: more than once.' #'IPv6-invalid-code-point' 'An IPv6 address has a character that is no hexadecimal digit and no colon, or ends too early.'
	   #'IPv6-too-few-pieces' 'An IPv6 address without :: has fewer than eight pieces.'
	   #'IPv6-piece-leading-zero' 'A piece of an IPv6 address begins with a zero that is not needed.'
	   #'IPv4-in-IPv6-too-many-pieces' 'An IPv6 address that ends with an IPv4 address has more than six pieces before it.'
	   #'IPv4-in-IPv6-invalid-code-point' 'The IPv4 address at the end of an IPv6 address has an empty part, a leading zero, a part too many or a character that is no digit.'
	   #'IPv4-in-IPv6-out-of-range-part' 'A part of the IPv4 address at the end of an IPv6 address is over 255.'
	   #'IPv4-in-IPv6-too-few-parts' 'The IPv4 address at the end of an IPv6 address has fewer than four parts.'
	   #'invalid-URL-unit' 'A character is not allowed there without percent encoding.'
	   #'special-scheme-missing-following-solidus' 'The scheme is not followed by two slashes.'
	   #'missing-scheme-non-relative-URL' 'The address has no scheme, and there is no base address that can complete it.'
	   #'invalid-reverse-solidus' 'A backslash is in the place of a slash.' #'invalid-credentials' 'The address has a user name or a password.'
	   #'host-missing' 'The address has no host, and its scheme needs one.' #'port-out-of-range' 'The port is over 65535.'
	   #'port-invalid' 'The port is not a number.' #'file-invalid-Windows-drive-letter' 'A relative address begins with a Windows drive letter, and its base is a file address.'
	   #'file-invalid-Windows-drive-letter-host' 'The host of a file address is a Windows drive letter.' ) pairsDo: [
		:key
		:description | Descriptions at: key put: description ]
]

{ #category : 'instance creation' }
WhatwgValidationError class >> named: aSymbol [

	^ self named: aSymbol details: #(  )
]

{ #category : 'instance creation' }
WhatwgValidationError class >> named: aSymbol details: aCollection [

	^ self new
		  setName: aSymbol description: (Descriptions at: aSymbol) details: aCollection;
		  yourself
]

{ #category : 'accessing' }
WhatwgValidationError class >> names [
	"Answer the names of all the validation errors of the standard, in its order."

	^ Descriptions keys
]

{ #category : 'initialization' }
WhatwgValidationError >> beFailure [

	failure := true
]

{ #category : 'accessing' }
WhatwgValidationError >> description [

	^ description
]

{ #category : 'accessing' }
WhatwgValidationError >> details [
	"Answer the status codes of UTS #46 that explain me, when I am about a domain."

	^ details
]

{ #category : 'initialization' }
WhatwgValidationError >> initialize [

	super initialize.
	failure := false
]

{ #category : 'testing' }
WhatwgValidationError >> isFailure [
	"Answer true when I made the parser refuse the input."

	^ failure
]

{ #category : 'accessing' }
WhatwgValidationError >> name [

	^ name
]

{ #category : 'printing' }
WhatwgValidationError >> printOn: aStream [

	aStream nextPutAll: name.
	details ifNotEmpty: [
			aStream nextPutAll: ' ('.
			details do: [ :each | aStream nextPutAll: each ] separatedBy: [ aStream space ].
			aStream nextPut: $) ].
	failure ifTrue: [ aStream nextPutAll: ', failure' ]
]

{ #category : 'initialization' }
WhatwgValidationError >> setName: aSymbol description: aString details: aCollection [

	name := aSymbol.
	description := aString.
	details := aCollection
]
