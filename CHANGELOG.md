
## 3.0.0
- Renamed `GroupBuilderForAnnotation` -> `GroupBuilderForLibraryAsset`.
- This builder now requires a `GeneratorForLibraryAsset<A, T>`,
  which processes all annotations of type `A` found in the input asset and
  creates a merged output.
- Renamed method `generateStream` -> `stream`, see
  `MergingGeneratorForAnnotation`.

## 2.1.0
- Changed the signature of `generateForAsset` in `GeneratorForAsset`. The
parameter `AssetId` inputId was removed since it can be retrieved using
`final inputId = buildStep.inputId;`

## 2.0.0
 - Breaking changes:
   * Removed `BuildLocation`, `SyntheticBuilder`, `StandaloneBuilder`.
   * The replacement for `StandaloneBuilder` is `GroupBuilderForAnnotation`.
     Note that group builders use group capture syntax `{{}}` instead of a `*`
     wildcard, to match the corresponding entry in the file `build.yaml`.
   * Added the builders: `GroupBuilder`, `GroupBuilderForAsset`,
     `GroupBuilderForAnnotation`, `MergingBuilderForAsset`, and
     `MergingBuilderForAnnotation`.
  * Added the generators: `GeneratorForAsset`, `MergingGenerator`,
  `MergingGeneratorForAnnotation`.

## 1.1.3
- Fixed bug where `MergingBuilder` and `StandaloneBuilder` would write output
  even when the generated content is empty.

## 1.1.2
- Updated dependencies.

## 1.1.1
- Removed dependency on `lazy_memo`.

## 1.1.0
- Requires Dart SDK ^3.13.0
- Updated docs and dependencies.

## 1.0.0
- Requires analyser ^14.1.0.

## 0.3.2
- Updated dependencies.

## 0.3.1
- Amended docs and package description.

## 0.3.0
* Breaking changes:
  - Removed class `SyntheticInput` and replaced it with the enum
    `BuildLocation`.
  - Type parameters of `MergingBuilder` now match the type parameters
    of its instance of `MergingGenerator`.
* Fixed bug in SyntheticBuilder related to the process order of
  dependent input files.
* Requires SDK ^0.3.9 and analyzer ^8.2.0
* Updated dependencies.


## 0.2.8
* Updated dependencies
* Requires SDK ^0.3.6, and analyzer ^7.0.0.

## 0.2.7
* Updated dependencies.
* Added topics to `pubspec.yaml`.

## 0.2.6
* Updated dependencies.
* Removed explicit dependency on package `meta`.

## 0.2.5

* Updated examples and docs.
* Moved example folder to repository: [merging_builder_example](https://github.com/simphotonics/merging_builder_example)

## 0.2.4

* Updated dependencies.

## 0.2.3

* Updated dependencies.
* Removed `test` directory from `example/researcher`.
  Reason: `BuildStep` is now a sealed class and may not be extended or implemented.

## 0.2.2

Migrated CI to github.

## 0.2.1

Expanded Dart docs.

## 0.2.0

Migrated to null-safety.

## 0.1.6

Renamed classes `LibDir` and `PackageDir` to `LibDir` and `PackageDir`.

## 0.1.5

Added abstract class [`SyntheticBuilder`][SyntheticBuilder].

## 0.1.4

Package now uses `quote_builder` as dev_dependency.

## 0.1.3

Applied pedantic lint suggestions. Removed builder getters: `outputDirectory` and `outputPath`.

## 0.1.2

Amended docs.

## 0.1.1

Amended docs.

## 0.1.0

Added classes `SyntheticBuilder` and `StandaloneBuilder`.

## 0.0.9

Extended example `researcher_builder`. The builder `addNamesBuilder` now handles `BuilderOptions` specified in the `build.yaml` file of the package consuming the config settings, `researcher`.

## 0.0.8

Amended docs and hyperlinks. Changed `MergingBuilder` log message type from `log.info` to `log.fine`.

## 0.0.7

Changed `MergingBuilder` log message type from `log.fine` to `log.info`.


## 0.0.6

Updated to latest version of `directed_graph`.

## 0.0.5

Changed format of README.md hyperlinks.

## 0.0.4

Amended typo in README.md.

## 0.0.3

Amended docs.

## 0.0.2

Amended docs, renamed builder method `combinedStream` to `combineStreams`.
Renamed generator method `mergedContent` to `generateMergedContent`.

## 0.0.1

Initial version of the library.

[SyntheticBuilder]: https://pub.dev/documentation/merging_builder/latest/merging_builder/SyntheticBuilder-class.html