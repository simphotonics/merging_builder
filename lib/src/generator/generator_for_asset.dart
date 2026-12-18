import 'dart:async';

import 'package:build/build.dart' show BuildStep;
import 'package:source_gen/source_gen.dart';

/// Generator processing an asset that may not necessarily be a Dart file.
abstract class const GeneratorForAsset() extends Generator {
  /// Returns content generated for `buildStep.inputAsset`.
  /// ```
  /// // If input is not a Dart library:
  /// final input = await buildStep.readAsString(buildStep.inputAsset);
  /// // .. Process input and generate the required content.
  ///
  /// // If the input represents a Dart library:
  /// final library = await buildStep.resover.libraryFor(buildStep.inputId);
  /// // .. Iterate over the library elements and generate the
  /// // required content.
  /// ```
  Future<String> generateForAsset(BuildStep buildStep);
}
