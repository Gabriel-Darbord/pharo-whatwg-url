Extension { #name : 'WhatwgUrlPattern' }

{ #category : '*WhatwgUrl-Pattern-Inspector' }
WhatwgUrlPattern >> inspectionComponents: aBuilder [
	"The pane of the inspector that shows my components."

	<inspectorPresentationOrder: 0 title: 'Components'>
	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn title: 'Component' evaluated: #name)
				   width: 100;
				   yourself);
		  addColumn: (SpStringTableColumn title: 'Pattern' evaluated: #pattern);
		  addColumn: (SpStringTableColumn title: 'Groups' evaluated: [ :each | ', ' join: each groupNames ]);
		  addColumn: (SpStringTableColumn title: 'Regular expression' evaluated: [ :each | each regExp source ]);
		  items: components;
		  beResizable;
		  yourself
]
