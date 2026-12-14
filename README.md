
# Merging Builder

[![Dart](https://github.com/simphotonics/merging_builder/actions/workflows/dart.yml/badge.svg)](https://github.com/simphotonics/merging_builder/actions/workflows/dart.yml)

## Introduction

Source code generation has become an important software development tool
when building and maintaining a large number of data models,
data access object, widgets, etc. The premise of *source code generation*
is that we can specify few details and flesh out the rest of the classes,
and methods during the build process.

The library [`merging_builder`][merging_builder]
includes the following builder classes:

* Merging builders read *several input files* and write
merged output to *one output file* to a custom location: <br/>
`lib/src/input/*.yaml -> lib/src/output/merged_output.dart`

* Group capture builders read input files and
write output files to a custom location: <br/>
`lib/src/input/{{}}.yaml -> lib/src/output/{{}}.dart`


## Usage

Following the example of [`source_gen`][source_gen], it is common practice to
separate *builders* and *generators* from the code using those builders.
In the [example] project provided, the package defining a custom
builder is called `researcher_builder` and the package using this
builder is called `researcher`.

To set up a build system the following steps are required:

### 1. Builder Package Setup

1. Include [`merging_builder`][merging_builder],
[`build`][build], and [`source_gen`][source_gen]
as *dependencies* in the file `pubspec.yaml`, see [example].

2. Define a custom generator by extending one of the abstract classes: <br/>
`GeneratorForAnnotation`,`GeneratorForAsset`, `MergingGenerator`,
 or `MergingGeneratorForAnnotation`.

3. For each custom builder define a builder factory, a function with
   signature `Builder Function(BuilderOptions options)`.
   Builder factories are typically placed in a file named `builder.dart`
   located in the folder `lib`.

   Note that `MergingBuilderForAnnotation` and
   `GroupBuilderForAnnotation` only process dart libraries. (Other input files
   are skipped since they cannot possibly contain annotated
   top-level Dart elements).

   The builder factory includes default [`BuilderOptions`][BuilderOptions]
    that can be overwritten by the user of the builder (by specifying
    them in their local file `build.yaml`).

   ```Dart
    import 'package:build/build.dart';
    import 'package:merging_builder/merging_builder.dart';

    import 'src/generators/add_names_generator.dart';
    import 'src/generators/assistant_generator.dart';

    // Merging builders may specify input using the wildcard character `*`.
    Builder addNamesBuilder(BuilderOptions options) {
      final defaultOptions = BuilderOptions({
        'input_files': 'lib/src/input/*.dart',
        'output_file': 'lib/src/output/researcher_names.dart',
        'header': '// DO NOT MODIFY',
        'footer': '',
        'sort_library_assets': true,
      });

      // Apply the options the user set in the build.yaml file.
      final userOptions = defaultOptions.overrideWith(options);

      return MergingBuilderForAnnotation<List<String>, AddNames>(
        generator: AddNamesGenerator(),
        inputFiles: userOptions.config['input_files'],
        outputFile: userOptions.config['output_file'],
        header: userOptions.config['header'],
        footer: userOptions.config['footer'],
        sortLibraryAssets: userOptions.config['sort_library_assets'],
      );
    }

    // Group builders may specify input using the group capture notation `{{}}`.
    Builder assistantBuilder(BuilderOptions options) {
      final defaultOptions = BuilderOptions({
        'input_files': 'lib/src/input/{{}}.dart',
        'output_files': 'lib/src/output/{{}}_assistant.dart',
        'header': '// DO NOT MODIFY',
        'footer': '',
      });
      // Apply the options the user set in the build.yaml file.
      final userOptions = defaultOptions.overrideWith(options);
      return GroupBuilderForAnnotation(
        generator: AssistantGenerator(),
        inputFiles: userOptions.config['input_files'],
        outputFiles: userOptions.config['output_files'],
        header: userOptions.config['header'],
        footer: userOptions.config['footer'],
      );
    }
   ```
4. Add a builder configuration file named `build.yaml` to the "builder
package" root directory. Import available builders and list their build
extensions. Note that build extensions for
merging builders must be specified using the notation
available for *synthetic input*: lib/$lib$, package/$package$,
test/$test$, web/$web$.

    ```Yaml
    builders:
      # A merging builder
      add_names_builder:
        import: "package:researcher_builder/builder.dart"
        builder_factories: ["addNamesBuilder"]
        build_extensions: {"lib/$lib$": ["lib/src/output/researche_names.dart"]}
        auto_apply: root_package
        build_to: source
      # A group capture builder
      assistant_builder:
        import: "package:researcher_builder/builder.dart"
        builder_factories: ["assistantBuilder"]
        build_extensions: {"lib/src/input/{{}}.dart": ["lib/src/output/{{}}.dart"]}
        auto_apply: root_package
        build_to: source
    ```

### 2. User Package Setup

The following steps are performed in the package that is using the custom builder.

1. Add the custom builder package and
[`build_runner`][build_runner] as a *dev_dependencies* in your `pubspec.yaml`
file.

2. This step is optional. In the root directory of the user package add a file
named `build.yaml`. List the required builders provided by the builder package
in order to enable/disable them and to
configure the available options (thus overwriting the default builder values).
A sample `build.yaml` file is shown below.

    ```Yaml
    targets:
      $default:
        builders:
          # A merging builder. Supports the "*" wildcard symbol.
          researcher_builder|add_names_builder:
            enabled: true
            # Only run this builder on the specified input.
            # generate_for:
            #   - lib/*.dart
            options:
              input_files: 'lib/src/input/*.dart'
              output_file: 'lib/src/output/researchers.dart'
              sort_library_assets: true
              header: '// Header specified in build.yaml.'
              footer: '// Footer specified in build.yaml.'
          # A group builder. Supports group capture notation {{}}
          researcher_builder|assistant_builder:
            enabled: true
            options:
              input_files: 'lib/src/input/{{}}.dart'
              output_files: 'lib/src/output/{{}}_assistant.dart'

    ```

3. Initiate the build process by using the command:
   ```console
   # dart run build_runner build --delete-conflicting-outputs --verbose
   ```

## Merging Builders

Builders extending [`MergingBuilder`][MergingBuilder]
read *several input files* and write merged output to *one output file*.

These builders provides the option to sort and build
the input files in reverse topological order.
If the input file `a.dart` includes file `b.dart`
then `a.dart` will be listed *after* `b.dart`.
This option may be useful when
generating code that needs to list variables or call functions in order
of dependence.
To enable topological sorting set the constructor parameter
`sortLibraryAssets: true`. Note: If sorting of input assets is enabled,
input files must *not* include each other directly or indirectly.


## Group Builders

Group builders allow specifying one or several input files
and generate corresponding output files for each input file.

The input file path (builder constructor parameter `inputFiles`) may include
one group capture construct `{{}}`. If it does, then `outputFiles` must also
capture exactly one group. The caret symbol at the start of a path: `^dir/...`
ensure that only paths starting with `dir` will match.


## Examples

For further information see [example].

## Features and bugs

Please file feature requests and bugs at the [issue tracker].

[issue tracker]: https://github.com/simphotonics/merging_builder/issues

[analyzer]: https://pub.dev/packages/analyzer

[build]: https://pub.dev/packages/build

[build_runner]: https://pub.dev/packages/build_runner

[BuilderOptions]: https://pub.dev/documentation/build/latest/build/BuilderOptions-class.html

[example]: https://github.com/simphotonics/merging_builder_example

[Generator]: https://pub.dev/documentation/source_gen/latest/source_gen/Generator-class.html

[GeneratorForAnnotation]: https://pub.dev/documentation/source_gen/latest/source_gen/GeneratorForAnnotation-class.html

[Glob]: https://pub.dev/packages/glob

[merging_builder]: https://pub.dev/packages/merging_builder

[MergingBuilder]: https://pub.dev/documentation/merging_builder/latest/merging_builder/MergingBuilder-class.html

[source_gen]: https://pub.dev/packages/source_gen
