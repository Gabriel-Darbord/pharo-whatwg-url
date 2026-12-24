"
I am the basic URL parser of the URL Standard. WhatwgUrl uses me; an application does not need me.

The standard describes a machine that reads one code point at a time. I have one method for each of its states, under the name that the standard gives it. A method reads all that its state would read, up to the next delimiter, and sets the state that follows. That is the same result in fewer steps.

- position is the index of the next character to read. It never goes back over more than one part, so the time grows with the length of the input.
- state is the selector of the next method, or nil at the end.
- override is the state override of the standard: a setter of WhatwgUrl uses me from that state on, and nil means none.
- special says if the scheme that was read is a special one.
"
Class {
	#name : 'WhatwgUrlParser',
	#superclass : 'WhatwgValidatingParser',
	#instVars : [
		'input',
		'size',
		'position',
		'url',
		'base',
		'encoding',
		'override',
		'state',
		'special'
	],
	#classVars : [
		'AuthorityEnd',
		'NonDigits',
		'NonSchemeCodePoints',
		'PathEnd',
		'PathSeparator',
		'QueryOrFragment',
		'SpecialAuthorityEnd',
		'SpecialPathEnd',
		'SpecialPathSeparator',
		'TabOrNewline'
	],
	#category : 'WhatwgUrl-Core-Parser',
	#package : 'WhatwgUrl-Core',
	#tag : 'Parser'
}

