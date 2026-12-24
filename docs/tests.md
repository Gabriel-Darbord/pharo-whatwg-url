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
| the JavaScript files | see [The tests that were carried over](carried-over-tests.md) |
| `IdnaTestV2.txt` of Unicode | `WhatwgUnicodeSuiteTest`: `testIdnaToAscii`, `testIdnaToAsciiTransitional`, `testIdnaToUnicode` |
| `NormalizationTest.txt` of Unicode | `WhatwgUnicodeSuiteTest`: `testNormalization`, `testNormalizationOfOtherCharacters` |

`urltestdata-javascript-only.json` has strings with half of a surrogate pair.
Pharo strings can hold one too, so these cases run as they are.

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
