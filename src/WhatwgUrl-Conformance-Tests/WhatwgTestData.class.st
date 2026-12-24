"
I find and read the official test files, which are in the directory data/ of the repository and not in the image.

I look in the directory that the environment variable WHATWG_URL_DATA names, then beside the directory from which my package was loaded, with Metacello or with Iceberg. See data/README.md for the origin of the files.
"
Class {
	#name : 'WhatwgTestData',
	#superclass : 'Object',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'accessing' }
WhatwgTestData class >> contentsOf: aPath [
	"Answer the text of a file in UTF-8. aPath begins in the directory data/, such as 'wpt/LICENSE.md'. The UTF-8 reader of Pharo leaves U+FEFF out, and one case has it, so my own decoder reads the file."

	^ WhatwgUtf8Encoding decode: (self directory / aPath binaryReadStreamDo: [ :in | in upToEnd ])
]

{ #category : 'accessing' }
WhatwgTestData class >> directory [

	^ self directoryCandidates detect: [ :each | (each / 'wpt' / 'LICENSE.md') exists ] ifNone: [
			  self error:
				  'The test files were not found. Set the environment variable WHATWG_URL_DATA to the directory data/ of the repository.' ]
]

{ #category : 'private' }
WhatwgTestData class >> directoryCandidates [

	^ Array streamContents: [ :out |
			  OSEnvironment current at: 'WHATWG_URL_DATA' ifPresent: [ :path | out nextPut: path asFileReference ].
			  self monticelloDirectories do: [ :each | out nextPut: each parent / 'data' ].
			  self icebergDirectories do: [ :each | out nextPut: each / 'data' ] ]
]

{ #category : 'private' }
WhatwgTestData class >> icebergDirectories [
	"The repositories of Iceberg that have my package and are on this disk."

	^ IceRepository registry
		  select: [ :each | each location isNotNil and: [ each includesPackageNamed: self package name ] ]
		  thenCollect: [ :each | each location ]
]

{ #category : 'accessing' }
WhatwgTestData class >> json: aPath [
	"Answer the cases of a JSON file. The strings among them are comments."

	^ (STONJSON fromString: (self contentsOf: aPath)) reject: [ :each | each isString ]
]

{ #category : 'accessing' }
WhatwgTestData class >> jsonWithSurrogates: aPath [
	"The same for a file that has surrogates without the other half. STONJSON refuses some of them when they are escaped, and keeps them when they are not. The two halves of a pair are one character, as they are for JavaScript."

	| parts text high |
	parts := (self contentsOf: aPath) splitOn: '\u'.
	text := String streamContents: [ :out |
			        out nextPutAll: parts first.
			        parts allButFirstDo: [ :each |
					        | codePoint |
					        codePoint := Integer readFrom: (each first: 4) radix: 16.
					        high ifNotNil: [
							        (codePoint between: 16rDC00 and: 16rDFFF)
								        ifTrue: [ codePoint := (high - 16rD800 bitShift: 10) + (codePoint - 16rDC00) + 16r10000 ]
								        ifFalse: [ out nextPut: (Character value: high) ].
							        high := nil ].
					        ((codePoint between: 16rD800 and: 16rDBFF) and: [ each size = 4 ])
						        ifTrue: [ high := codePoint ]
						        ifFalse: [ self write: codePoint before: (each allButFirst: 4) on: out ] ] ].
	^ (STONJSON fromString: text) reject: [ :each | each isString ]
]

{ #category : 'accessing' }
WhatwgTestData class >> linesOf: aPath [

	^ (self contentsOf: aPath) lines
]

{ #category : 'private' }
WhatwgTestData class >> monticelloDirectories [
	"The source directories from which Metacello loaded my package, with a location such as tonel://."

	^ self package mcWorkingCopy repositoryGroup repositories
		  select: [ :each | each isKindOf: MCDirectoryRepository ]
		  thenCollect: [ :each | each directory ]
]

{ #category : 'private' }
WhatwgTestData class >> write: aCodePoint before: aString on: out [
	"A character that JSON has to escape stays escaped."

	aCodePoint < 16rD800
		ifTrue: [
				out nextPutAll: '\u'.
				aCodePoint
					printOn: out
					base: 16
					length: 4
					padded: true ]
		ifFalse: [ out nextPut: (Character value: aCodePoint) ].
	out nextPutAll: aString
]