{ #category : 'class initialization' }
WhatwgUrlParser class >> initialize [

	AuthorityEnd := WhatwgCodePointSet with: '/?#'.
	SpecialAuthorityEnd := WhatwgCodePointSet with: '/?#\'.
	PathEnd := AuthorityEnd.
	SpecialPathEnd := SpecialAuthorityEnd.
	PathSeparator := WhatwgCodePointSet with: '/'.
	SpecialPathSeparator := WhatwgCodePointSet with: '/\'.
	QueryOrFragment := WhatwgCodePointSet with: '?#'.
	NonDigits := WhatwgCodePointSet allExcept: '0123456789'.
	NonSchemeCodePoints := WhatwgCodePointSet allExcept: Character alphabet , Character alphabet asUppercase , '0123456789+-.'.
	TabOrNewline := WhatwgCodePointSet with: String crlf , String tab
]

{ #category : 'states - path' }
WhatwgUrlParser >> addSegment: aString isLast: aBoolean [
	"The first branch of the path state of the standard: a segment with one or two dots is no part of the path."

	| dots |
	dots := self dotsIn: aString.
	dots = 0 ifTrue: [ ^ url addSegment: (self withDriveLetterColon: aString) ].
	dots = 2 ifTrue: [ url shortenPath ].
	aBoolean ifTrue: [ url addSegment: '' ]
]

{ #category : 'states - relative' }
WhatwgUrlParser >> afterBasePath [
	"The end that the relative state and the file state of the standard share: url has the path and the query of base."

	| character |
	character := self current.
	character ifNil: [ ^ state := nil ].
	character = $? ifTrue: [ ^ self goTo: #queryState ].
	character = $# ifTrue: [ ^ self goTo: #fragmentState ].
	url setQuery: nil.
	(url isFile and: [ self isAtDriveLetter ])
		ifTrue: [
				self report: #'file-invalid-Windows-drive-letter'.
				url emptyPath ]
		ifFalse: [ url shortenPath ].
	state := #pathState
]

{ #category : 'states - path' }
WhatwgUrlParser >> afterPath [

	self current ifNil: [ ^ state := nil ].
	self goTo: (self current = $?
			 ifTrue: [ #queryState ]
			 ifFalse: [ #fragmentState ])
]

{ #category : 'accessing' }
WhatwgUrlParser >> at: anIndex [

	^ anIndex <= size ifTrue: [ input at: anIndex ]
]

{ #category : 'input' }
WhatwgUrlParser >> authorityEnd [
	"Answer the index after the user name, the password, the host and the port."

	^ (special
		   ifTrue: [ SpecialAuthorityEnd ]
		   ifFalse: [ AuthorityEnd ]) indexIn: input from: position
]

{ #category : 'states - authority' }
WhatwgUrlParser >> authorityState [
	"The last @ ends the user name and the password. Those before it are a part of them."

	| stop at colon |
	stop := self authorityEnd.
	state := #hostState.
	at := self lastIndexOf: $@ before: stop.
	at = 0 ifTrue: [ ^ self ].
	self isRecording ifTrue: [
		position to: at do: [ :index | (input at: index) = $@ ifTrue: [ self report: #'invalid-credentials' ] ] ].
	colon := input indexOf: $: startingAt: position.
	(colon between: position and: at)
		ifTrue: [ url setPassword: (WhatwgPercentEncodeSet userinfo encode: input from: colon + 1 to: at - 1) ]
		ifFalse: [ colon := at ].
	url setUsername: (WhatwgPercentEncodeSet userinfo encode: input from: position to: colon - 1).
	position := at + 1.
	position = stop ifTrue: [ self fail: #'host-missing' ]
]

{ #category : 'states - scheme' }
WhatwgUrlParser >> changeSchemeTo: aString [
	"The scheme state of the standard with a state override: some changes are ignored."

	(WhatwgUrl isSpecialScheme: aString) = special ifFalse: [ ^ self ].
	(aString = 'file' and: [ url includesCredentials or: [ url portNumber isNotNil ] ]) ifTrue: [ ^ self ].
	(url isFile and: [ url parsedHost isEmpty ]) ifTrue: [ ^ self ].
	url setScheme: aString.
	url setPort: url portNumber
]

{ #category : 'input' }
WhatwgUrlParser >> current [
	"Standard, c: answer the character at position, or nil for the EOF code point."

	^ self at: position
]

{ #category : 'states - path' }
WhatwgUrlParser >> dotsIn: aString [
	"Standard, single-dot and double-dot URL path segment: answer 1 or 2 for them, and 0 for another segment."

	(aString size between: 1 and: 6) ifFalse: [ ^ 0 ].
	(aString first = $. or: [ aString first = $% ]) ifFalse: [ ^ 0 ].
	aString = '.' ifTrue: [ ^ 1 ].
	aString = '..' ifTrue: [ ^ 2 ].
	aString asLowercase = '%2e' ifTrue: [ ^ 1 ].
	^ (#( '.%2e' '%2e.' '%2e%2e' ) includes: aString asLowercase)
		  ifTrue: [ 2 ]
		  ifFalse: [ 0 ]
]

{ #category : 'accessing' }
WhatwgUrlParser >> encoding: anEncoding [
	"Standard, the encoding argument: only the query of an address with a special scheme uses it."

	encoding := anEncoding outputEncoding
]

{ #category : 'errors' }
WhatwgUrlParser >> fail [

	super fail.
	state := nil
]

{ #category : 'states - file' }
WhatwgUrlParser >> fileHostState [
	"A drive letter is no host. The path state reads it again, as the first part of the path."

	| stop host |
	stop := SpecialAuthorityEnd indexIn: input from: position.
	(override isNil and: [ stop = (position + 2) and: [ self isAtDriveLetter ] ]) ifTrue: [
			self report: #'file-invalid-Windows-drive-letter-host'.
			^ state := #pathState ].
	host := stop = position ifFalse: [ (self parseHostTo: stop - 1) ifNil: [ ^ self ] ].
	(host isNil or: [ host serialized = 'localhost' ]) ifTrue: [ host := WhatwgEmptyHost default ].
	url setHost: host.
	position := stop.
	self goToPath
]

{ #category : 'states - file' }
WhatwgUrlParser >> fileSlashState [

	(self isSlash: self current) ifTrue: [ ^ self goTo: #fileHostState ].
	self isBaseFile ifTrue: [
			url setHost: base parsedHost.
			self isAtDriveLetter ifFalse: [ url setDriveLetterFrom: base ] ].
	state := #pathState
]

{ #category : 'states - file' }
WhatwgUrlParser >> fileState [

	self scheme: 'file'.
	url setHost: WhatwgEmptyHost default.
	(self isSlash: self current) ifTrue: [ ^ self goTo: #fileSlashState ].
	self isBaseFile ifFalse: [ ^ state := #pathState ].
	url
		setHost: base parsedHost;
		setPathFrom: base;
		setQuery: base query.
	self afterBasePath
]

{ #category : 'states - end' }
WhatwgUrlParser >> fragmentState [

	self reportUnitsIn: input from: position to: size.
	url setFragment: (WhatwgPercentEncodeSet fragment encode: input from: position to: size).
	state := nil
]

{ #category : 'states' }
WhatwgUrlParser >> goTo: aSelector [
	"Go over the current character, and on to another state."

	position := position + 1.
	state := aSelector
]

{ #category : 'states' }
WhatwgUrlParser >> goToPath [
	"Go on to the path, unless a setter of the address wanted only the host."

	state := override ifNil: [ #pathStartState ] ifNotNil: [ nil ]
]

{ #category : 'states - authority' }
WhatwgUrlParser >> hostState [

	| stop colon |
	(override isNotNil and: [ url isFile ]) ifTrue: [ ^ state := #fileHostState ].
	stop := self authorityEnd.
	colon := self portColonBefore: stop.
	colon = 0 ifTrue: [ ^ self hostStateTo: stop ].
	colon = position ifTrue: [ ^ self fail: #'host-missing' ].
	override = #hostnameState ifTrue: [ ^ self fail ].
	url setHost: ((self parseHostTo: colon - 1) ifNil: [ ^ self ]).
	position := colon.
	self goTo: #portState
]

{ #category : 'states - authority' }
WhatwgUrlParser >> hostStateTo: stop [
	"The host state of the standard, for a host without a colon after it."

	position = stop ifTrue: [
			special ifTrue: [ ^ self fail: #'host-missing' ].
			(override isNotNil and: [ url includesCredentials or: [ url portNumber isNotNil ] ]) ifTrue: [ ^ self fail ] ].
	url setHost: ((self parseHostTo: stop - 1) ifNil: [ ^ self ]).
	position := stop.
	self goToPath
]

{ #category : 'states - authority' }
WhatwgUrlParser >> hostnameState [
	"The same as the host state in the standard. The two differ when they are the state override."

	self hostState
]

{ #category : 'initialization' }
WhatwgUrlParser >> initialize [

	super initialize.
	encoding := WhatwgUtf8Encoding default.
	special := false
]

{ #category : 'input' }
WhatwgUrlParser >> input: aString [
	"Standard, remove all ASCII tab or newline."

	input := aString.
	(TabOrNewline isFoundIn: aString) ifTrue: [
			self report: #'invalid-URL-unit'.
			input := aString reject: [ :each | TabOrNewline includes: each asInteger ] ].
	size := input size.
	position := 1
]

{ #category : 'states - file' }
WhatwgUrlParser >> isAtDriveLetter [
	"Standard, starts with a Windows drive letter."

	^ (WhatwgUrl isDriveLetter: (input copyFrom: position to: (position + 1 min: size))) and: [
		  position + 1 = size or: [ SpecialAuthorityEnd includes: (input at: position + 2) asInteger ] ]
]

{ #category : 'input' }
WhatwgUrlParser >> isAtLetter [
	"Standard, ASCII alpha."

	| character |
	character := self current ifNil: [ ^ false ].
	^ (character between: $a and: $z) or: [ character between: $A and: $Z ]
]

{ #category : 'input' }
WhatwgUrlParser >> isAtTwoSlashes [

	^ (self at: position) = $/ and: [ (self at: position + 1) = $/ ]
]

{ #category : 'states - file' }
WhatwgUrlParser >> isBaseFile [

	^ base isNotNil and: [ base isFile ]
]

{ #category : 'input' }
WhatwgUrlParser >> isSlash: aCharacter [
	"Answer true for a / and, in an address with a special scheme, for a \, which is an error."

	aCharacter = $/ ifTrue: [ ^ true ].
	(special and: [ aCharacter = $\ ]) ifFalse: [ ^ false ].
	self report: #'invalid-reverse-solidus'.
	^ true
]

{ #category : 'input' }
WhatwgUrlParser >> lastIndexOf: aCharacter before: anIndex [
	"Answer the last index of aCharacter from position on, or 0."

	| last next |
	last := 0.
	[
		next := input indexOf: aCharacter startingAt: (last max: position - 1) + 1.
		next > 0 and: [ next < anIndex ] ] whileTrue: [ last := next ].
	^ last
]

{ #category : 'states - scheme' }
WhatwgUrlParser >> noSchemeState [

	base ifNil: [ ^ self fail: #'missing-scheme-non-relative-URL' ].
	base hasOpaquePath ifFalse: [
			^ state := base isFile
				           ifTrue: [ #fileState ]
				           ifFalse: [ #relativeState ] ].
	self current = $# ifFalse: [ ^ self fail: #'missing-scheme-non-relative-URL' ].
	self scheme: base scheme.
	url
		setPathFrom: base;
		setQuery: base query.
	self goTo: #fragmentState
]

{ #category : 'states - path' }
WhatwgUrlParser >> opaquePathState [
	"A space stays, but for one just before a ? or a #, which becomes %20."

	| stop path |
	stop := QueryOrFragment indexIn: input from: position.
	self reportUnitsIn: input from: position to: stop - 1.
	path := WhatwgPercentEncodeSet c0Control encode: input from: position to: stop - 1.
	(stop <= size and: [ path endsWith: ' ' ]) ifTrue: [ path := path allButLast , '%20' ].
	url setOpaquePath: path.
	position := stop.
	self afterPath
]

{ #category : 'parsing' }
WhatwgUrlParser >> parse: aString base: aUrl [
	"Standard, basic URL parser. aUrl can be nil. Answer a new address, or nil when aString is refused."

	base := aUrl.
	url := WhatwgUrl new.
	self input: (self withoutSurroundingSpace: (WhatwgUtf8Encoding scalarValueString: aString)).
	self runFrom: #schemeStartState.
	^ failed ifFalse: [ url ]
]

{ #category : 'parsing' }
WhatwgUrlParser >> parse: aString into: aUrl state: aSelector [
	"Standard, basic URL parser with a url and a state override: change a part of aUrl. A value that is refused leaves aUrl as it is, or partly changed when the standard says so."

	url := aUrl.
	special := url isSpecial.
	override := aSelector.
	self input: (WhatwgUtf8Encoding scalarValueString: aString).
	self runFrom: aSelector
]

{ #category : 'states - authority' }
WhatwgUrlParser >> parseHostTo: stop [
	"Answer the host that begins at position. Without one, answer nil after refusing the input."

	| parser |
	parser := WhatwgHostParser new.
	parser recordErrorsIn: errors.
	^ (parser parse: (input copyFrom: position to: stop) isOpaque: special not) ifNil: [ self failAs: parser ]
]

{ #category : 'states - authority' }
WhatwgUrlParser >> parsePortTo: stop [
	"Answer the number, or nil when it does not have its place in 16 bits."

	| port |
	port := 0.
	position to: stop do: [ :index |
			port := port * 10 + (input at: index) digitValue.
			port > 65535 ifTrue: [ ^ nil ] ].
	^ port
]

{ #category : 'states - path' }
WhatwgUrlParser >> pathEnd [
	"With a state override, a ? and a # are characters of the path."

	override ifNil: [
			^ special
				  ifTrue: [ SpecialPathEnd ]
				  ifFalse: [ PathEnd ] ].
	^ special
		  ifTrue: [ SpecialPathSeparator ]
		  ifFalse: [ PathSeparator ]
]

{ #category : 'states - relative' }
WhatwgUrlParser >> pathOrAuthorityState [

	self current = $/ ifTrue: [ ^ self goTo: #authorityState ].
	state := #pathState
]

{ #category : 'states - path' }
WhatwgUrlParser >> pathStartState [

	| character |
	character := self current.
	(self isSlash: character) ifTrue: [ ^ self goTo: #pathState ].
	special ifTrue: [ ^ state := #pathState ].
	character ifNil: [
			(override isNotNil and: [ url parsedHost isNil ]) ifTrue: [ url addSegment: '' ].
			^ state := nil ].
	override ifNil: [
			character = $? ifTrue: [ ^ self goTo: #queryState ].
			character = $# ifTrue: [ ^ self goTo: #fragmentState ] ].
	state := #pathState
]

{ #category : 'states - path' }
WhatwgUrlParser >> pathState [

	| set isSlash |
	set := self pathEnd.
	[
		| stop |
		stop := set indexIn: input from: position.
		self reportUnitsIn: input from: position to: stop - 1.
		isSlash := self isSlash: (self at: stop).
		self addSegment: (WhatwgPercentEncodeSet path encode: input from: position to: stop - 1) isLast: isSlash not.
		position := stop.
		isSlash ] whileTrue: [ position := position + 1 ].
	self afterPath
]

{ #category : 'states - authority' }
WhatwgUrlParser >> portColonBefore: stop [
	"Answer the index of the first colon that is not between brackets, or 0."

	| colon isInBrackets character |
	colon := input indexOf: $: startingAt: position.
	(colon = 0 or: [ colon >= stop ]) ifTrue: [ ^ 0 ].
	isInBrackets := false.
	position to: stop - 1 do: [ :index |
			character := input at: index.
			(character = $: and: [ isInBrackets not ]) ifTrue: [ ^ index ].
			character = $[ ifTrue: [ isInBrackets := true ].
			character = $] ifTrue: [ isInBrackets := false ] ].
	^ 0
]

{ #category : 'states - authority' }
WhatwgUrlParser >> portState [

	| stop terminator |
	stop := NonDigits indexIn: input from: position.
	terminator := self at: stop.
	(terminator isNil or: [ override isNotNil or: [ self authorityEnd = stop ] ]) ifFalse: [ ^ self fail: #'port-invalid' ].
	stop > position ifTrue: [
			url setPort: ((self parsePortTo: stop - 1) ifNil: [ ^ self fail: #'port-out-of-range' ]).
			override ifNotNil: [ ^ state := nil ] ].
	override ifNotNil: [ ^ self fail ].
	position := stop.
	state := #pathStartState
]

{ #category : 'states - end' }
WhatwgUrlParser >> queryState [
	"Standard, query state. Only an address with a special scheme, but not ws nor wss, uses another encoding than UTF-8."

	| stop set |
	stop := override ifNil: [ input indexOf: $# startingAt: position ] ifNotNil: [ 0 ].
	stop = 0 ifTrue: [ stop := size + 1 ].
	self reportUnitsIn: input from: position to: stop - 1.
	set := special
		       ifTrue: [ WhatwgPercentEncodeSet specialQuery ]
		       ifFalse: [ WhatwgPercentEncodeSet query ].
	url setQuery: ((encoding isUtf8 or: [ special not or: [ url isWebSocket ] ])
			 ifTrue: [ set encode: input from: position to: stop - 1 ]
			 ifFalse: [ set encode: (input copyFrom: position to: stop - 1) using: encoding ]).
	position := stop.
	self afterPath
]

{ #category : 'states - relative' }
WhatwgUrlParser >> relativeSlashState [

	(special and: [ self isSlash: self current ]) ifTrue: [ ^ self goTo: #specialAuthorityIgnoreSlashesState ].
	self current = $/ ifTrue: [ ^ self goTo: #authorityState ].
	url setAuthorityFrom: base.
	state := #pathState
]

{ #category : 'states - relative' }
WhatwgUrlParser >> relativeState [

	self scheme: base scheme.
	(self isSlash: self current) ifTrue: [ ^ self goTo: #relativeSlashState ].
	url
		setAuthorityFrom: base;
		setPathFrom: base;
		setQuery: base query.
	self afterBasePath
]

{ #category : 'parsing' }
WhatwgUrlParser >> runFrom: aSelector [

	state := aSelector.
	[ state isNil ] whileFalse: [ self perform: state ]
]

{ #category : 'states - scheme' }
WhatwgUrlParser >> scheme: aString [

	url setScheme: aString.
	special := url isSpecial
]

{ #category : 'states - scheme' }
WhatwgUrlParser >> schemeStartState [

	self isAtLetter ifTrue: [ ^ state := #schemeState ].
	override ifNotNil: [ ^ self fail ].
	state := #noSchemeState
]

{ #category : 'states - scheme' }
WhatwgUrlParser >> schemeState [

	| stop scheme |
	stop := NonSchemeCodePoints indexIn: input from: position.
	(self at: stop) = $: ifFalse: [
			override ifNotNil: [ ^ self fail ].
			^ state := #noSchemeState ].
	scheme := (input copyFrom: position to: stop - 1) asOctetString asLowercase.
	override ifNotNil: [
			state := nil.
			^ self changeSchemeTo: scheme ].
	self scheme: scheme.
	position := stop + 1.
	state := self stateAfterScheme
]

{ #category : 'states - authority' }
WhatwgUrlParser >> specialAuthorityIgnoreSlashesState [

	[ self current = $/ or: [ self current = $\ ] ] whileTrue: [
			self report: #'special-scheme-missing-following-solidus'.
			position := position + 1 ].
	state := #authorityState
]

{ #category : 'states - authority' }
WhatwgUrlParser >> specialAuthoritySlashesState [

	self isAtTwoSlashes
		ifTrue: [ position := position + 2 ]
		ifFalse: [ self report: #'special-scheme-missing-following-solidus' ].
	state := #specialAuthorityIgnoreSlashesState
]

{ #category : 'states - relative' }
WhatwgUrlParser >> specialRelativeOrAuthorityState [

	self isAtTwoSlashes ifTrue: [
			position := position + 2.
			^ state := #specialAuthorityIgnoreSlashesState ].
	self report: #'special-scheme-missing-following-solidus'.
	state := #relativeState
]

{ #category : 'states - scheme' }
WhatwgUrlParser >> stateAfterScheme [
	"The end of the scheme state of the standard."

	url isFile ifTrue: [
			self isAtTwoSlashes ifFalse: [ self report: #'special-scheme-missing-following-solidus' ].
			^ #fileState ].
	special ifTrue: [
			^ (base isNotNil and: [ base scheme = url scheme ])
				  ifTrue: [ #specialRelativeOrAuthorityState ]
				  ifFalse: [ #specialAuthoritySlashesState ] ].
	self current = $/ ifFalse: [ ^ #opaquePathState ].
	position := position + 1.
	^ #pathOrAuthorityState
]

{ #category : 'states - path' }
WhatwgUrlParser >> withDriveLetterColon: aString [
	"In a file address, C| at the start of the path is C:."

	^ (url isFile and: [ url segments isEmpty and: [ WhatwgUrl isDriveLetter: aString ] ])
		  ifTrue: [ aString first asString , ':' ]
		  ifFalse: [ aString ]
]

{ #category : 'input' }
WhatwgUrlParser >> withoutSurroundingSpace: aString [
	"Standard, remove any leading and trailing C0 control or space."

	| start stop |
	start := 1.
	stop := aString size.
	[ start <= stop and: [ (aString at: start) <= Character space ] ] whileTrue: [ start := start + 1 ].
	[ start <= stop and: [ (aString at: stop) <= Character space ] ] whileTrue: [ stop := stop - 1 ].
	(start = 1 and: [ stop = aString size ]) ifTrue: [ ^ aString ].
	self report: #'invalid-URL-unit'.
	^ aString copyFrom: start to: stop
]
