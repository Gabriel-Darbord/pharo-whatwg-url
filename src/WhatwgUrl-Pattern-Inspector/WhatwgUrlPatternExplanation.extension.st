Extension { #name : 'WhatwgUrlPatternExplanation' }

{ #category : '*WhatwgUrl-Pattern-Inspector' }
WhatwgUrlPatternExplanation >> inspectionTrials: aBuilder [
	"The pane of the inspector that shows which components fail, and how far their patterns read. An address that is not valid has no components."

	<inspectorPresentationOrder: 0 title: 'Components'>
	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn title: 'Component' evaluated: #component)
				   width: 100;
				   yourself);
		  addColumn: ((SpStringTableColumn title: 'Matches' evaluated: [ :each |
						    each isMatch
							    ifTrue: [ 'yes' ]
							    ifFalse: [ 'no' ] ])
				   width: 80;
				   yourself);
		  addColumn: (SpStringTableColumn title: 'Pattern' evaluated: #pattern);
		  addColumn: (SpStringTableColumn title: 'Text' evaluated: #input);
		  addColumn: (SpStringTableColumn title: 'The pattern reads' evaluated: #readStart);
		  items: self trials;
		  beResizable;
		  yourself
]
