# Tests

## Run them

Load the group `Tests` from a clone of the repository, because the official
files are in its directory `data/` and not in the image:

```smalltalk
Metacello new
	baseline: 'WhatwgUrl';
	repository: 'tonel:///path/to/pharo-whatwg-url/src';
	load: 'Tests'
```

Then run the packages `WhatwgUrl-*-Tests`. When the tests do not find `data/`,
the environment variable `WHATWG_URL_DATA` can name it.

| Package | What it tests |
| --- | --- |
| `WhatwgUrl-Core-Tests` | each class of the core, with short cases |
| `WhatwgUrl-Encodings-Tests` | the old encodings |
| `WhatwgUrl-Zinc-Tests` | the way to a `ZnUrl` and back |
| `WhatwgUrl-Inspector-Tests` | the pane of the inspector |
| `WhatwgUrl-Pattern-Tests` | the patterns, their regular expressions, and their panes of the inspector |
| `WhatwgUrl-Conformance-Tests` | the official suites, the examples of the class comments and of these pages, and the tools |

## The official suites

The files are copies without a change, with their licences: see
[data](../data/README.md). No case is skipped. Each test also checks the number
of its cases, so a case that is lost makes it fail.

| File | Test |
| --- | --- |
| `urltestdata.json` | `WhatwgWptJsonTest`: `testUrls`, `testUrlsRefused`, `testUrlsRelativeToOtherBases` |
| `urltestdata-javascript-only.json` | `WhatwgWptJsonTest>>testUrlsWithSurrogates` |
| `setters_tests.json` | `WhatwgWptJsonTest>>testSetters` |
| `toascii.json` | `WhatwgWptJsonTest`: `testToAscii`, `testToAsciiWithSetters` |
| `percent-encoding.json` | `WhatwgWptJsonTest>>testPercentEncoding` |
| `IdnaTestV2.json` | `WhatwgWptJsonTest>>testIdnaTestV2` |
| `IdnaTestV2-removed.json` | `WhatwgWptJsonTest>>testIdnaTestV2Removed` |
| `urlpatterntestdata.json` | `WhatwgWptPatternJsonTest>>testUrlPatternTestData` |
| the JavaScript files | see [The tests that were carried over](carried-over-tests.md) |
| `IdnaTestV2.txt` of Unicode | `WhatwgUnicodeSuiteTest`: `testIdnaToAscii`, `testIdnaToAsciiTransitional`, `testIdnaToUnicode` |
| `NormalizationTest.txt` of Unicode | `WhatwgUnicodeSuiteTest`: `testNormalization`, `testNormalizationOfOtherCharacters` |

`urltestdata-javascript-only.json` and `urlpatterntestdata.json` have strings with
half of a surrogate pair. Pharo strings can hold one too, so these cases run as
they are.

For each record of `urlpatterntestdata.json`, the test checks what
`urlpatterntests.js` checks: the pattern text of each component, also when the
record does not name it, `test`, `exec`, the inputs and every group. A record
that expects an error must signal one, and no other record may. The files of
`urlpattern/` for `compareComponent` and `generate` are not here, because these
are proposals that are not in the standard: see [data](../data/README.md).

No case was found that contradicts the standard.

Some tests of the JavaScript files are about JavaScript itself: what it makes of
`null` in place of a string, or of an object in place of a list. The method for
such a test says in its comment what it checks in its place.

## Beside Node

The script `scripts/node-cases.mjs` makes addresses at random from pieces of the
official ones, half of them with a base, and writes what the class `URL` of Node
answers. The same seed gives the same addresses.

```sh
node scripts/node-cases.mjs 100000 1 > cases.jsonl
```

`WhatwgNodeComparison`, in the group `Tools`, reads each address again:

```
| comparison |
comparison := WhatwgNodeComparison on: 'cases.jsonl' asFileReference.
comparison explanations.
comparison unexplained
```

Six runs of 100,000 addresses, with the seeds 1 to 6, were compared with Node
26.0.0 on 24 December 2026. Node refused 46% of them. Of a run, 269 to 344
addresses had another answer, and each of these is one of three places where
Node does not do what the standard says:

- **A domain in ASCII with wrong Punycode**, such as `https://xn--99999999/`.
  Node refuses it. The standard: "When beStrict is false and domain is an ASCII
  string, the algorithm returns domain lowercased regardless of Unicode
  ToASCII's outcome." Inside a `blob:` address, Node answers the origin `null`.
