Extension { #name : 'WhatwgUrl' }

{ #category : '*WhatwgUrl-Inspector' }
WhatwgUrl >> inspectionParts: aBuilder [
	"The pane of the inspector that shows my parts."

	<inspectorPresentationOrder: 0 title: 'Parts'>
	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn title: 'Part' evaluated: #key)
				   width: 150;
				   yourself);
		  addColumn: (SpStringTableColumn title: 'Value' evaluated: #value);
		  items: (WhatwgUrlPartList on: self) rows;
		  beResizable;
		  yourself
]
