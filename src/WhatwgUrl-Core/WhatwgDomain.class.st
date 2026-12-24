"
I am a domain: the host of an address with a special scheme, when it is no IP address. My name is in ASCII, with Punycode for the other characters. #unicode shows it as it was meant.

```
(WhatwgHost fromString: 'faß.ExAmPlE') serialized >>> 'xn--fa-hia.example'
```
```
(WhatwgHost fromString: 'xn--fa-hia.example') unicode >>> 'faß.example'
```
"
Class {
	#name : 'WhatwgDomain',
	#superclass : 'WhatwgNamedHost',
	#category : 'WhatwgUrl-Core-Hosts',
	#package : 'WhatwgUrl-Core',
	#tag : 'Hosts'
}

{ #category : 'testing' }
WhatwgDomain >> isDomain [

	^ true
]

{ #category : 'testing' }
WhatwgDomain >> isStrictlyValid [
	"Standard, valid domain: answer true if I also pass the strict rules of UTS #46, on hyphens, on the characters of a host name and on lengths."

	^ (WhatwgIdna strict toAscii: name) hasErrors not
]

{ #category : 'accessing' }
WhatwgDomain >> labels [
	"Standard, domain labels. A dot at the end gives an empty label."

	^ name splitOn: $.
]

{ #category : 'converting' }
WhatwgDomain >> unicode [
	"Standard, domain to Unicode. A domain that has an error, such as xn--8i7caa, stays as it is."

	| result |
	result := WhatwgIdna lenient toUnicode: name.
	^ result hasErrors
		  ifTrue: [ name ]
		  ifFalse: [ result domain ]
]
