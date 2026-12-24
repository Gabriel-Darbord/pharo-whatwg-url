# The tests that were carried over

web-platform-tests writes some of its tests in JavaScript. Each one has a
method in Pharo, written by hand. This list says which. The names of the tests
are the text of the file, with its escapes.

`WhatwgWptScriptCoverageTest` checks that no test of the files is missing, and
that this list is right. Its message `table` writes the rows.

These files are not in the list, because they have no case of their own. They
read a JSON file, or run another script:

- `WhatwgWptJsonTest` does the same as `IdnaTestV2.any.js`,
  `IdnaTestV2-removed.any.js`, `percent-encoding.window.js`,
  `toascii.window.js`, `url-constructor.any.js`, `url-origin.any.js` and
  `url-setters.any.js`.
- `WhatwgWptPatternJsonTest` does the same as `urlpattern.any.js` and
  `urlpatterntests.js`.
- `urlpattern-hasregexpgroups.any.js` only runs
  `urlpattern-hasregexpgroups-tests.js`, which is in the list.

| File | Test | Method |
| --- | --- | --- |
| `url-searchparams.any.js` | `URL.searchParams and URL.search setters, update propagation` | `WhatwgWptSearchParamsScriptTest>>#testUrlSearchParamsPropagation` |
| `url-searchparams.any.js` | `URL.searchParams getter` | `WhatwgWptSearchParamsScriptTest>>#testUrlSearchParamsGetter` |
| `url-searchparams.any.js` | `URL.searchParams setter, invalid values` | `WhatwgWptSearchParamsScriptTest>>#testUrlSearchParamsHasNoSetter` |
| `url-searchparams.any.js` | `URL.searchParams updating, clearing` | `WhatwgWptSearchParamsScriptTest>>#testUrlSearchParamsUpdatingAndClearing` |
| `url-setters-lone-surrogates.any.js` | `Setting ${property} to a value with lone surrogates` | `WhatwgWptUrlScriptTest>>#testSettersWithLoneSurrogates` |
| `url-setters-stripping.any.js` | `Setting ${property} with ${type} ${cpReference} (${scheme}:)` | `WhatwgWptUrlScriptTest>>#testSettingCredentials` |
| `url-setters-stripping.any.js` | `Setting ${property} with ${type} ${cpReference} (${scheme}:)` | `WhatwgWptUrlScriptTest>>#testSettingPathQueryAndFragment` |
| `url-setters-stripping.any.js` | `Setting host with ${type} ${cpReference} (${scheme}:)` | `WhatwgWptUrlScriptTest>>#testSettingHost` |
| `url-setters-stripping.any.js` | `Setting hostname with ${type} ${cpReference} (${scheme}:)` | `WhatwgWptUrlScriptTest>>#testSettingHostname` |
| `url-setters-stripping.any.js` | `Setting port with leading ${cpReference} (${scheme}:)` | `WhatwgWptUrlScriptTest>>#testSettingPortWithLeading` |
| `url-setters-stripping.any.js` | `Setting port with middle ${cpReference} (${scheme}:)` | `WhatwgWptUrlScriptTest>>#testSettingPortWithMiddle` |
| `url-setters-stripping.any.js` | `Setting port with trailing ${cpReference} (${scheme}:)` | `WhatwgWptUrlScriptTest>>#testSettingPortWithTrailing` |
| `url-setters-stripping.any.js` | `Setting protocol with ${cpReference} before inserted colon (${scheme}:)` | `WhatwgWptUrlScriptTest>>#testSettingProtocolWithTrailing` |
| `url-setters-stripping.any.js` | `Setting protocol with leading ${cpReference} (${scheme}:)` | `WhatwgWptUrlScriptTest>>#testSettingProtocolWithLeading` |
| `url-setters-stripping.any.js` | `Setting search with ${type} ${cpReference} updates ${searchParamsFirst ? "previously obtained " : ""}searchParams (${scheme}:)` | `WhatwgWptUrlScriptTest>>#testSettingSearchUpdatesSearchParams` |
| `url-statics-canparse.any.js` | `URL.canParse(${url}, ${base})` | `WhatwgWptUrlScriptTest>>#testCanParse` |
| `url-statics-parse.any.js` | `URL.parse(${url}, ${base})` | `WhatwgWptUrlScriptTest>>#testParse` |
| `url-statics-parse.any.js` | `URL.parse() should return a unique object` | `WhatwgWptUrlScriptTest>>#testParseGivesAUniqueObject` |
| `url-tojson.any.js` | (no title) | `WhatwgWptUrlScriptTest>>#testToJson` |
| `urlencoded-parser.any.js` | `URLSearchParams constructed with: ` | `WhatwgWptSearchParamsScriptTest>>#testUrlencodedParser` |
| `urlencoded-parser.any.js` | `request.formData() with input: ` | `WhatwgWptSearchParamsScriptTest>>#testUrlencodedParserInRequest` |
| `urlencoded-parser.any.js` | `response.formData() with input: ` | `WhatwgWptSearchParamsScriptTest>>#testUrlencodedParserInResponse` |
| `urlpattern-constructor.any.js` | `Test constructor with undefined` | `WhatwgWptPatternScriptTest>>#testConstructorWithUndefined` |
| `urlpattern-constructor.any.js` | `Test unclosed token` | `WhatwgWptPatternScriptTest>>#testUnclosedToken` |
| `urlpattern-detached-frame-regexp.html` | `Anonymous regexp group via test() after the owning frame is detached` | `WhatwgWptPatternScriptTest>>#testRegExpGroupWithoutName` |
| `urlpattern-detached-frame-regexp.html` | `Named regexp group matches after the owning frame is detached` | `WhatwgWptPatternScriptTest>>#testNamedRegExpGroup` |
| `urlpattern-detached-frame-regexp.html` | `Non-matching regexp input returns null after the owning frame is detached` | `WhatwgWptPatternScriptTest>>#testNamedRegExpGroupThatDoesNotMatch` |
| `urlpattern-detached-frame-regexp.html` | `Regexp groups across multiple components after the owning frame is detached` | `WhatwgWptPatternScriptTest>>#testRegExpGroupsInSeveralComponents` |
| `urlpattern-empty-regexp-group.html` | `URLPattern accepts a non-empty regexp group '(a)'` | `WhatwgWptPatternScriptTest>>#testRegExpGroupThatIsNotEmpty` |
| `urlpattern-empty-regexp-group.html` | `URLPattern rejects an empty regexp group '()' with a TypeError` | `WhatwgWptPatternScriptTest>>#testEmptyRegExpGroup` |
| `urlpattern-hasregexpgroups-tests.js` | (no title) | `WhatwgWptPatternScriptTest>>#testHasRegExpGroups` |
| `urlpattern-should-match-percent-encoded-username-and-password.html` | `exec() should return the percent-encoded username and password` | `WhatwgWptPatternScriptTest>>#testExecAnswersPercentEncodedCredentials` |
| `urlpattern-should-match-percent-encoded-username-and-password.html` | `test() should match the percent-encoded password` | `WhatwgWptPatternScriptTest>>#testPasswordIsPercentEncoded` |
| `urlpattern-should-match-percent-encoded-username-and-password.html` | `test() should match the percent-encoded username` | `WhatwgWptPatternScriptTest>>#testUsernameIsPercentEncoded` |
| `urlsearchparams-append.any.js` | `Append empty strings` | `WhatwgWptSearchParamsScriptTest>>#testAppendEmptyStrings` |
| `urlsearchparams-append.any.js` | `Append multiple` | `WhatwgWptSearchParamsScriptTest>>#testAppendMultiple` |
| `urlsearchparams-append.any.js` | `Append null` | `WhatwgWptSearchParamsScriptTest>>#testAppendNull` |
| `urlsearchparams-append.any.js` | `Append same name` | `WhatwgWptSearchParamsScriptTest>>#testAppendSameName` |
| `urlsearchparams-constructor.any.js` | `Basic URLSearchParams construction` | `WhatwgWptSearchParamsScriptTest>>#testBasicConstruction` |
| `urlsearchparams-constructor.any.js` | `Construct with ` | `WhatwgWptSearchParamsScriptTest>>#testConstructWith` |
| `urlsearchparams-constructor.any.js` | `Constructor with record of non-strings, in property order` | `WhatwgWptSearchParamsScriptTest>>#testConstructorWithRecordOfNonStrings` |
| `urlsearchparams-constructor.any.js` | `Constructor with sequence of sequences of non-strings` | `WhatwgWptSearchParamsScriptTest>>#testConstructorWithSequenceOfNonStrings` |
| `urlsearchparams-constructor.any.js` | `Constructor with sequence of sequences of strings` | `WhatwgWptSearchParamsScriptTest>>#testConstructorWithSequence` |
| `urlsearchparams-constructor.any.js` | `Custom [Symbol.iterator]` | `WhatwgWptSearchParamsScriptTest>>#testConstructorWithCustomIterator` |
| `urlsearchparams-constructor.any.js` | `Parse %00` | `WhatwgWptSearchParamsScriptTest>>#testParsePercent00` |
| `urlsearchparams-constructor.any.js` | `Parse %20` | `WhatwgWptSearchParamsScriptTest>>#testParsePercent20` |
| `urlsearchparams-constructor.any.js` | `Parse %2B` | `WhatwgWptSearchParamsScriptTest>>#testParsePercent2B` |
| `urlsearchparams-constructor.any.js` | `Parse %e2%8e%84` | `WhatwgWptSearchParamsScriptTest>>#testParseEncodedCompositionSymbol` |
| `urlsearchparams-constructor.any.js` | `Parse %f0%9f%92%a9` | `WhatwgWptSearchParamsScriptTest>>#testParseEncodedSurrogatePair` |
| `urlsearchparams-constructor.any.js` | `Parse +` | `WhatwgWptSearchParamsScriptTest>>#testParsePlus` |
| `urlsearchparams-constructor.any.js` | `Parse =` | `WhatwgWptSearchParamsScriptTest>>#testParseEquals` |
| `urlsearchparams-constructor.any.js` | `Parse \\0` | `WhatwgWptSearchParamsScriptTest>>#testParseNull` |
| `urlsearchparams-constructor.any.js` | `Parse \u2384` | `WhatwgWptSearchParamsScriptTest>>#testParseCompositionSymbol` |
| `urlsearchparams-constructor.any.js` | `Parse \uD83D\uDCA9` | `WhatwgWptSearchParamsScriptTest>>#testParseSurrogatePair` |
| `urlsearchparams-constructor.any.js` | `Parse encoded +` | `WhatwgWptSearchParamsScriptTest>>#testParseEncodedPlus` |
| `urlsearchparams-constructor.any.js` | `Parse space` | `WhatwgWptSearchParamsScriptTest>>#testParseSpace` |
| `urlsearchparams-constructor.any.js` | `URLSearchParams constructor, DOMException as argument` | `WhatwgWptSearchParamsScriptTest>>#testConstructorWithDOMException` |
| `urlsearchparams-constructor.any.js` | `URLSearchParams constructor, FormData.` | `WhatwgWptSearchParamsScriptTest>>#testConstructorWithFormData` |
| `urlsearchparams-constructor.any.js` | `URLSearchParams constructor, empty string as argument` | `WhatwgWptSearchParamsScriptTest>>#testConstructorWithEmptyString` |
| `urlsearchparams-constructor.any.js` | `URLSearchParams constructor, no arguments` | `WhatwgWptSearchParamsScriptTest>>#testConstructorWithoutArguments` |
| `urlsearchparams-constructor.any.js` | `URLSearchParams constructor, object.` | `WhatwgWptSearchParamsScriptTest>>#testConstructorWithObject` |
| `urlsearchparams-constructor.any.js` | `URLSearchParams constructor, remove leading "?"` | `WhatwgWptSearchParamsScriptTest>>#testConstructorRemovesQuestionMark` |
| `urlsearchparams-constructor.any.js` | `URLSearchParams constructor, remove only one leading "?"` | `WhatwgWptSearchParamsScriptTest>>#testConstructorRemovesOnlyOneQuestionMark` |
| `urlsearchparams-constructor.any.js` | `URLSearchParams constructor, string.` | `WhatwgWptSearchParamsScriptTest>>#testConstructorWithString` |
| `urlsearchparams-constructor.any.js` | `URLSearchParams constructor, {} as argument` | `WhatwgWptSearchParamsScriptTest>>#testConstructorWithEmptyObject` |
| `urlsearchparams-delete.any.js` | `Changing the query of a URL with an opaque path with trailing spaces and a fragment` | `WhatwgWptSearchParamsScriptTest>>#testOpaquePathWithTrailingSpacesAndFragment` |
| `urlsearchparams-delete.any.js` | `Changing the query of a URL with an opaque path with trailing spaces` | `WhatwgWptSearchParamsScriptTest>>#testOpaquePathWithTrailingSpaces` |
| `urlsearchparams-delete.any.js` | `Delete basics` | `WhatwgWptSearchParamsScriptTest>>#testDeleteBasics` |
| `urlsearchparams-delete.any.js` | `Deleting all params removes ? from URL` | `WhatwgWptSearchParamsScriptTest>>#testDeletingAllRemovesQuestionMark` |
| `urlsearchparams-delete.any.js` | `Deleting appended multiple` | `WhatwgWptSearchParamsScriptTest>>#testDeletingAppendedMultiple` |
| `urlsearchparams-delete.any.js` | `Removing non-existent param removes ? from URL` | `WhatwgWptSearchParamsScriptTest>>#testRemovingNonExistentRemovesQuestionMark` |
| `urlsearchparams-delete.any.js` | `Two-argument delete() respects undefined as second arg` | `WhatwgWptSearchParamsScriptTest>>#testDeleteWithTwoArgumentsAndUndefined` |
| `urlsearchparams-delete.any.js` | `Two-argument delete()` | `WhatwgWptSearchParamsScriptTest>>#testDeleteWithTwoArguments` |
| `urlsearchparams-foreach.any.js` | `For-of Check` | `WhatwgWptSearchParamsScriptTest>>#testForOfCheck` |
| `urlsearchparams-foreach.any.js` | `ForEach Check` | `WhatwgWptSearchParamsScriptTest>>#testForEachCheck` |
| `urlsearchparams-foreach.any.js` | `ForEach passes the URLSearchParams object` | `WhatwgWptSearchParamsScriptTest>>#testForEachPassesTheObject` |
| `urlsearchparams-foreach.any.js` | `delete current param during iteration` | `WhatwgWptSearchParamsScriptTest>>#testDeleteCurrentDuringIteration` |
| `urlsearchparams-foreach.any.js` | `delete every param seen during iteration` | `WhatwgWptSearchParamsScriptTest>>#testDeleteEverySeenDuringIteration` |
| `urlsearchparams-foreach.any.js` | `delete next param during iteration` | `WhatwgWptSearchParamsScriptTest>>#testDeleteNextDuringIteration` |
| `urlsearchparams-foreach.any.js` | `empty` | `WhatwgWptSearchParamsScriptTest>>#testForEachOfEmpty` |
| `urlsearchparams-foreach.any.js` | `keys(), values() and entries()` | `WhatwgWptSearchParamsScriptTest>>#testKeysValuesAndEntries` |
| `urlsearchparams-get.any.js` | `Get basics` | `WhatwgWptSearchParamsScriptTest>>#testGetBasics` |
| `urlsearchparams-get.any.js` | `More get() basics` | `WhatwgWptSearchParamsScriptTest>>#testMoreGetBasics` |
| `urlsearchparams-getall.any.js` | `getAll() basics` | `WhatwgWptSearchParamsScriptTest>>#testGetAllBasics` |
| `urlsearchparams-getall.any.js` | `getAll() multiples` | `WhatwgWptSearchParamsScriptTest>>#testGetAllMultiples` |
| `urlsearchparams-has.any.js` | `Has basics` | `WhatwgWptSearchParamsScriptTest>>#testHasBasics` |
| `urlsearchparams-has.any.js` | `Two-argument has() respects undefined as second arg` | `WhatwgWptSearchParamsScriptTest>>#testHasWithTwoArgumentsAndUndefined` |
| `urlsearchparams-has.any.js` | `Two-argument has()` | `WhatwgWptSearchParamsScriptTest>>#testHasWithTwoArguments` |
| `urlsearchparams-has.any.js` | `has() following delete()` | `WhatwgWptSearchParamsScriptTest>>#testHasFollowingDelete` |
| `urlsearchparams-set.any.js` | `Set basics` | `WhatwgWptSearchParamsScriptTest>>#testSetBasics` |
| `urlsearchparams-set.any.js` | `URLSearchParams.set` | `WhatwgWptSearchParamsScriptTest>>#testSet` |
| `urlsearchparams-size.any.js` | `URLSearchParams's size and addition` | `WhatwgWptSearchParamsScriptTest>>#testSizeAndAddition` |
| `urlsearchparams-size.any.js` | `URLSearchParams's size and deletion` | `WhatwgWptSearchParamsScriptTest>>#testSizeAndDeletion` |
| `urlsearchparams-size.any.js` | `URLSearchParams's size when obtained from a URL and using .search` | `WhatwgWptSearchParamsScriptTest>>#testSizeFromUrlAndSearch` |
| `urlsearchparams-size.any.js` | `URLSearchParams's size when obtained from a URL` | `WhatwgWptSearchParamsScriptTest>>#testSizeFromUrl` |
| `urlsearchparams-sort.any.js` | `Parse and sort: ` | `WhatwgWptSearchParamsScriptTest>>#testParseAndSort` |
| `urlsearchparams-sort.any.js` | `Sorting non-existent params removes ? from URL` | `WhatwgWptSearchParamsScriptTest>>#testSortingRemovesQuestionMark` |
| `urlsearchparams-sort.any.js` | `URL parse and sort: ` | `WhatwgWptSearchParamsScriptTest>>#testUrlParseAndSort` |
| `urlsearchparams-stringifier.any.js` | `Serialize %` | `WhatwgWptSearchParamsScriptTest>>#testSerializePercent` |
| `urlsearchparams-stringifier.any.js` | `Serialize &` | `WhatwgWptSearchParamsScriptTest>>#testSerializeAmpersand` |
| `urlsearchparams-stringifier.any.js` | `Serialize *-._` | `WhatwgWptSearchParamsScriptTest>>#testSerializePunctuationThatStays` |
| `urlsearchparams-stringifier.any.js` | `Serialize +` | `WhatwgWptSearchParamsScriptTest>>#testSerializePlus` |
| `urlsearchparams-stringifier.any.js` | `Serialize =` | `WhatwgWptSearchParamsScriptTest>>#testSerializeEquals` |
| `urlsearchparams-stringifier.any.js` | `Serialize U+0000 to U+00FF` | `WhatwgWptSearchParamsScriptTest>>#testSerializeFirst256CodePoints` |
| `urlsearchparams-stringifier.any.js` | `Serialize \\0` | `WhatwgWptSearchParamsScriptTest>>#testSerializeNull` |
| `urlsearchparams-stringifier.any.js` | `Serialize \uD83D\uDCA9` | `WhatwgWptSearchParamsScriptTest>>#testSerializeSurrogatePair` |
| `urlsearchparams-stringifier.any.js` | `Serialize empty name and value` | `WhatwgWptSearchParamsScriptTest>>#testSerializeEmptyNameAndValue` |
| `urlsearchparams-stringifier.any.js` | `Serialize empty name` | `WhatwgWptSearchParamsScriptTest>>#testSerializeEmptyName` |
| `urlsearchparams-stringifier.any.js` | `Serialize empty value` | `WhatwgWptSearchParamsScriptTest>>#testSerializeEmptyValue` |
| `urlsearchparams-stringifier.any.js` | `Serialize space` | `WhatwgWptSearchParamsScriptTest>>#testSerializeSpace` |
| `urlsearchparams-stringifier.any.js` | `URLSearchParams connected to URL` | `WhatwgWptSearchParamsScriptTest>>#testConnectedToUrl` |
| `urlsearchparams-stringifier.any.js` | `URLSearchParams must not do newline normalization` | `WhatwgWptSearchParamsScriptTest>>#testNoNewlineNormalization` |
| `urlsearchparams-stringifier.any.js` | `URLSearchParams.toString` | `WhatwgWptSearchParamsScriptTest>>#testStringifier` |
