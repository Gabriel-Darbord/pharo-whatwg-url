"
I am a host that is known by a name.
"
Class {
	#name : 'WhatwgNamedHost',
	#superclass : 'WhatwgHost',
	#instVars : [
		'name'
	],
	#category : 'WhatwgUrl-Core-Hosts',
	#package : 'WhatwgUrl-Core',
	#tag : 'Hosts'
}

{ #category : 'instance creation' }
WhatwgNamedHost class >> named: aString [
	"The host parser has checked aString."

	^ self new
		  setName: aString;
		  yourself
]

{ #category : 'converting' }
WhatwgNamedHost >> serialized [

	^ name
]

{ #category : 'initialization' }
WhatwgNamedHost >> setName: aString [

	name := aString
]
