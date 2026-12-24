"
I am a part of a regular expression after it is read. My subclasses are the kinds of parts.

I can become instructions with `compileBefore:on:`. The instruction that follows is given, so a regular expression is compiled from its end to its start.
"
Class {
	#name : 'WhatwgRegExpNode',
	#superclass : 'Object',
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}

{ #category : 'testing' }
WhatwgRegExpNode >> canBeEmpty [
	"Can I succeed without reading a character?"

	^ self subclassResponsibility
]

{ #category : 'compiling' }
WhatwgRegExpNode >> compileBefore: anInstruction on: aCompiler [
	"Answer the instruction that reads me and goes on with anInstruction."

	^ self subclassResponsibility
]

{ #category : 'compiling' }
WhatwgRegExpNode >> compileLoop: aLoopNode before: anInstruction on: aCompiler [
	"Answer the instruction that reads me as many times as aLoopNode says."

	^ aLoopNode compileGeneralBefore: anInstruction on: aCompiler
]

{ #category : 'accessing' }
WhatwgRegExpNode >> literal [
	"Answer the only character that I read, or nil when I can read something else."

	^ nil
]
