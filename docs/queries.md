# Queries and forms

## The query as a list

`WhatwgUrlSearchParams` is the class `URLSearchParams` of browsers: names and
values in their order, where a name can come several times.

```smalltalk
| params |
params := WhatwgUrlSearchParams fromString: 'b=1&a=2&b=3'.
params set: 'b' value: '4'; append: 'c' value: 'é'; sort.
params asString >>> 'a=2&b=4&c=%C3%A9'
```

| Message | Does |
| --- | --- |
| `get:`, `get:ifAbsent:` | answers the first value, or `nil` or the value of the block |
| `getAll:` | answers all the values |
| `has:`, `has:value:` | says whether there is such a pair |
| `append:value:` | adds a pair at the end |
| `set:value:` | gives the first pair the value, and removes the others of that name |
| `delete:`, `delete:value:` | removes all such pairs |
| `sort` | sorts by name, and keeps the order of the values of one name |
| `keysAndValuesDo:`, `keys`, `values`, `associations` | goes through the pairs |

`sort` compares the UTF-16 code units, as the standard says. `associations` is
also how to make a list: `WhatwgUrlSearchParams withAssociations: { 'a' -> '1' }`,
or `withAssociations: aDictionary associations`.

The list that `searchParams` of an address answers belongs to the address. A
change of one is a change of the other:

```smalltalk
| url |
url := WhatwgUrl fromString: 'https://example.org/?a=1%202'.
url searchParams append: 'b' value: '~'.
url asString >>> 'https://example.org/?a=1+2&b=%7E'
```

As the example shows, a change writes the whole query again in the format of
forms. Reading the list does not.

## Forms

`WhatwgFormUrlencoded` reads and writes the body of a form in
`application/x-www-form-urlencoded`.

```smalltalk
WhatwgFormUrlencoded serialize: { 'name' -> 'A & B'. 'ok' -> '' } >>> 'name=A+%26+B&ok='
```

```smalltalk
(WhatwgFormUrlencoded parse: 'name=A+%26+B&ok') asArray >>> { 'name' -> 'A & B'. 'ok' -> '' }
```

`parseBytes:` reads a `ByteArray`. Bytes that are not UTF-8 become U+FFFD, and
nothing is refused.

## Percent encoding

`WhatwgPercentEncodeSet` has each set of the standard under its name:
`c0Control`, `fragment`, `query`, `specialQuery`, `path`, `userinfo`,
`component` and `formUrlencoded`. `component` does what `encodeURIComponent`
does in a browser: use it for a text that becomes a part of an address.

```smalltalk
'https://example.org/' , (WhatwgPercentEncodeSet component encode: 'a/b?') >>> 'https://example.org/a%2Fb%3F'
```

`decode:` answers a string, and `decodeToBytes:` the bytes. A percent sign
without two hexadecimal digits stays as it is.

## Other encodings than UTF-8

A link in a page with an old encoding has its query in that encoding. The path
and the fragment are always in UTF-8.

```smalltalk
(WhatwgUrl fromString: '/é?é' base: 'https://example.org/' encoding: (WhatwgEncoding named: 'latin1') ifError: [ nil ]) asString >>> 'https://example.org/%C3%A9?%E9'
```

`WhatwgEncoding named:` takes every label of the
[Encoding Standard](https://encoding.spec.whatwg.org/). They are in the package
`WhatwgUrl-Encodings`; without it, there is only UTF-8. A character that the
encoding does not have is written as `%26%238364%3B`, which is `&#8364;`
percent-encoded. With UTF-16 and `replacement`, the query is in UTF-8, as the
standard says. The package encodes only: it does not decode a page.
