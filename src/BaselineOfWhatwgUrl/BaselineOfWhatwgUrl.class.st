"
I say what to load for the URL Standard in Pharo.

- Core: addresses, hosts, international names and queries, with UTF-8.
- Encodings: the other encodings that the query of an address can have.
- Zinc: from a ZnUrl and back.
- Inspector: the pane that shows the parts of an address.
- Tools: what writes the methods with the tables, for a new version of Unicode, the comparison with Node, and the measures of speed.
- Tests: all the packages with their tests. The tests of the official suites read the directory data/ of the repository.

default is all but Tools and Tests.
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
				package: 'WhatwgUrl-Tools' with: [ spec requires: #( 'WhatwgUrl-Core' 'WhatwgUrl-Encodings' ) ];
				package: 'WhatwgUrl-Core-Tests' with: [ spec requires: #( 'WhatwgUrl-Core' ) ];
				package: 'WhatwgUrl-Encodings-Tests' with: [ spec requires: #( 'WhatwgUrl-Encodings' 'WhatwgUrl-Core-Tests' ) ];
				package: 'WhatwgUrl-Zinc-Tests' with: [ spec requires: #( 'WhatwgUrl-Zinc' 'WhatwgUrl-Core-Tests' ) ];
				package: 'WhatwgUrl-Inspector-Tests' with: [ spec requires: #( 'WhatwgUrl-Inspector' 'WhatwgUrl-Core-Tests' ) ];
				package: 'WhatwgUrl-Conformance-Tests'
				with: [ spec requires: #( 'WhatwgUrl-Encodings' 'WhatwgUrl-Zinc' 'WhatwgUrl-Tools' 'WhatwgUrl-Core-Tests' ) ].
			spec
				group: 'default' with: #( 'Core' 'Encodings' 'Zinc' 'Inspector' );
				group: 'Core' with: #( 'WhatwgUrl-Core' );
				group: 'Encodings' with: #( 'WhatwgUrl-Encodings' );
				group: 'Zinc' with: #( 'WhatwgUrl-Zinc' );
				group: 'Inspector' with: #( 'WhatwgUrl-Inspector' );
				group: 'Tools' with: #( 'WhatwgUrl-Tools' );
				group: 'Tests'
				with:
					#( 'default' 'Tools' 'WhatwgUrl-Core-Tests' 'WhatwgUrl-Encodings-Tests' 'WhatwgUrl-Zinc-Tests' 'WhatwgUrl-Inspector-Tests'
					   'WhatwgUrl-Conformance-Tests' ) ]
]
