# Speed

The time to read an address, or its query as a list, grows with its length, and
never with the square of its length, whatever the address has in it. This
matters when the address comes from somebody else: one long address must not keep
a program busy.

`WhatwgBenchmark new report`, in the group `Tools`, answers the tables below. It
takes some minutes.

These were measured on 24 December 2026 in Pharo 13.1, on a laptop with an Apple
M5 Max. Each time is the best of three. Compare the columns, not the numbers with
those of another computer.

## A million addresses

A thousand different addresses of each kind, a thousand times each.

| 1000000 addresses | Read | Read and write | `ZnUrl`, read | `ZnUrl`, read and write |
| --- | --: | --: | --: | --: |
| A host and a path | 1.7 s | 2.0 s | 4.0 s | 10.1 s |
| A long one, with a query and a fragment | 2.3 s | 2.7 s | 8.3 s | 22.1 s |
| Letters to percent-encode | 1.8 s | 2.0 s | an error | an error |
| An international host | 5.0 s | 5.4 s | an error | an error |
| An IPv4 address | 2.4 s | 2.9 s | 2.0 s | 6.2 s |

"An error" means that `ZnUrl` does not read such an address: it wants ASCII, and
two hexadecimal digits after each percent sign. `WhatwgUrl` keeps the parts
encoded, as the standard says, so writing them is short. `ZnUrl` decodes them,
and encodes them again.

## A very long address

Here and in the next table, the time includes `searchParams`, which reads the
query as a list. `ZnUrl` always does that. `WhatwgUrl` does it only when it is
asked.

| Read once, with the query as a list | 1000000 characters | 1000000 characters, `ZnUrl` |
| --- | --: | --: |
| A path of one segment | 1 ms | 57 ms |
| A path of short segments | 26 ms | 93 ms |
| A query | 50 ms | 102 ms |
| A data: address | 1 ms | 51 ms |

## An address made to be slow

Each one repeats what costs the most. The second column has four times as many
characters as the first: when it takes about four times as long, the time grows
with the length and no more.

| Read once, with the query as a list | 50000 characters | 200000 characters | 50000 characters, `ZnUrl` | 200000 characters, `ZnUrl` |
| --- | --: | --: | --: | --: |
| Segments that go down, then up | 3 ms | 14 ms | 5 ms | 22 ms |
| Only @ before the host | 2 ms | 9 ms | 1 ms | 5 ms |
| A host of short labels | 23 ms | 114 ms | an error | an error |
| A host of Punycode labels | 11 ms | 50 ms | an error | an error |
| A label of different letters | 30 ms | 129 ms | an error | an error |
| A label of accents in the wrong order | 41 ms | 200 ms | an error | an error |
| A label of joiners | 28 ms | 125 ms | an error | an error |
| An IPv4 number of many digits | 1 ms | 7 ms | 1 ms | 5 ms |
| A query of plus signs | 1 ms | 4 ms | 1 ms | 6 ms |
| A query of percent signs | 1 ms | 7 ms | an error | an error |
| A query of one name, again and again | 2 ms | 14 ms | 7 ms | 31 ms |

The library sets no limit on the length, because the standard has none. A
program that wants one checks the size of the string first.

## Patterns

`WhatwgPatternBenchmark new report`, in the group `Tools`, answers these two
tables. They were measured on 24 December 2026 in Pharo 14, on the same laptop.

To make a pattern costs much more than to match with it, so make it once. The
matches are against a thousand different addresses that match, a hundred times
each. A match of a string reads the address first: the third column is the time
of this alone. When the program has a `WhatwgUrl` already, give it to `test:`.

| Pattern | 1000 compilations | 100000 addresses, read | `test:` | `exec:` |
| --- | --: | --: | --: | --: |
| A path with one name | 170 ms | 223 ms | 619 ms | 831 ms |
| A whole address, with a star and an optional name | 257 ms | 263 ms | 649 ms | 912 ms |
| An international host and a query | 235 ms | 704 ms | 1.0 s | 1.3 s |
| A regular expression | 182 ms | 215 ms | 571 ms | 874 ms |

The next addresses match until their last character. This is the worst case for a
pattern, because it tries every other way before it says no. The memory is all
that one match asked for, with the reading of the address, and also what was free
again before the end.

| Path that does not match | Pattern | 50000 characters | Memory | 200000 characters | Memory |
| --- | --- | --: | --: | --: | --: |
| A star, then an end that is missing | `/*/end` | 11 ms | 19 MB | 48 ms | 76 MB |
| A repeated name, then an end that is missing | `/:name*/end` | 16 ms | 26 MB | 64 ms | 101 MB |
| Four stars | `/*-*-*-*x` | 39 ms | 366 kB | 155 ms | 2 MB |
| Sixteen stars | `/*a*a*a*a*a*a*a*a*a*a*a*a*a*a*a*x` | 178 ms | 2 MB | 704 ms | 4 MB |
| Two repeated names, one after the other | `/{:a}*{:b}*x` | 78 ms | 13 MB | 360 ms | 52 MB |
| A repeat in a repeat | `/((?:a+)+)b` | 34 ms | 369 kB | 137 ms | 2 MB |
| Two ways for each character | `/((?:a\|a)*)b` | 49 ms | 13 MB | 236 ms | 52 MB |
| A look at the rest, again and again: given up | `/((?:(?=a*b)a\|a)*)b` | 28 ms | 325 kB | 99 ms | 2 MB |
| A back reference in a repeat: given up | `/((?:(?<x>a*)\k<x>)*)b` | 3 ms | 13 MB | 12 ms | 43 MB |
| Two counted repeats of 50: given up | `/((?:(?:a\|aa){1,50}){1,50})b` | 2.0 s | 48 MB | 6.1 s | 213 MB |

"Given up" is a `WhatwgRegExpLimitError`: see [Limits](patterns.md#limits). The
time and the memory of every row grow with the length and no more.

## Memory

The tables of Unicode are read when the first domain that is not in ASCII
comes, and stay in memory. `WhatwgUnicodeData reset` frees them. The tables of
an old encoding are read when somebody uses that encoding, and
`WhatwgEncodingIndex reset` frees them.
