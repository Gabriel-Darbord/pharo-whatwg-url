# New versions of the standards

The library follows these versions:

| Standard | Version |
| --- | --- |
| [URL Standard](https://url.spec.whatwg.org/commit-snapshots/a08ef586d5425254f5555838ab91ef80445b5843/) | the snapshot of 8 December 2026, commit `a08ef586d5425254f5555838ab91ef80445b5843` |
| [URL Pattern Standard](https://github.com/whatwg/urlpattern/blob/46826721936425cb434c623b21e495a65103aeb5/spec.bs) | commit `46826721936425cb434c623b21e495a65103aeb5` |
| [ECMAScript](https://github.com/tc39/ecma262/tree/db75a09a00ea648ad4e66657162e7b43f21922f8), only its regular expressions with the flag `v` | commit `db75a09a00ea648ad4e66657162e7b43f21922f8` |
| [Encoding Standard](https://encoding.spec.whatwg.org/commit-snapshots/12e5ae955f719d0cbb597547af9e1c68b28db923/) | commit `12e5ae955f719d0cbb597547af9e1c68b28db923` |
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

## The URL Pattern Standard

The same, with `spec.bs` of its repository and the files of `urlpattern/` in
web-platform-tests. `data/README.md` names the files that are left out.
`WhatwgWptPatternJsonTest` counts the records of `urlpatterntestdata.json`.

When Node changes, `WhatwgNodeDeviations` may have a mistake that Node does not
make any more, or miss a new one: see [Tests](tests.md#patterns-beside-node).

## Unicode

1. Get the files, with the new version:

   ```sh
   scripts/unicode.sh /tmp/unicode <new version>
   ```

   This also puts the test files in `data/unicode/`, and writes the new version
   and the new sums in `scripts/`, in `data/README.md` and on this page.
2. In an image with the group `Tools`, write the generated methods:

   ```
   WhatwgUnicodeTableBuilder buildFrom: '/tmp/unicode' asFileReference
   ```

   This writes those of `WhatwgUnicodeData`, for the domains and the
   normalization, and those of `WhatwgPatternUnicodeData`, for the properties
   that a regular expression can name. When a file is missing, or is not of the
   same version as the others, it writes none.
3. Run the tests, export the packages, and say it in `CHANGELOG.md`. The
   tests that count the cases say how many there are now. `testUnicodeVersion`
   fails when the tables and the test files are not of the same version.

Without a version, the script gets the files of today's version, and checks them
against `scripts/unicode.sha256`. Then
`WhatwgUnicodeTableBuilder outdatedMethodsFrom: '/tmp/unicode' asFileReference`
answers an empty array when the methods are what the files give.

## Encodings

The same three steps, with `scripts/encodings.sh`, the new commit of
[whatwg/encoding](https://github.com/whatwg/encoding) in full, and
`WhatwgEncodingIndexBuilder`. The labels, and the encodings that have no index,
are in the classes: compare them with the text of the standard.

## Why the tables are here

Two other projects have the same tables. Each one was tried in place of the
tables of this library, in December 2026, with Pharo 14. Both times the answer
was no.

| | Normalization | Old encodings |
| --- | --- | --- |
| Project | [pharo-unicode-segmentation](https://github.com/Gabriel-Darbord/pharo-unicode-segmentation), group `Normalization` | [pharo-encoding](https://github.com/Gabriel-Darbord/pharo-encoding), group `Core` |
| Commit | `17a861810000a7e0b3ff252dc3c63a12c82d96fb` | `8cf13da696e6ee6ae82cac597e9775de33076dc3` |
| Lines that go away here | 323 | 1,770 |
| Lines to load instead | 671 | 5,499 |
| Time to load the default group, 285 ms without it | 331 ms | 416 ms |
| Size of the image | 74 kB more | 290 kB more |
| Speed | the same, but the first international host takes 32 ms and not 17 ms | the same, and a long query in an old encoding takes up to a fifth less |

- **Normalization**: `WhatwgUrl-Core` would not load alone any more, for few
  lines. A new version of Unicode would also have to wait for the other project,
  because the normalization and the table of UTS #46 must be of the same
  version.
- **Old encodings**: much code would go away here, but three times as much would
  come with the other project, which also decodes. This library only encodes. It
  would also need a message that the other project keeps private, to write the
  characters that an encoding does not have.

Look at this again if one of the projects gets a smaller group, with only the
form NFC or only the encoders.
