# With Zinc

The package `WhatwgUrl-Zinc` goes to a `ZnUrl` and back. It is loaded by
default.

```smalltalk
(WhatwgUrl fromString: 'http://0x7f.1:8080/a b') asZnUrl printString >>> 'http://127.0.0.1:8080/a%20b'
```

```smalltalk
(WhatwgUrl fromZnUrl: (ZnUrl fromString: 'http://0x7f.1/')) asString >>> 'http://127.0.0.1/'
```

`fromZnUrl:` signals `WhatwgUrlParseError` when the standard refuses the address.
`fromZnUrl:ifError:` evaluates a block.

## The client

`ZnClient` takes a `WhatwgUrl` where it takes a `ZnUrl`:

```
ZnClient new url: (WhatwgUrl fromString: aString); get
```

When the client follows a redirect itself, it reads the new address with
`ZnUrl`. To read it as the standard says, for example because you check the host
first, follow the redirect yourself:

```
client followRedirects: false; get.
client response isRedirect ifTrue: [ url := url resolve: client response location ]
```

A check of the host is not enough to keep a program away from the local
network: a name can lead to any address. Check the address of the connection
too.

## What is lost

`ZnUrl` keeps each part decoded, and writes it again in its own way. So a
`WhatwgUrl` that goes to a `ZnUrl` and back can be another address:

- Which characters had a percent sign: `%7E` becomes `~`, and `+` in the query
  becomes `%20`.
- Bytes that are not UTF-8: `%FF` becomes `%EF%BF%BD`, the character U+FFFD.
- In the query, the place of a name that comes several times: its values are
  written together. An empty query, and an empty part between two `&`, are left
  out. When a name has a value and also comes without an equals sign, only the
  values stay.
- A password without a user name.
- When the scheme is not special: the uppercase letters of the host, and the
  difference between no host and an empty host, or between no path and the path
  `/`.

An address with an opaque path, such as `data:,x`, does not fit into a `ZnUrl`.
`asZnUrl` signals an error for it. The exceptions are `mailto:` and `telnet:`,
which `ZnUrl` knows.

Zinc limits how many different names a query can have. For a query with more,
`asZnUrl` signals the error of Zinc, `ZnTooManyDictionaryEntries`.

`ZnUrl` writes the brackets of an IPv6 host as `%5B` and `%5D`. `fromZnUrl:`
reads such a host well.
