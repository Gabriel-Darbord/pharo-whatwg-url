"
I test WhatwgNodePatternComparison on answers that Node 26.0.0 gave, one for each way in which it does not follow the standard.
"
Class {
	#name : 'WhatwgNodePatternComparisonTest',
	#superclass : 'TestCase',
	#category : 'WhatwgUrl-Conformance-Tests',
	#package : 'WhatwgUrl-Conformance-Tests'
}

{ #category : 'private' }
WhatwgNodePatternComparisonTest >> assert: aString isExplainedBy: aName [

	| comparison |
	comparison := self comparisonOf: aString.
	self assert: comparison differences size equals: 1.
	self assert: (comparison explanationOf: comparison differences first) equals: { aName }
]

{ #category : 'private' }
WhatwgNodePatternComparisonTest >> comparisonOf: aString [
	"aString has the lines of the script after the first one."

	| file |
	file := FileSystem memory / 'cases.jsonl'.
	file binaryWriteStreamDo: [ :out |
		out nextPutAll: ('["v26.0.0","17.0","14.6.202.33-node.19","3.4.4",1]' , String lf , (aString withLineEndings: String lf)) utf8Encoded ].
	^ WhatwgNodePatternComparison on: file
]

{ #category : 'tests' }
WhatwgNodePatternComparisonTest >> testAnUnexplainedDifference [
	"Only the last group is wrong."

	| comparison |
	comparison := self comparisonOf: '[{},null,false,"https://e.com/",null,[["*","*","*","*","*","*","*","*"],false,[["https",{"0":"https"}],["",{"0":""}],["",{"0":""}],["e.com",{"0":"e.com"}],["",{"0":""}],["/",{"0":"/"}],["",{"0":""}],["",{"0":null}]]]]'.
	self assert: comparison unexplained size equals: 1.
	self assert: (comparison explanations at: nil) equals: 1
]

{ #category : 'tests' }
WhatwgNodePatternComparisonTest >> testTheDeviationsInAPattern [

	self assert: '["{","https://e.com/a",false,"https://e.com/a",null,[["https","*","*","e.com","","/a","",""],false,[["https",{}],["",{"0":""}],["",{"0":""}],["e.com",{}],["",{}],["/a",{}],["",{}],["",{}]]]]' isExplainedBy: #openBrace.
	self assert: '[{"protocol":"http\t"},null,false,{"protocol":"http"},null,null]' isExplainedBy: #tabInProtocol.
	self assert: '[{"protocol":"file","pathname":"/:a?"},null,false,"file:///",null,[["file","*","*","*","*","/:a?","*","*"],false,[["file",{}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["/",{"a":null}],["",{"0":""}],["",{"0":""}]]]]' isExplainedBy: #fileScheme.
	self assert: '[{"protocol":"file","port":"0"},null,false,{"protocol":"file"},null,[["file","*","*","*","","*","*","*"],false,[["file",{}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["",{}],["",{"0":""}],["",{"0":""}],["",{"0":""}]]]]' isExplainedBy: #portOfFile.
	self assert: '[{"hostname":"1"},null,false,"https://1/",null,[["*","*","*","1","*","*","*","*"],false,false]]' isExplainedBy: #ipv4Host.
	self assert: '[{"port":"080"},null,false,{"port":"80"},null,null]' isExplainedBy: #portWithZero.
	self assert: '[{"search":"a''"},null,false,"https://e.com/?a''",null,[["*","*","*","*","*","*","a''","*"],false,false]]' isExplainedBy: #quoteInSearch.
	self assert: '[{"search":"?\\?a"},null,false,"https://e.com/??a",null,[["*","*","*","*","*","*","a","*"],false,false]]' isExplainedBy: #secondMark.
	self assert: '[{"hostname":"{a:b}?"},null,false,"https://ab/",null,[["*","*","*","a:b?","*","*","*","*"],false,[["https",{"0":"https"}],["",{"0":""}],["",{"0":""}],["ab",{"b":"b"}],["",{"0":""}],["/",{"0":"/"}],["",{"0":""}],["",{"0":""}]]]]' isExplainedBy: #prefixInBraces.
	self assert: '[{"pathname":"{/a:b}?"},null,false,"https://e.com/ab",null,[["*","*","*","*","*","/a:b?","*","*"],false,[["https",{"0":"https"}],["",{"0":""}],["",{"0":""}],["e.com",{"0":"e.com"}],["",{"0":""}],["/ab",{"b":"b"}],["",{"0":""}],["",{"0":""}]]]]' isExplainedBy: #prefixInBraces
]

{ #category : 'tests' }
WhatwgNodePatternComparisonTest >> testTheDeviationsInAnAddress [

	self assert: '[{},null,false,{"port":"\t"},null,[["*","*","*","*","*","*","*","*"],false,[["",{"0":""}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["",{"0":""}]]]]' isExplainedBy: #portOfTabs.
	self assert: '[{"pathname":"/a#b"},null,false,{"pathname":"/a#b"},null,[["*","*","*","*","*","/a","*","*"],false,[["",{"0":""}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["/a",{}],["",{"0":""}],["",{"0":""}]]]]' isExplainedBy: #pathAsAddress.
	self assert: '[{"protocol":"foo","pathname":"/a b"},null,false,"foo:/a b",null,[["foo","*","*","*","*","/a%20b","*","*"],false,[["foo",{}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["/a%20b",{}],["",{"0":""}],["",{"0":""}]]]]' isExplainedBy: #opaquePathAsAddress.
	self assert: '[{},null,false,{"baseURL":"https://e.com/#f"},null,[["*","*","*","*","*","*","*","*"],false,[["https",{"0":"https"}],["",{"0":""}],["",{"0":""}],["e.com",{"0":"e.com"}],["",{"0":""}],["/",{"0":"/"}],["",{"0":""}],["#f",{"0":"#f"}]]]]' isExplainedBy: #hashOfBase.
	self assert: '[{},null,false,"foo",null,[["*","*","*","*","*","*","*","*"],false,[["",{"0":""}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["/foo",{"0":"/foo"}],["",{"0":""}],["",{"0":""}]]]]' isExplainedBy: #missingBase.
	self assert: '[{},null,false,"x#y","data:a",[["*","*","*","*","*","*","*","*"],false,[["data",{"0":"data"}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["",{"0":""}],["a/x",{"0":"a/x"}],["",{"0":""}],["y",{"0":"y"}]]]]' isExplainedBy: #opaqueBase.
	self assert: '[{},null,false,"https://xn--99999999/",null,[["*","*","*","*","*","*","*","*"],false,false]]' isExplainedBy: #asciiDomain
]

{ #category : 'tests' }
WhatwgNodePatternComparisonTest >> testTheSameAnswers [

	| comparison |
	comparison := self comparisonOf: '[{"hostname":"*.\u4e2d.example"},null,false,"https://a.\u4e2d.example",null,[["*","*","*","*.xn--fiq.example","*","*","*","*"],false,[["https",{"0":"https"}],["",{"0":""}],["",{"0":""}],["a.xn--fiq.example",{"0":"a"}],["",{"0":""}],["/",{"0":"/"}],["",{"0":""}],["",{"0":""}]]]]
["(",null,false,"a:",null,null]
[{},null,false,{},"https://e.com/",[["*","*","*","*","*","*","*","*"],false,"error"]]'.
	self assert: comparison engine equals: #( 'v26.0.0' '17.0' '14.6.202.33-node.19' '3.4.4' 1 ).
	self assert: comparison count equals: 3.
	self assert: comparison refusals equals: 1.
	self assert: comparison matches equals: 1.
	self assertEmpty: comparison differences
]

{ #category : 'tests' }
WhatwgNodePatternComparisonTest >> testTwoDeviationsInOneDifference [

	| comparison |
	comparison := self comparisonOf: '[{"hostname":"1","port":"080"},null,false,"https://e.com/",null,null]
[{"hostname":"1","search":"a''"},null,false,"https://e.com/",null,[["*","*","*","1","*","*","a''","*"],false,false]]'.
	self assert: (comparison differences collect: [ :each | comparison explanationOf: each ] as: Array) equals: #( #( #portWithZero ) #( #ipv4Host #quoteInSearch ) ).
	self assert: (comparison explanations at: #quoteInSearch) equals: 1
]