- **A base with an opaque path**, such as `x#y` beside `mailto:a@b`. Node
  accepts it. The standard: "If base is null, or base has an opaque path and c
  is not U+0023 (#), missing-scheme-non-relative-URL validation error, return
  failure."
- **A base that begins like a Windows drive letter**, such as `/x` beside
  `file:///C:d/e`. Node keeps the first segment, `C:d`. The standard keeps it
  only when it is a normalized Windows drive letter, which has two characters.

The setters were compared too, once, with 179,843 random calls. 123 had another
answer. Of these, 96 are the domain in ASCII again, and the others are two more
places:

- **A new scheme and the port 0**, such as `foo://a:0` with the protocol `bar`.
  Node removes the port. The standard removes it only when it is the default
  port of the new scheme.
- **An empty host for an address without one**, such as `foo:/a` with the host
  `/`. Node changes nothing. In the host state of the standard, an empty host is
  refused only when the scheme is special, or when the address has a user name,
  a password or a port. So the address becomes `foo:///a`.

## Patterns beside Node

The script `scripts/node-pattern-cases.mjs` makes pairs of a pattern and an
address, and writes what the class `URLPattern` of Node answers. It has strings
and dictionaries, bases, opaque addresses, Unicode, groups in groups and
regular expressions. The same seed gives the same pairs.

```sh
node scripts/node-pattern-cases.mjs 20000 1 > pattern-cases.jsonl
```

`WhatwgNodePatternComparison`, in the group `Tools`, compares the pattern texts,
`hasRegExpGroups`, the refusals, the match, and every input and group:

```
| comparison |
comparison := WhatwgNodePatternComparison on: 'pattern-cases.jsonl' asFileReference.
comparison explanations.
comparison unexplained
```

Six runs of 20,000 pairs, with the seeds 1 to 6, were compared with Node 26.0.0
on 24 December 2026. Of a run, Node refused 8,347 to 8,616 patterns, and 5,363
to 5,639 pairs matched. 780 to 830 pairs had another answer.

No difference is explained by its look only. `WhatwgNodeDeviations` has the
mistakes of Node, one by one. A difference is explained when the pattern with
some of these mistakes gives the whole answer of Node, with every text and every
group. `unexplained` was empty in the six runs.

These are the mistakes, with the smallest case for each and the step of the
standard that decides. "Beside" gives the address.

| Name | Pattern | Node | The standard |
| --- | --- | --- | --- |
| `openBrace` | `{` with the base `https://e.com/a` | accepts it | Parse a constructor string goes on after a `{`. At the end the brace has no `}`, which is an error. |
| `tabInProtocol` | `{ protocol: "http\t" }` | refuses it | Canonicalize a protocol uses the basic URL parser, which removes tabs. |
| `fileScheme` | `{ protocol: "file", pathname: "/:a?" }` | reads the path as an opaque one | "Protocol component matches a special scheme" tries every special scheme, and `file` is one. |
| `portOfFile` | `{ protocol: "file", port: "0" }` | makes the port empty | Create a URL pattern removes only the default port of the scheme. `file` has none. |
| `ipv4Host` | `{ hostname: "1" }` | keeps `1` | Canonicalize a hostname uses the host parser: `0.0.0.1`. |
| `portWithZero` | `{ port: "080" }` | refuses it | Canonicalize a port uses the port state: `80`. |
| `portOfTabs` | `{}` beside `{ port: "\t" }` | matches | The port state fails when there is no digit, so there is no match. |
| `pathAsAddress` | `{ pathname: "/a#b" }` | `/a` | Canonicalize a pathname begins in the path start state, where `#` is text: `/a%23b`. |
| `opaquePathAsAddress` | `{ protocol: "foo", pathname: "/a b" }` | `/a%20b` | Canonicalize an opaque pathname uses the opaque path state: `/a b`. |
| `secondMark` | `{ search: "?\\?a" }` | `a` | Only "process search for init" removes a `?`, and only one: `\?a`. The same for `#`. |
| `quoteInSearch` | `{ search: "a'" }` | `a'` | Canonicalize a search uses an address with a special scheme: `a%27`. |
| `prefixInBraces` | `{ hostname: "{a:b}?" }` | `a:b?` | Generate a pattern string needs the braces when the prefix of a part is not the one of the options: `{a:b}?`. |
| `hashOfBase` | `{}` beside `{ baseURL: "https://e.com/#f" }` | the hash is `#f` | Process a URLPatternInit takes the fragment of the base: `f`. |
| `missingBase` | `{}` beside `foo` | matches | The basic URL parser fails without a base, so there is no match. |
| `opaqueBase` | `{}` beside `x#y` with the base `data:a` | matches | As for an address: a base with an opaque path is only for a fragment. |
| `asciiDomain` | `{}` beside `https://xn--99999999/` | no match | As for an address: a domain in ASCII is not refused for its Punycode. |

Node also needs a time that doubles with each character for patterns such as
`:a*:b`. The script keeps the components of such pairs short.

The regular expressions were compared alone too, once, with 80,000 of them, made
at random, and 200,000 matches. The script for it is not in the repository. The
few differences are these:

- `[\q{A}]` with `(?i:...)` or `ignoreCase` does not match `A` in V8. In
  ECMAScript, CompileToCharSet folds the strings of `\q` as it folds the
  characters.
- `\P{Lu}` does not match `a` in V8 when the case is ignored. ECMAScript folds the
  set of `gc=Lu`, but not the set of a category that is named alone: see
  CompileToCharSet of `LoneUnicodePropertyNameOrValue`.
- V8 applies `(?i:)?` to what comes after the group. ECMAScript applies the
  flags of a group only inside it.
- V8 refuses `\p{sc=Hrkt}` and accepts `\p{WSpace}`. The first is an alias in
  Unicode, and the second is not in the table of ECMAScript.
- Node 26.0.0 has Unicode 17, and this library has Unicode 18.
