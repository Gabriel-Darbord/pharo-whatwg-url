# Speed

The time to read an address grows with its length, and never with the square of
its length, whatever the address has in it. This matters when the address comes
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
| A host and a path | 1.8 s | 2.0 s | 4.1 s | 10.3 s |
| A long one, with a query and a fragment | 2.3 s | 2.8 s | 8.8 s | 23.6 s |
| Letters to percent-encode | 1.9 s | 2.1 s | an error | an error |
| An international host | 4.9 s | 5.4 s | an error | an error |
| An IPv4 address | 2.6 s | 3.1 s | 2.1 s | 6.1 s |

"An error" means that `ZnUrl` does not read such an address: it wants ASCII.
`WhatwgUrl` keeps the parts encoded, as the standard says, so writing them is
short. `ZnUrl` decodes them, and encodes them again.

## A very long address

| Read once | 1000000 characters | 1000000 characters, `ZnUrl` |
| --- | --: | --: |
| A path of one segment | 1 ms | 47 ms |
| A path of short segments | 22 ms | 87 ms |
| A query | 1 ms | 89 ms |
| A data: address | 1 ms | 49 ms |

## An address made to be slow

Each one repeats what costs the parser most. The second column has four times
as many characters as the first: when it takes about four times as long, the
time grows with the length and no more.

| Read once | 50000 characters | 200000 characters | 50000 characters, `ZnUrl` | 200000 characters, `ZnUrl` |
| --- | --: | --: | --: | --: |
| Segments that go down, then up | 3 ms | 13 ms | 5 ms | 21 ms |
| Only @ before the host | 2 ms | 9 ms | 1 ms | 5 ms |
| A host of short labels | 21 ms | 107 ms | an error | an error |
| A host of Punycode labels | 10 ms | 42 ms | an error | an error |
| A label of different letters | 28 ms | 129 ms | an error | an error |
| A label of accents in the wrong order | 36 ms | 165 ms | an error | an error |
| A label of joiners | 26 ms | 113 ms | an error | an error |
| An IPv4 number of many digits | 1 ms | 6 ms | 1 ms | 5 ms |

The library sets no limit on the length, because the standard has none. A
program that wants one checks the size of the string first.

## Memory

The tables of Unicode are read when the first domain that is not in ASCII
comes, and stay in memory. `WhatwgUnicodeData reset` frees them. The tables of
an old encoding are read when somebody uses that encoding, and
`WhatwgEncodingIndex reset` frees them.
