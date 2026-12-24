"
I am what WhatwgIdna answers: a domain, and the errors that were found in it. UTS #46 goes on after an error, so the domain is there in any case. With errors it must not be used as a host.

An error is a status code of the test file of UTS #46, IdnaTestV2.txt: the letter of a part, and the number of the step that was not passed.

- P4: Punycode that cannot be read.
- V1 to V7: the validity criteria.
- U1: a character that a host name cannot have.
- A3: a character that Punycode cannot write.
- A4_1 and A4_2: the length of the domain, and of a label.
- B1 to B6: the rules on direction.
- C1 and C2: the rules on joiners.

```
(WhatwgIdna strict toAscii: 'a..b') errors asArray >>> #( 'A4_2' )
```
"
Class {
	#name : 'WhatwgIdnaResult',
	#superclass : 'Object',
	#instVars : [
		'domain',
		'errors'
	],
	#category : 'WhatwgUrl-Core-IDNA',
	#package : 'WhatwgUrl-Core',
	#tag : 'IDNA'
}

{ #category : 'accessing' }
WhatwgIdnaResult >> addError: aString [

	(errors includes: aString) ifFalse: [ errors add: aString ]
]

{ #category : 'accessing' }
WhatwgIdnaResult >> domain [

	^ domain
]

{ #category : 'accessing' }
WhatwgIdnaResult >> domain: aString [

	domain := aString
]

{ #category : 'accessing' }
WhatwgIdnaResult >> errors [
	"Answer the status codes, each one once."

	^ errors
]

{ #category : 'testing' }
WhatwgIdnaResult >> hasErrors [

	^ errors isNotEmpty
]

{ #category : 'initialization' }
WhatwgIdnaResult >> initialize [

	super initialize.
	errors := OrderedCollection new
]

{ #category : 'printing' }
WhatwgIdnaResult >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		print: domain.
	errors do: [ :each |
			aStream
				space;
				nextPutAll: each ]
]
