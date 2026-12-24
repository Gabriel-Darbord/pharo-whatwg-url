Extension { #name : 'WhatwgUrlPatternMatch' }

{ #category : '*WhatwgUrl-Pattern-Inspector' }
WhatwgUrlPatternMatch >> inspectionGroupRows [
	"Answer an array of the component, the name and the value for each group."

	^ components flatCollect: [ :component |
			  component groups associations collect: [ :each |
					  {
						  component name.
						  each key.
						  each value } ] ]
]

{ #category : '*WhatwgUrl-Pattern-Inspector' }
WhatwgUrlPatternMatch >> inspectionGroups: aBuilder [
	"The pane of the inspector that shows the groups. A group that took no part in the match is nil, which is not an empty string."

	<inspectorPresentationOrder: 0 title: 'Groups'>
	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn title: 'Component' evaluated: #first)
				   width: 100;
				   yourself);
		  addColumn: ((SpStringTableColumn title: 'Group' evaluated: #second)
				   width: 100;
				   yourself);
		  addColumn: (SpStringTableColumn title: 'Value' evaluated: [ :each | each third printString ]);
		  items: self inspectionGroupRows;
		  beResizable;
		  yourself
]
