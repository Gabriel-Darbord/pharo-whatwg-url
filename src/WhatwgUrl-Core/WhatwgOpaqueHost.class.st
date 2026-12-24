"
I am the host of an address whose scheme is not special, as in git://github.com/. The standard does not read me: I can be in uppercase, and digits do not make me an IPv4 address.

```
(WhatwgUrl fromString: 'git://GitHub.com/') host >>> 'GitHub.com'
```
"
Class {
	#name : 'WhatwgOpaqueHost',
	#superclass : 'WhatwgNamedHost',
	#category : 'WhatwgUrl-Core-Hosts',
	#package : 'WhatwgUrl-Core',
	#tag : 'Hosts'
}

{ #category : 'testing' }
WhatwgOpaqueHost >> isOpaque [

	^ true
]
