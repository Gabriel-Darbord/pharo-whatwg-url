Extension { #name : 'WhatwgUrl' }

{ #category : '*WhatwgUrl-Zinc' }
WhatwgUrl >> asZnUrl [
	"Answer a ZnUrl, for the client of Zinc: ZnClient new url: anAddress. The comment of WhatwgZnUrlConverter says what is lost. Signal an error when my path is opaque, as in data:,x."

	^ WhatwgZnUrlConverter new znUrlFrom: self
]

{ #category : '*WhatwgUrl-Zinc' }
WhatwgUrl class >> fromZnUrl: aZnUrl [
	"Answer the address that a browser reads in the text of aZnUrl. Signal WhatwgUrlParseError when there is none: aZnUrl can be relative, or have a host that the standard refuses."

	^ self fromString: (WhatwgZnUrlConverter new textFrom: aZnUrl)
]

{ #category : '*WhatwgUrl-Zinc' }
WhatwgUrl class >> fromZnUrl: aZnUrl ifError: aBlock [
	"The same, but evaluate aBlock with the validation error when there is no address."

	^ self fromString: (WhatwgZnUrlConverter new textFrom: aZnUrl) ifError: aBlock
]
