# Hosts

`WhatwgHost` reads a host as an address with a special scheme has it: `http`,
`https`, `ws`, `wss`, `ftp` and `file`. `parsedHost` of an address answers one
too.

```smalltalk
(WhatwgHost fromString: '0300.0250.1') serialized >>> '192.168.0.1'
```

| Kind | Test | Example |
| --- | --- | --- |
| `WhatwgDomain` | `isDomain` | `example.org` |
| `WhatwgIPv4Address` | `isIPv4Address`, with `value` and `bytes` | `127.0.0.1` |
| `WhatwgIPv6Address` | `isIPv6Address`, with `pieces` | `[::1]` |
| `WhatwgOpaqueHost` | `isOpaque` | the host of `foo://A b/` |
| `WhatwgEmptyHost` | `isEmpty` | the host of `file:///a` |

`fromString:` signals `WhatwgUrlParseError`, `fromString:ifError:` evaluates a
block, and `parse:` answers `nil`.

A host is an IPv4 address when its last part is a number, in any of the
spellings of the C library: one to four parts, in decimal, in octal after `0`,
or in hexadecimal after `0x`. So `http://2130706433/` is this computer. An IPv4
address that is not possible is refused, and never becomes a domain.

The host of any other scheme is opaque: it keeps its uppercase letters, and
what it cannot have is percent-encoded or refused. An IPv6 address between
brackets is read with any scheme.

## International names

A domain in an address is in ASCII. The other characters are written with
Punycode, after the mapping of UTS #46: uppercase letters become lowercase
ones, and characters that are the same for a reader become one.

```smalltalk
(WhatwgHost fromString: 'BÜCHER。example') serialized >>> 'xn--bcher-kva.example'
```

```smalltalk
(WhatwgHost fromString: 'xn--bcher-kva.example') unicode >>> 'bücher.example'
```

Compare hosts in ASCII, and show `unicode` or `unicodeHostname` to a person.
Two names can look the same and be different: `unicode` does not warn about it.

`WhatwgIdna` does this for a domain outside an address, with the flags of
UTS #46. `lenient` has the flags with which the standard reads an address, and
`strict` those of a name that can be registered. It answers the domain and the
status codes of its errors:

```smalltalk
| result |
result := WhatwgIdna strict toAscii: 'ex_ample.org'.
{ result domain. result errors asArray } >>> #('ex_ample.org' #('U1'))
```

A domain that is in ASCII already is accepted even if its Punycode is wrong,
such as `xn--99999999`: the standard says so. `WhatwgIdna lenient` says whether
it is right.

## Normalization

UTS #46 needs the normalization form C (NFC) at the version of its tables. No
image of Pharo 13, 14 or 15 has it. The package
[pharo-unicode](https://github.com/pharo-contributions/pharo-unicode) has one.
At its commit `90efb84d0519977eb7184de25575d34a8fa4c194`, it was tried on the
`NormalizationTest.txt` of Unicode 18.0.0: one line of 20,171 failed, with
U+11A7 after a Hangul syllable, which it takes away. So the library has a table
of its own, `WhatwgNormalizer`, which passes the whole file. This also means
that the library needs no other project:
[New versions of the standards](standards.md#why-the-tables-are-here) says what
another one would cost.
