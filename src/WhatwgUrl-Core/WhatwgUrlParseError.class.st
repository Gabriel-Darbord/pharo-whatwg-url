"
I am signalled when a string is no address: WhatwgUrl class>>#fromString: and the messages like it. I know the input and the validation error of the URL Standard that refused it.

```
[ WhatwgUrl fromString: 'http://1.2.3.4.5/' ] on: WhatwgUrlParseError do: [ :error | error reason ] >>> #'IPv4-too-many-parts'
```

A program that expects such strings can also use #fromString:ifError:, which evaluates a block, or #parse:, which answers nil.
"
Class {
	#name : 'WhatwgUrlParseError',
	#superclass : 'Error',
	#instVars : [
		'input',
		'validationError'
	],
	#category : 'WhatwgUrl-Core-Url',
	#package : 'WhatwgUrl-Core',
	#tag : 'Url'
}

{ #category : 'accessing' }
WhatwgUrlParseError >> input [
	"Answer the string that is no address."

	^ input
]

{ #category : 'initialization' }
WhatwgUrlParseError >> input: aString validationError: aValidationError [

	input := aString.
	validationError := aValidationError
]

{ #category : 'accessing' }
WhatwgUrlParseError >> messageText [

	^ messageText ifNil: [
			  messageText := String streamContents: [ :out |
					                 out
						                 nextPutAll: 'Not a valid address: ';
						                 print: (input contractTo: 100);
						                 nextPutAll: ' ('.
					                 validationError printOn: out.
					                 out
						                 nextPutAll: '). ';
						                 nextPutAll: validationError description ] ]
]

{ #category : 'accessing' }
WhatwgUrlParseError >> reason [
	"Answer the name of the validation error in the standard."

	^ validationError name
]

{ #category : 'accessing' }
WhatwgUrlParseError >> validationError [
	"Answer the validation error that refused the input."

	^ validationError
]
