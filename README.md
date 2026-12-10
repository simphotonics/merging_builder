
# Merging Builder

[![Dart](https://github.com/simphotonics/merging_builder/actions/workflows/dart.yml/badge.svg)](https://github.com/simphotonics/merging_builder/actions/workflows/dart.yml)

## Introduction

Source code generation has become an important software development tool
when building and maintaining a large number of data models,
data access object, widgets, etc.

The premise of *source code generation* is that we can specify
few details and flesh out the rest of the classes,
and methods during the build process.

The library [`merging_builder`][merging_builder]
includes the following builder classes:

* Merging builders read *several input files* and write
merged output to *one output file* to a custom location.

* Group builders read input files and
write output files to a custom location.


## Usage

Following the example of [`source_gen`][source_gen], it is common practice to
separate *builders* and *generators* from the code using those builders.

In the [example] project provided, the package defining a new
builder is called `researcher_builder` and the package using this
builder is called `researcher`.
To set up a build system the following steps are required:

### 1. Builder Package Setup

1. Include [`merging_builder`][merging_builder],
[`build`][build], and [`source_gen`][source_gen]
as *dependencies* in the file `pubspec.yaml` (see [example]).

2. Create a custom generator that extends either `GeneratorForAnnotation`,
`GeneratorForAsset`, `MergingGenerator`, or `MergingGeneratorForAnnotion`.

3. Define a custom builder.
   Following the example of [`source_gen`][source_gen],
   builders are typically placed in a file called: `builder.dart`
   located in the `lib` folder of the builder package.
   * Merging builders may specify input using the wildcard characters `*`.
   * Group builders may specify input using the group capture notation `{{}}`.
   * The builder definition includes default options (
    that can be overwritten by the user of the builder by specifying
    them explicitly in their local file `build.yaml`).

4. Add a builder configuration:  The build extensions for
merging builders must be specified using the notation
available for *synthetic input*. For example, `"$lib$"` indicates that the
input files are located in the folder `lib` or a subfolder thereof.

    ```Yaml
    builders:
      add_names_builder:
        import: "package:researcher_builder/builder.dart"
        builder_factories: ["addNamesBuilder"]
        build_extensions: {"lib/$lib$": ["lib/output.dart"]}
        auto_apply: root_package
        build_to: source
      assistant_builder:
        import: "package:researcher_builder/builder.dart"
        builder_factories: ["assistantBuilder"]
        build_extensions: {"lib/$lib$": ["*.dart"]}
        auto_apply: root_package
        build_to: source
    ```

### 2. User Package Setup

The following steps are performed in the package that is using the custom builder:

1. Add dependencies: Add the custom builder package and
[`build_runner`][build_runner] as a *dev_dependencies* in your `pubspec.yaml`
file.

2. Builder configuration: Add the builder to the list of known builders
and configure the available options (thus overwriting the default values).
A sample `build.yaml` file is shown below.

    ```Yaml
     targets:
       $default:
         builders:
           # Configure the builder `pkg_name|builder_name`
           researcher_builder|add_names_builder:
             # Only run this builder on the specified input.
             enabled: true
             # generate_for:
             #   - lib/*.dart
             options:
               input_files: 'lib/input/*.dart'
               output_file: 'lib/output/researchers.dart'
               sort_assets: false
               header: '// Header specified in build.yaml.'
               footer: '// Footer specified in build.yaml.'
           researcher_builder|assistant_builder:
             enabled: true
             options:
               input_files: 'lib/input/*.dart'
               output_files: 'lib/output/assistant_(*).dart'
               root: ''
    ```

3. Initiate the build process by using the command:
   ```console
   # dart run build_runner build --delete-conflicting-outputs --verbose
   ```

## Merging Builders

Builders extending [`MergingBuilder`][MergingBuilder]
read *several input files* and writes merged output to *one output file*.
These builders provides the option to sort and build
the input files in reverse topological order.
If the input file `a.dart` includes file `b.dart`
then `a.dart` will be listed *after* `b.dart`.
This option may be useful when
generating code that needs to list variables or call functions in order
of dependence.
To enable topological sorting set the constructor parameter
`sortAsset: true`. Note: If sorting of input assets is enabled,
input files must not include each other directly or indirectly.

A conventional builder typically calls the generator method `generate` from within
its `build` method to retrieve the generated source-code.

[`MergingBuilder`][MergingBuilder]
calls the [`MergingGenerator`][MergingGenerator] method `generateStream`.
It allows the generator to pass a stream of data-type `T` to the builder,
one stream item for each input file (respectively for each annotated element
in the case of generators extending `MergingGeneratorForAnnotation`.


## Group Builders

Group builder allows specifying one of several input files
and generate corresponding output files for each input file.

The input file path (constructor parameter `inputFiles`) may include
the group capture notation `{{}}`. If it does, then `outputFiles` must also
caputre exactly one group. For example, the input path `lib/input/{{}}.dart`
and output path `lib/output/{{}}.dart` are interpreted such that each
matching input file has a corresponding output file.
For more details, see the file [`example\researcher_builder\builder.dart`][builder.dart].

## Examples

For further information see [example].

## Features and bugs

Please file feature requests and bugs at the [issue tracker].

[issue tracker]: https://github.com/simphotonics/merging_builder/issues

[analyzer]: https://pub.dev/packages/analyzer

[build]: https://pub.dev/packages/build

[build_runner]: https://pub.dev/packages/build_runner

[builder.dart]: https://github.com/simphotonics/merging_builder_example/blob/researcher_builder/lib/builder.dart

[BuildLocation]: https://pub.dev/documentation/merging_builder/latest/merging_builder/BuildLocation.html

[Elements]: https://pub.dev/documentation/analyzer/latest/dart_element_element/dart_element_element-library.html

[computeConstantValue()]: https://pub.dev/documentation/analyzer/latest/dart_element_element/VariableElement/computeConstantValue.html

[ConstantReader]: https://pub.dev/documentation/source_gen/latest/source_gen/ConstantReader-class.html

[class-merging-builder]: https://github.com/simphotonics/merging_builder#class-merging-builder

[example]: https://github.com/simphotonics/merging_builder_example

[DartObject]: https://pub.dev/documentation/analyzer/latest/dart_constant_value/DartObject-class.html

[Generator]: https://pub.dev/documentation/source_gen/latest/source_gen/Generator-class.html

[GeneratorForAnnotation]: https://pub.dev/documentation/source_gen/latest/source_gen/GeneratorForAnnotation-class.html

[Glob]: https://pub.dev/packages/glob

[merging_builder]: https://pub.dev/packages/merging_builder

[researchers.dart]: https://github.com/simphotonics/merging_builder_example/blob/main/researcher/lib/output/researchers.dart

[source_gen]: https://pub.dev/packages/source_gen

[source_gen_test]: https://pub.dev/packages/source_gen_test
