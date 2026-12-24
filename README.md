# The URL Standard in Pharo

[![CI](https://github.com/Gabriel-Darbord/pharo-whatwg-url/actions/workflows/ci.yml/badge.svg)](https://github.com/Gabriel-Darbord/pharo-whatwg-url/actions/workflows/ci.yml)
[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/Pharo)

Read, resolve, change and write any address as browsers and Node do: the
[URL Standard](https://url.spec.whatwg.org/), with international host names
(UTS #46). All in Pharo, without a native library.

```smalltalk
(WhatwgUrl fromString: 'https://faß.ExAmPlE:443/a/../b c?q=1') asString >>> 'https://xn--fa-hia.example/b%20c?q=1'
```

## When you need it

Use it when an address comes from somebody else: a link in a page, a redirect,
a host to compare with a list of allowed hosts. Then your program must read
the address as the program that opens it does.

| Address | `WhatwgUrl` | `ZnUrl` |
| --- | --- | --- |
| `http://0x7f.1/` | `http://127.0.0.1/` | `http://0x7f.1/` |
| `http://1.2.3.4.5/` | refused | `http://1.2.3.4.5/` |
| `https://faß.ExAmPlE/` | `https://xn--fa-hia.example/` | an encoding error |
| `http:\\x\y` | `http://x/y` | `/http:%5C%5Cx%5Cy` |
| `http://example.com:80/` | `http://example.com/` | `http://example.com:80/` |

`ZnUrl` is the right choice for the addresses that your program writes itself.
It is in every image, the client and the server of Zinc work with it, and it
builds an address from its parts. [With Zinc](docs/zinc.md) says how to go from
one to the other.

## Load it

```smalltalk
Metacello new
	baseline: 'WhatwgUrl';
	repository: 'github://Gabriel-Darbord/pharo-whatwg-url:main/src';
	load
```

It needs Pharo 13 or later and no other project. The tests and their data are
not loaded. For the smallest part, `load: 'Core'` has everything but the
encodings of old pages, Zinc and the inspector. For the patterns below,
`load: #( 'default' 'Pattern' )`.

## Use it

A string that is no address is an answer, in the form that you ask for:

```smalltalk
WhatwgUrl fromString: 'http://1.2.3.4.5/' ifError: [ :error | error name ] >>> #'IPv4-too-many-parts'
```

`fromString:` signals `WhatwgUrlParseError`, `parse:` answers `nil`, and
`canParse:` answers a boolean.

A link is read from the page that has it:

```smalltalk
((WhatwgUrl fromString: 'https://example.org/a/b') resolve: '../c?d#e') asString >>> 'https://example.org/c?d#e'
```

Each part can be read and set, and the query is a list too:

```smalltalk
| url |
url := WhatwgUrl fromString: 'https://example.org/search?q=pharo'.
url port: 8080.
url searchParams append: 'lang' value: 'fr'.
url asString >>> 'https://example.org:8080/search?q=pharo&lang=fr'
```

## Match with a pattern

The package `WhatwgUrl-Pattern` is `URLPattern` of JavaScript, from the
[URL Pattern Standard](https://urlpattern.spec.whatwg.org/). A service in Pharo
and a client in JavaScript can use the same pattern, and get the same names:

```smalltalk
| pattern match |
pattern := WhatwgUrlPattern from: 'https://bücher.example/books/:id/:format?'.
match := pattern exec: 'https://xn--bcher-kva.example/books/a%2Fb'.
{ match pathname at: 'id'. match pathname at: 'format' } >>> #( 'a%2Fb' nil )
```

A server such as [Teapot](https://github.com/zeroflag/Teapot) has patterns too,
for its routes. They read the decoded path of a request and choose its action.
Use them for that. A `WhatwgUrlPattern` matches the whole address, with its
scheme, host, port, query and fragment, as a browser does. Use it when both
sides must agree, or when the address is no request.
[Patterns](docs/patterns.md) compares the two.

## What it does not do

- It opens no connection and looks up no name. It does not say whether an
  address is safe to open: a name can lead to any computer. A pattern that
  matches does not say it either.
- It does not say which part of a domain somebody can register: that needs the
  Public Suffix List.
- It does not warn about two names that look alike, such as `a` in Latin and in
  Cyrillic.
- It has no store for `blob:` addresses. This is in another standard.
- It does not compare two patterns, and does not make an address from a pattern.
  These are proposals that are not in the standard.
- It changes nothing in the image: no method of `String` or `ZnUrl` is added.

## Documentation

- [Addresses](docs/addresses.md): read, refuse, resolve, change and compare.
- [Hosts](docs/hosts.md): domains, international names, IPv4 and IPv6.
- [Queries and forms](docs/queries.md): the query as a list, percent encoding,
  and other encodings than UTF-8.
- [Patterns](docs/patterns.md): match an address, read its parts by name, and
  send a request to its handler.
- [With Zinc](docs/zinc.md): from a `ZnUrl` and back, and what is lost.
- [Tests](docs/tests.md): the official suites, the comparison with Node, and
  how to run them.
- [Speed](docs/speed.md): a million addresses, long ones and hostile ones, and
  the same for patterns.
- [New versions of the standards](docs/standards.md): which versions the
  library follows, and how to take a new one.
- [Changelog](CHANGELOG.md)

## Licence

The code has the [MIT licence](LICENSE). The test files and the tables of
Unicode and of the Encoding Standard keep their own: see [data](data/README.md).
