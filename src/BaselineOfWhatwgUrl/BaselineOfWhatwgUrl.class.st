"
I say what to load for the URL Standard in Pharo.

- Core: addresses, hosts, international names and queries, with UTF-8.
- Encodings: the other encodings that the query of an address can have.
- Zinc: from a ZnUrl and back.
- Inspector: the pane that shows the parts of an address.
- Pattern: patterns that match addresses and give their parts, as URLPattern does in JavaScript, with the panes that show them in the inspector.
- Tools: what writes the methods with the tables, for a new version of Unicode, the comparisons with Node, and the measures of speed.
- Tests: all the packages with their tests. The tests of the official suites read the directory data/ of the repository.

default is all but Pattern, Tools and Tests.
"
Class {
	#name : 'BaselineOfWhatwgUrl',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfWhatwgUrl',
	#package : 'BaselineOfWhatwgUrl'
}

{ #category : 'baselines' }
BaselineOfWhatwgUrl >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				package: 'WhatwgUrl-Core';
				package: 'WhatwgUrl-Encodings' with: [ spec requires: #( 'WhatwgUrl-Core' ) ];
				package: 'WhatwgUrl-Zinc' with: [ spec requires: #( 'WhatwgUrl-Core' ) ];
				package: 'WhatwgUrl-Inspector' with: [ spec requires: #( 'WhatwgUrl-Core' ) ];
				package: 'WhatwgUrl-Pattern' with: [ spec requires: #( 'WhatwgUrl-Core' ) ];
				package: 'WhatwgUrl-Pattern-Inspector' with: [ spec requires: #( 'WhatwgUrl-Pattern' ) ];
				package: 'WhatwgUrl-Tools' with: [ spec requires: #( 'WhatwgUrl-Core' 'WhatwgUrl-Encodings' 'WhatwgUrl-Pattern' ) ];
				package: 'WhatwgUrl-Core-Tests' with: [ spec requires: #( 'WhatwgUrl-Core' ) ];
				package: 'WhatwgUrl-Encodings-Tests' with: [ spec requires: #( 'WhatwgUrl-Encodings' 'WhatwgUrl-Core-Tests' ) ];
				package: 'WhatwgUrl-Zinc-Tests' with: [ spec requires: #( 'WhatwgUrl-Zinc' 'WhatwgUrl-Core-Tests' ) ];
				package: 'WhatwgUrl-Inspector-Tests' with: [ spec requires: #( 'WhatwgUrl-Inspector' 'WhatwgUrl-Core-Tests' ) ];
				package: 'WhatwgUrl-Pattern-Tests'
				with: [ spec requires: #( 'WhatwgUrl-Pattern' 'WhatwgUrl-Pattern-Inspector' 'WhatwgUrl-Core-Tests' ) ];
				package: 'WhatwgUrl-Conformance-Tests'
				with: [
					spec requires: #( 'WhatwgUrl-Encodings' 'WhatwgUrl-Zinc' 'WhatwgUrl-Pattern' 'WhatwgUrl-Tools' 'WhatwgUrl-Core-Tests' ) ].
			spec
				group: 'default' with: #( 'Core' 'Encodings' 'Zinc' 'Inspector' );
				group: 'Core' with: #( 'WhatwgUrl-Core' );
				group: 'Encodings' with: #( 'WhatwgUrl-Encodings' );
				group: 'Zinc' with: #( 'WhatwgUrl-Zinc' );
				group: 'Inspector' with: #( 'WhatwgUrl-Inspector' );
				group: 'Pattern' with: #( 'WhatwgUrl-Pattern' 'WhatwgUrl-Pattern-Inspector' );
				group: 'Tools' with: #( 'WhatwgUrl-Tools' );
				group: 'Tests'
				with:
					#( 'default' 'Pattern' 'Tools' 'WhatwgUrl-Core-Tests' 'WhatwgUrl-Encodings-Tests' 'WhatwgUrl-Zinc-Tests'
					   'WhatwgUrl-Inspector-Tests' 'WhatwgUrl-Pattern-Tests' 'WhatwgUrl-Conformance-Tests' ) ]
]
