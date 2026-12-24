"
I test WhatwgNodeComparison on answers that Node 26.0.0 gave, one for each way in which it does not follow the standard.
"
Class {
	#name : 'WhatwgNodeComparisonTest',
	#superclass : 'TestCase',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'private' }
WhatwgNodeComparisonTest >> comparisonOf: aString [
	"aString has the lines of the script after the first one."

	| file |
	file := FileSystem memory / 'cases.jsonl'.
	file binaryWriteStreamDo: [ :out | out nextPutAll: ('["v26.0.0","17.0","3.4.4",1]' , String lf , aString) utf8Encoded ].
	^ WhatwgNodeComparison on: file
]

{ #category : 'tests' }
WhatwgNodeComparisonTest >> testAnUnexplainedDifference [

	| comparison |
	comparison := self comparisonOf: '["http://a/",null,null]'.
	self assert: comparison unexplained size equals: 1.
	self assert: (comparison explanations at: nil) equals: 1
]

{ #category : 'tests' }
WhatwgNodeComparisonTest >> testTheExplainedDifferences [

	| comparison |
	comparison := self comparisonOf: '["https://xn--99999999/",null,null]
["blob:https://xn--99999999/",null,["blob:https://xn--99999999/","null","blob:","","","","","","https://xn--99999999/","",""]]
["x#y","mailto:a@b",["mailto:a@b/x#y","null","mailto:","","","","","","a@b/x","","#y"]]
["/x","file:///C:d/e",["file:///C:d/x","null","file:","","","","","","/C:d/x","",""]]'.
	self assertEmpty: comparison unexplained.
	self assert: (comparison explanations at: #asciiDomain) equals: 2.
	self assert: (comparison explanations at: #opaqueBase) equals: 1.
	self assert: (comparison explanations at: #driveLetter) equals: 1
]

{ #category : 'tests' }
WhatwgNodeComparisonTest >> testTheSameAnswers [

	| comparison |
	comparison := self comparisonOf:
		              '["../b?q#f","http://a:81/c/d",["http://a:81/b?q#f","http://a:81","http:","","","a:81","a","81","/b","?q","#f"]]
["http://a b/",null,null]'.
	self assert: comparison engine equals: #( 'v26.0.0' '17.0' '3.4.4' 1 ).
	self assert: comparison count equals: 2.
	self assert: comparison refusals equals: 1.
	self assertEmpty: comparison differences
]
