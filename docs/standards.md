# New versions of the standards

The library follows these versions:

| Standard | Version |
| --- | --- |
| [URL Standard](https://url.spec.whatwg.org/commit-snapshots/a08ef586d5425254f5555838ab91ef80445b5843/) | the snapshot of 8 December 2026, commit `a08ef586d5425254f5555838ab91ef80445b5843` |
| [Encoding Standard](https://encoding.spec.whatwg.org/commit-snapshots/12e5ae955f719d0cbb597547af9e1c68b28db923/) | the snapshot of 21 December 2026, commit `12e5ae955f719d0cbb597547af9e1c68b28db923` |
| [UTS #46](https://www.unicode.org/reports/tr46/) and the Unicode Character Database | 18.0.0 |
| [RFC 3492](https://www.rfc-editor.org/rfc/rfc3492), Punycode | |

The code was written from these texts. The comment of a method names the state
or the algorithm of the standard that it does.

## The URL Standard

Compare the new snapshot with the one above. The names of the states and of the
algorithms lead to the methods. Then take the files of web-platform-tests from
the same days, put them into `data/wpt/`, and change the commit in
`data/README.md`. The tests that count the cases say what is new, and
`WhatwgWptScriptCoverageTest` names the JavaScript tests without a method.

## Unicode

`scripts/unicode.sh` gets the files, and checks them against
`scripts/unicode.sha256`:

```sh
scripts/unicode.sh /tmp/unicode
```

For a new version, change the version in the script and write the new sums. Then,
in an image with the group `Tools`:

```
WhatwgUnicodeTableBuilder buildFrom: '/tmp/unicode' asFileReference
```

It writes the generated methods of `WhatwgUnicodeData`. Take the test files
`IdnaTestV2.txt` and `NormalizationTest.txt` of the same version, run the tests,
and export the package.

`WhatwgUnicodeTableBuilder outdatedMethodsFrom: '/tmp/unicode' asFileReference`
answers an empty array when the methods are what the files give.

## Encodings

The same, with `scripts/encodings.sh` and `WhatwgEncodingIndexBuilder`.
