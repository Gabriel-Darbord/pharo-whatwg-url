# Addresses

`WhatwgUrl` is an address. This page says how to read one, what happens with a
string that is none, and how to change and compare addresses.

## Read

| Message | When the string is no address |
| --- | --- |
| `fromString:`, `fromString:base:` | signals `WhatwgUrlParseError` |
| `fromString:ifError:`, `fromString:base:ifError:` | evaluates the block, which can take the validation error |
| `parse:`, `parse:base:` | answers `nil` |
| `canParse:`, `canParse:base:` | answers `false` |

A string without a scheme is an address only beside another one, its base. The
base is a string or a `WhatwgUrl`.

```smalltalk
(WhatwgUrl fromString: '//example.org/c' base: 'https://example.com/a/b') asString >>> 'https://example.org/c'
```

`resolve:` and `resolve:ifError:` do the same from the base:

```smalltalk
((WhatwgUrl fromString: 'https://example.com/a/b') resolve: '?page=2') asString >>> 'https://example.com/a/b?page=2'
```

The error knows the input and why it was refused:

```smalltalk
[ WhatwgUrl fromString: 'https://example.org:99999/' ] on: WhatwgUrlParseError do: [ :error | error reason ] >>> #'port-out-of-range'
```

When the base is a string that is no address, the input of the error is the
base:

```smalltalk
[ WhatwgUrl fromString: '/c' base: 'nonsense' ] on: WhatwgUrlParseError do: [ :error | error input ] >>> 'nonsense'
```

## Validation errors

The standard accepts many strings that are not well written, and gives a name
to each fault. `validationErrorsIn:` answers all of them, in the order in which
the parser finds them. It costs time, so reading an address does not do it.

```smalltalk
(WhatwgUrl validationErrorsIn: 'https:/example.org/a b') collect: [ :error | error name ] as: Array >>> #(#'special-scheme-missing-following-solidus' #'special-scheme-missing-following-solidus' #'invalid-URL-unit')
```

Each one also has a sentence in `description`. `isFailure` is true for the one
that made the parser refuse the string.

The names are those of the standard: `WhatwgValidationError names` answers them.
For a domain that is refused, `details` has the status codes of UTS #46.

## Parts

The parts have the names of the class `URL` of browsers. All are strings, in
ASCII, as they are in the address:

```smalltalk
| url |
url := WhatwgUrl fromString: 'https://me:pw@example.org:8080/a%20b?c=d#e'.
{ url protocol. url username. url password. url host. url hostname. url port. url pathname. url search. url hashPart } >>> #('https:' 'me' 'pw' 'example.org:8080' 'example.org' '8080' '/a%20b' '?c=d' '#e')
```

`hashPart` is `hash` in a browser: in Pharo, `hash` is a message of every
object. `href` is the whole address, as `asString`.

For a program in Pharo, these answer objects:

| Message | Answers |
| --- | --- |
| `scheme` | the scheme without its colon |
| `parsedHost` | a `WhatwgHost`, or `nil`: see [Hosts](hosts.md) |
| `unicodeHostname` | the host to show to a person |
| `portNumber` | an integer, or `nil` for the default port of the scheme |
| `portOrDefault` | an integer, or `nil` when the scheme has no default port |
| `segments` | the parts of the path, still percent-encoded |
| `decodedSegments` | the same, decoded |
| `opaquePath` | the path of an address such as `mailto:a@b`, or `nil` |
| `query`, `fragment` | without the `?` or the `#`, or `nil` |
| `searchParams` | the query as a list: see [Queries and forms](queries.md) |
| `origin` | a `WhatwgOrigin` |

In the inspector, the pane "Parts" shows all of them.

## Change

A setter reads its argument as the parser would, and encodes what must be
encoded. As in a browser, a value that is not possible is ignored:

```smalltalk
| url |
url := WhatwgUrl fromString: 'https://example.org/a'.
url hostname: 'no host'; pathname: 'x y/..//z'; hashPart: 'top'.
url asString >>> 'https://example.org//z#top'
```

Only `href:` signals `WhatwgUrlParseError`, and leaves the address as it was.

## Compare

Two addresses are equal when they are written in the same way after they were
read. `equalsWithoutFragment:` leaves the fragment out.

```smalltalk
(WhatwgUrl fromString: 'HTTP://EXAMPLE.org:80') = (WhatwgUrl fromString: 'http://example.org/') >>> true
```

The standard compares the text and nothing else: `/%7Ea` and `/~a` are two
addresses, even if most servers answer the same page.

An address can be in a `Set` or be the key of a `Dictionary`. But it can change,
and then the collection does not find it any more. Use a copy that nobody
changes, or the string.

For a security decision, compare the origins: the scheme, the host and the port.

```smalltalk
((WhatwgUrl fromString: 'https://example.org/a') isSameOriginAs: (WhatwgUrl fromString: 'https://example.org:443/b')) >>> true
```

An address such as `data:,x` or `file:///a` has an opaque origin. It is equal to
no other, not even to the origin of the same address when you ask again.
