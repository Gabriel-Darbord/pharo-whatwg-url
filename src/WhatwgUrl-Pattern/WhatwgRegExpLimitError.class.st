"
I say that a match was given up because it took too many steps. It is not known whether the text matches.

A regular expression with a back reference can need a number of steps that doubles with each character of the text. An answer that never comes would stop a whole server, so I am signalled instead. A pattern without a regular expression signals me only when it has very many parts and the address is very long. See `WhatwgRegExpMatcher class>>#stepLimitFor:states:`.
"
Class {
	#name : 'WhatwgRegExpLimitError',
	#superclass : 'Error',
	#category : 'WhatwgUrl-Pattern-RegExp',
	#package : 'WhatwgUrl-Pattern',
	#tag : 'RegExp'
}
