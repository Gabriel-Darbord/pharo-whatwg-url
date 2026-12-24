# Patterns

A pattern says which addresses it matches, and gives names to parts of them. The
[URL Pattern Standard](https://urlpattern.spec.whatwg.org/) defines it, and
`URLPattern` in JavaScript is the same thing. So a service in Pharo and a client
in JavaScript can share the text of a pattern: they agree on the addresses that
match and on the text of each name.

The patterns are not loaded by default. They are the group `Pattern`:

```smalltalk
Metacello new
	baseline: 'WhatwgUrl';
	repository: 'github://Gabriel-Darbord/pharo-whatwg-url:main/src';
	load: 'Pattern'
```

They need `WhatwgUrl-Core` and nothing else. All of it is in Pharo: no
JavaScript is run.

## Match an address

```smalltalk
| pattern match |
pattern := WhatwgUrlPattern from: 'https://example.com/users/:id'.
match := pattern exec: 'https://example.com/users/42'.
match pathname at: 'id' >>> '42'
```

- `test:` answers a boolean.
- `exec:` answers a `WhatwgUrlPatternMatch`, or `nil` when the address does not
  match.
- `explain:` says why an address does not match: see
  [below](#why-an-address-does-not-match).

An address is a string, a `WhatwgUrl`, or a dictionary of components. A string
can be relative when there is a base: `test:base:`, `exec:base:` and
`explain:base:`.

A pattern does not change after it is made. Make it once, keep it, and use it
from several processes.

## Write a pattern

| Text | It matches |
| --- | --- |
| `books` | the same text |
| `:id` | a name: one or more characters, up to the next `/` in a path, or the next `.` in a host |
| `*` | any text, also an empty one |
| `:id(\d+)`, `(\d+)` | what the regular expression matches, with or without a name |
| `{...}` | a group, to repeat it or to end a name: `/{:name}.html` |
| `?`, `+`, `*` after a name, a regular expression or a group | it is optional, repeated, or both |
| `\` | the next character is text, as in `\?` or `\:` |

In a path, the `/` before a name belongs to it. So `/books/:id?` matches
`/books` and `/books/1`, but not `/books/`.

A pattern has eight components: `protocol`, `username`, `password`, `hostname`,
`port`, `pathname`, `search` and `hash`. The names are those of JavaScript:
elsewhere in this library, the search is called the query and the hash the
fragment.

A dictionary gives the components one by one. A component that is not there
matches everything:

```smalltalk
| pattern |
pattern := WhatwgUrlPattern from: { #pathname -> '/files/*' } asDictionary.
(pattern exec: 'https://example.com/files/a/b') pathname at: 0 >>> 'a/b'
```

In a string, a component that is left out before the last one written is empty,
and one after it matches everything. In `https://example.com/a`, the port must
be the one of `https`, and any search matches. A user name and a password that
are not written always match.

A pattern can be relative too. It takes from its base what comes before its own
first component:

```smalltalk
(WhatwgUrlPattern from: '/books/:id' base: 'https://example.com/a?b') hostname >>> 'example.com'
```

In a dictionary, the base has the key `baseURL`.

`from:ignoreCase:` and `from:base:ignoreCase:` make a pattern that does not see
the difference between `a` and `A` in the path, the search and the hash. The
protocol and the host are always in lower case.

### Places where a pattern surprises

- **`?` after a name makes it optional.** To begin the search there, write `\?`:
  `/books/:id\?lang=:lang`.
- **The search is one text, not a list.** `lang=:lang` does not match
  `?x=1&lang=fr`, and in `?lang=fr&x=1` the name `lang` gets `fr&x=1`. To read
  the query as a list, use `searchParams` of `WhatwgUrl` after the match.
- **The path keeps its percent signs.** This is wanted: see below.

## What a match has

`exec:` answers an object with the same eight components. Each has its `input`,
which is that part of the address in its canonical form, and its `groups`.
`inputs` has the address as the caller gave it.

A group has the name from the pattern, or a number, from 0, when it has none.
There are three different answers:

```smalltalk
| pattern |
pattern := WhatwgUrlPattern from: 'https://example.com/a/:id?'.
(pattern exec: 'https://example.com/a') pathname at: 'id' >>> nil
```

```smalltalk
| pattern |
pattern := WhatwgUrlPattern from: 'https://example.com/a/*'.
(pattern exec: 'https://example.com/a/') pathname at: 0 >>> ''
```

```smalltalk
(WhatwgUrlPattern from: 'https://example.com/a/*') exec: 'https://example.com/b' >>> nil
```

The first is a group that took no part in the match: JavaScript gives
`undefined`. The second matched the empty string. The third address does not
match.

The text of a group is still percent-encoded, so an encoded `/` cannot be
mistaken for one that separates two segments. Decode it after the match:

```smalltalk
| match |
match := (WhatwgUrlPattern from: 'https://example.com/:name/:page') exec: 'https://example.com/a%2Fb/caf%C3%A9'.
WhatwgPercentEncodeSet decode: (match pathname at: 'name') >>> 'a/b'
```

## Errors

A pattern that is wrong signals a `WhatwgUrlPatternError`. It knows the
component, the text, the position in this text and the reason:

```smalltalk
[ WhatwgUrlPattern from: 'https://example.com/:id/:id' ]
	on: WhatwgUrlPatternError
	do: [ :error | { error component. error position. error reason } ] >>> #( #pathname 25 'another group already has the name id' )
```

The position is `nil` when the error has no place, as for a relative pattern
without a base.

An address that is wrong is no error. It matches nothing, as the standard says:

```smalltalk
(WhatwgUrlPattern from: { #hostname -> '*' } asDictionary) test: 'https://1.2.3.4.5/' >>> false
```

Two mistakes of the caller are errors in a match too: a dictionary together with
a base, for which the standard throws a `TypeError`, and a match that takes too
long: see [Limits](#limits).

## Send a request to its handler

This service has an international host, an optional format in the path, and a
language in the query. The first pattern that matches answers the request:

```smalltalk
| routes answer |
routes := {
	((WhatwgUrlPattern from: 'https://bücher.example/books/:id/:format?\?lang=:lang') -> [ :match |
		{ WhatwgPercentEncodeSet decode: (match pathname at: 'id').
		(match pathname at: 'format') ifNil: [ 'html' ].
		match search at: 'lang' } ]).
	((WhatwgUrlPattern from: 'https://*.example/*') -> [ :match | #notFound ]) }.
answer := [ :request |
	| address |
	address := request absoluteUrl printString.
	routes
		detect: [ :route | route key test: address ]
		ifFound: [ :route | route value value: (route key exec: address) ]
		ifNone: [ #otherHost ] ].
{ answer value: (ZnRequest get: 'https://xn--bcher-kva.example/books/a%2Fb/pdf?lang=fr').
answer value: (ZnRequest get: 'https://xn--bcher-kva.example/books/a%2Fb?lang=fr').
answer value: (ZnRequest get: 'https://xn--bcher-kva.example/books/a/b/c?lang=fr').
answer value: (ZnRequest get: 'https://example.com/books/1?lang=fr') } >>> { #( 'a/b' 'pdf' 'fr' ). #( 'a/b' 'html' 'fr' ). #notFound. #otherHost }
```

A client in JavaScript uses the same text, and gets the same names:

```js
const books = new URLPattern("https://bücher.example/books/:id/:format?\\?lang=:lang");
books.exec("https://xn--bcher-kva.example/books/a%2Fb?lang=fr").pathname.groups;
// { id: "a%2Fb", format: undefined }
```

Behind a proxy, a server often sees `http` and an inner host. Then give the
public address to the pattern, or write a pattern with only a `pathname` and a
`search`.

## A pattern or the router of a server

A server such as [Teapot](https://github.com/zeroflag/Teapot) has its own
patterns for its routes. `TeaGlobUrlPattern` reads `/books/<id>`, and
`TeaRxUrlPattern` takes a regular expression. They have another purpose:

| | The router of Teapot | `WhatwgUrlPattern` |
| --- | --- | --- |
| Reads | the path of a request that has come | the whole address: scheme, user, host, port, path, search and hash |
| A value | decoded: `a%2Fb` is `a/b` | as it is in the address: `a%2Fb` |
| Address | as `ZnUrl` reads it | as a browser reads it: `/a/../b` is `/b`, `BÜCHER` is `xn--bcher-kva` |
| Also has | the HTTP method, conditions, the action and the response | nothing: it only matches |
| The same text in JavaScript | no | yes |

Use the router of the server to route requests by path. Use a pattern when a
browser or another program must agree with you, when the host or the query
counts, or when the address is no request: a link, a redirect, the scope of a
service worker. This library adds nothing to Teapot or to Zinc.

## A match is no permission

A pattern sorts addresses. It does not say that an address is safe, or that
somebody may open it:

- a component that is left out matches everything, also a user name and a
  password;
- `/admin/*` matches neither `/Admin/x` nor `/%61dmin/x`, and your server may
  answer both as `/admin/x`;
- a name can lead to any computer.

Decide about access after the match, where the work is done.

## Why an address does not match

`explain:` tries every component, and says how far each pattern can read:

```smalltalk
| pattern |
pattern := WhatwgUrlPattern from: 'https://example.com/books/:id(\d+)'.
(pattern explain: 'https://example.com/books/new') printString >>> 'The pathname ''/books/new'' does not match ''/books/:id(\d+)'': the pattern reads ''/books/'' and no more.'
```

`failures` has one `WhatwgUrlPatternTrial` for each component that fails, with
its `component`, `pattern`, `input` and `readStart`.

In the inspector:

- a pattern shows its components, their groups and their regular expressions;
- a match shows its groups, and `nil` for one that took no part;
- an explanation shows, for each component, whether it matches and what the
  pattern reads.

## Regular expressions

The standard asks for the regular expressions of ECMAScript with the flag `v`.
Those of Pharo are another language: `\d`, `(?:`, `\p{...}` or `[[a-z]--[x]]` mean
something else there, or nothing. So the package has its own engine, and never
gives a regular expression to `RxMatcher`. A pattern without a regular
expression is matched by the same engine.

| In a regular expression | |
| --- | --- |
| `.` `[...]` `\d` `\w` `\s` `\b` `^` `$` `\|` | yes |
| `*` `+` `?` `{2,3}`, and the lazy `*?` | yes |
| `(?:...)`, `(?i:...)`, `(?=...)`, `(?!...)`, `(?<=...)`, `(?<!...)` | yes |
| `(?<name>...)`, `\1`, `\k<name>` | yes, but see below |
| `\p{...}` and `\P{...}`, with the properties of Unicode that ECMAScript names | yes |
| Sets: `[[a-z]--[aeiou]]`, `[\w&&\d]`, `\q{abc}`, and the properties of strings such as `\p{RGI_Emoji}` | yes |
| `\u{1F600}`, `\x41`, `\cA` | yes |
| A group that captures, `(...)` | refused by the URL Pattern Standard: write `(?:...)` |
| A character that is not in ASCII | refused by the URL Pattern Standard: write `\u{...}` |
| Another escape, such as `\a` or `\-` outside a class | refused, as by ECMAScript with the flag `v` |

What the engine does not know is refused with an error when the pattern is made.
It is never read in another way.

A group `(?<name>...)` captures, and the standard does not count it. So the
values of the groups after it move by one place, as in browsers. Write
`:name(...)` to give a name.

`hasRegExpGroups` says whether a pattern has a regular expression. Some users of
patterns, such as service workers, do not accept those.

An address is in ASCII after it is read, the text of an opaque path too. So a
class such as `\p{L}` sees only ASCII letters. Test for `%C3%A9` or for `xn--`,
not for `é`.

## Limits

A regular expression can need a time that doubles with each character: `(?:a+)+b`
is the usual example. The engine remembers which attempts failed, so that it
makes none twice. The time then grows with the length of the address multiplied
by the length of the pattern, and no more. This is for every pattern without a
regular expression, and for most with one.

The engine also counts its steps. After too many it gives up and signals a
`WhatwgRegExpLimitError`. This is no answer: it is not known whether the address
matches. The standard has no such limit.

The limit is a million steps, and a hundred more for each character. It is
higher for a pattern with many parts, as long as the engine has the place to
remember all its attempts: 16 million of them. Their number is the number of
characters in the part of the address, multiplied by the number of choices in
the pattern. A star, a name, or a group in braces with `?`, `*` or `+` is one to
four choices.

So these can reach the limit:

- a back reference, a look at the rest that is repeated, and large counts in a
  repeat of a repeat. A short address can be enough;
- any pattern, also without a regular expression, when it needs more than those
  16 million attempts: a hundred stars and an address of 200,000 characters, for
  example.

When patterns come from somebody else, handle this error, and check the length
of the patterns and of the addresses first. [Speed](speed.md) has the measures.

## Compared with other implementations

| | |
| --- | --- |
| Version | [the commit that is pinned](standards.md) |
| Constructor with a string, a dictionary, a base and `ignoreCase` | yes |
| `test`, `exec` | yes, as `test:`, `exec:`, with `base:` |
| The eight components, `hasRegExpGroups` | yes; the hash is `hashPart`, because each object has a `hash` |
| "Build a URL pattern from a Web IDL value" for other standards | no: it is `from:base:` in Pharo |
| `URLPattern.compareComponent`, `generate` | no: they are proposals, not in the standard |
| The official tests | all: see [Tests](tests.md) |
| Node 26.0.0 | it differs in some places, where it does not follow the standard: see [Tests](tests.md#patterns-beside-node) |

In one place the standard gives no result: a component `pathname` of a pattern
such as `a/..`, whose dots remove the characters that the standard has added
before it. It is refused here, as in Node.
