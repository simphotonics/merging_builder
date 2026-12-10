import 'dart:async';

import 'package:build/build.dart';

import '../emitter/source_emitter.dart' show SourceEmitter;
import '../generator/generator_for_asset.dart' show GeneratorForAsset;
import 'group_builder.dart';

/// Builder that uses capture group syntax and attempts to
/// create one output file for each input file.
///
/// Does not write an output file if the generated content is an empty
/// string.
class GroupBuilderForAsset({
  required final GeneratorForAsset generator,
  required super.inputFiles,
  required super.outputFiles,
  super.header,
  super.generatedBy,
  super.footer,
  super.formatter,
}) extends GroupBuilder with SourceEmitter {
  @override
  Future<void> build(BuildStep buildStep) async {
    final inputId = buildStep.inputId;

    log.fine('Running ${generator.runtimeType} on: ${inputId.path}.');
    final source = await generator.generateForAsset(buildStep, inputId);

    final output = outputId(buildStep);

    /// Do not write files with empty content.
    if (source.trim().isEmpty) {
      log.fine('Generated content is empty, skip writing: $output');
      return;
    }

    log.info(
      'Writing output: $output | Allowed outputs: ${buildStep.allowedOutputs}',
    );

    // Write generated content to output file.
    await buildStep.writeAsString(
      output,
      formatter(
        emit(
          source: source,
          header: header,
          generatedBy: generatedBy.replaceAll(
            '*',
            generator.runtimeType.toString(),
          ),
          footer: footer,
        ),
        uri: output.uri,
      ),
    );
  }
}
