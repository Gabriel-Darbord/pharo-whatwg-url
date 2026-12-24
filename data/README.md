# Files from somewhere else

These files are copies without a change. Each directory has the licence of its files. The library does not need them: only the tests read them.

| Directory | What | From | Version | Licence |
| --- | --- | --- | --- | --- |
| `wpt/url/` | The tests of `url/` in web-platform-tests | https://github.com/web-platform-tests/wpt | commit `6faa4afa3772a6c060d22f51b7fedc152202178c` | [3-Clause BSD](wpt/LICENSE.md) |
| `unicode/` | `IdnaTestV2.txt`, the test file of UTS #46 | https://www.unicode.org/Public/idna/latest/ | 18.0.0, read on 24 December 2026 | [Unicode License V3](unicode/LICENSE.txt) |
| `unicode/` | `NormalizationTest.txt`, the test file of UAX #15 | https://www.unicode.org/Public/18.0.0/ucd/ | 18.0.0 | [Unicode License V3](unicode/LICENSE.txt) |

Two classes have data from other files in their generated methods:

| Class | From | Version | Licence |
| --- | --- | --- | --- |
| `WhatwgUnicodeData` | The files that [`scripts/unicode.sh`](../scripts/unicode.sh) gets | Unicode 18.0.0 | [Unicode License V3](unicode/LICENSE.txt) |
| `WhatwgEncodingIndex` | The index files that [`scripts/encodings.sh`](../scripts/encodings.sh) gets from https://github.com/whatwg/encoding | commit `12e5ae955f719d0cbb597547af9e1c68b28db923` | [3-Clause BSD](whatwg-encoding/LICENSE.txt) |

[Tests](../docs/tests.md) says which test runs each file.
