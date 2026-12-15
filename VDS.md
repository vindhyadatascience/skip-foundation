# VDS fork record (vindhyadatascience/skip-foundation)

## 1.5.0 port (branch vds/1.5.0, bead RNABrowser-58ug)

Upstream 1.5.0 was merged into 1.4.9-vds.1 (merge commit on vds/1.5.0). Upstream's Package.swift is
unchanged from 1.4.9 (skip >= 1.9.6, skip-lib >= 1.4.1), so nothing dropped or added there.

### Patches carried (all of `git log 1.4.9..1.4.9-vds.1`; none dropped)
- b5f1375 / d97555f FileManager: attributesOfItem modificationDate reads lastModifiedTime (upstream 1.5.0 still
  uses creationTime at FileManager.swift:95), size read as Int64, searchPathForDirectories/urls(for:) with
  applicationSupportDirectory and OptionSet domain masks (fiea.9).
- 745f94d, d6d9553 SkipLib pins (superseded by f89c00f: upstream version ranges; app pins revisions).
- da04841 URLRequest header mutation and OPTIONS normalization parity (+ VDSURLRequestParityTests).
- ed1ea49 Streaming JSON (VDSJSONStreamParser.kt etc.), file streaming (FileHandle), native-style formatting.
- 1e5570b public URLQueryItem(name:value:) (upstream 1.5.0 still has only the internal memberwise init).
- da57b69, 219be9b JSON object keys as raw Strings (fiea.30) and its test.
- c0d66bf malformed Skip warning directives repaired.
- efa2993 / 42eda63 VDS localization reconciled with editable attributed strings (1.4.9).

### Conflicts and resolution
- URLComponents.swift: upstream deleted URLQueryItem.from/queryString (rewrote URLComponents query encoding);
  kept our public init, dropped the now-unused statics.
- LocaleTests.swift: took upstream's tolerant Xcode 27 fallback-key assertions.
- TestURLRequest.swift: kept "options" -> "OPTIONS" (our normalization patch).
- VDSLocalizationInterpolationTests.swift: `let float: Float = 2.5` became `Float(2.5)` because the newer skip
  compiler (1.9.24) rejects untyped Float literals.

### Compatibility fixes found while testing on skip 1.9.24 / skip-lib 1.4.5 / skip-unit 1.8.2
All are Skip-transpiler strictness issues in OUR code, not 1.5.0 changes:
- JSONEncoder.swift: pattern bindings `case .nestedObject(let object)` transpiled to an unescaped Kotlin keyword;
  renamed to `nestedObj` (two sites).
- Tests: Float literals, `\0` and `\u{08}` string escapes, `seek(toOffset:)`/`truncate(atOffset:)` literals
  (now UInt64(...)), a typed `[WritingOptions]` array literal, `XCTAssertEqual(-0.0, 0.0)` (JVM treats them as
  different; now `number == 0.0`), and Set == array-literal comparison in LocaleTests.
- Result: `swift test` 1373 tests, 14 skipped, 0 failures (includes XCSkipTests JVM run).

### Licence and URL accessors (RNABrowser-58ug phase 2)
- Our patches follow upstream's Apache-2.0 licence: removed `SPDX-License-Identifier: MPL-2.0` from FileHandle.swift, the three
  VDSJSON*.kt files and the VDS* test files.
- Android `URL.query` and `URL.fragment` returned the decoded text; Foundation returns them percent-encoded (the decoded form is
  `query(percentEncoded: false)` / `fragment(percentEncoded: false)`). Now both return the raw form. `URL.path` (decoded, trailing
  slash trimmed) already matched; `URL.user`/`password` are unavailable on Android (unchanged). New `VDSURLAccessorTests` runs on
  both runtimes. `swift test`: 1374 tests, 14 skipped, 0 failures.

## 1.5.1 port (RNABrowser-58ug round 2)

Upstream 1.5.1 (released 2026-12-14) was merged into 1.5.0-vds.1 (merge commit on vds/1.5.1). Package.swift is unchanged
from 1.5.0 (skip >= 1.9.6, skip-lib >= 1.4.1). 1.5.1 contains one change over 1.5.0: 03f7e56 "Prevent NumberFormatter crashes
with language-only locales on Android (#151)": `Currency.getInstance(locale)` returning null is now skipped in
NumberFormatter.locale/applyLocalizedPattern instead of assigned (fixes a crash for locales such as "en" without a region).

### Patches carried (all of `git log 1.4.9..1.5.0-vds.1`; none dropped, none touch NumberFormatter.swift)
- Everything listed under the 1.5.0 section above, including the JSONEncoder pattern-binding fix (b86f74f/78815f9) and the
  percent-encoded `URL.query`/`URL.fragment` parity patch (d7c6510): 1.5.1 does not touch URL or JSON code, so none can be dropped.

### Conflicts
- None (clean merge).

### Verification
- `swift test` with skip 1.9.24-vds.3 line (4b230c1d), skip-lib 1.4.5-vds.3, skip-unit 1.7.2-vds.5 as path dependencies:
  1375 tests, 14 skipped, 0 failures (includes XCSkipTests JVM run; JUNIT 1078 tests, 0 failed). New upstream test
  test_percentFormattingWithLanguageOnlyLocale passes on both runtimes.

### Skip 1.9.26 transpiler warnings (RNABrowser-58ug round 2)
- Built with skip 5f55d99d (1.9.26-vds.1), skip-lib 1.4.5-vds.3, skip-unit 1.7.2-vds.5 as edited path dependencies.
- VDSJSONCodecTests raised five Skip warnings: four "Kotlin does not preserve generics at runtime" (`as? [Int]`,
  `as? [String: Int]`, `as? [String: String]` on JSONSerialization results) and one "unable to disambiguate"
  (`decode(Int.self, ...)`: SkipFoundation has Int32/Int64 overloads only). Fixed at source: the casts go through
  element-checked helpers (`as? [Any]` / `as? [AnyHashable: Any]`, then each element), which are stricter than the old
  unchecked JVM cast; the fraction-rejection check now covers both Int32 and Int64.
- Result: zero Skip transpiler warnings from fork code (the remaining 18 are in unmodified upstream test files).
  `swift test`: 1375 tests, 14 skipped, 0 failures; JUNIT 1078 tests, 0 failed.
