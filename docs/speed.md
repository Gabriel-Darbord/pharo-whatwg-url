# Speed

The time to read an address, or its query as a list, grows with its length, and
never with the square of its length, whatever the address has in it. This matters when the address comes
from somebody else: one long address must not keep a program busy.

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

## Memory

The tables of Unicode are read when the first domain that is not in ASCII
comes, and stay in memory. `WhatwgUnicodeData reset` frees them. The tables of
an old encoding are read when somebody uses that encoding, and
`WhatwgEncodingIndex reset` frees them.
