"
I carry over by hand the tests that web-platform-tests writes in JavaScript, in data/wpt/url/*.any.js. Each method names its test in a pragma:

	<wpt: 'urlsearchparams-append.any.js' title: 'Append same name'>

The title is the text of the file, with its escapes. WhatwgWptScriptCoverageTest compares the pragmas with the files, so a test that is missing makes it fail.

JavaScript makes strings of null, undefined and numbers when they are arguments. A method that needs this says what it does in its place.
"
Class {
	#name : 'WhatwgWptScriptTest',
	#superclass : 'WhatwgConformanceTest',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'testing' }
WhatwgWptScriptTest class >> isAbstract [

	^ self == WhatwgWptScriptTest
]

{ #category : 'private' }
WhatwgWptScriptTest >> assert: params gives: pairs [
	"pairs has arrays of a name and a value, with the escapes of JavaScript."

	self assert: params associations equals: (pairs collect: [ :each | (self unicode: each first) -> (self unicode: each second) ] as: Array)
]

{ #category : 'private' }
WhatwgWptScriptTest >> params: aString [

	^ WhatwgUrlSearchParams fromString: aString
]

{ #category : 'private' }
WhatwgWptScriptTest >> url: aString [

	^ WhatwgUrl fromString: aString
]
