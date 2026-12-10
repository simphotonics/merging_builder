import 'dart:async';

import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart'
    show GeneratorForAnnotation, LibraryReader;

import '../emitter/source_emitter.dart';
import 'group_builder.dart';

/// Builder that uses capture group syntax and attempts to
/// create one output file for each input Dart library.
///
/// The builder does not write an output file if the generated content is
/// an empty string.
class GroupBuilderForAnnotation<A>({
  required final GeneratorForAnnotation<A> generator,
  required super.inputFiles,
  required super.outputFiles,
  super.header,
  super.generatedBy,
  super.footer,
  super.formatter,
}) extends GroupBuilder with SourceEmitter {
  @override
  Future<void> build(BuildStep buildStep) async {
    final resolver = buildStep.resolver;
    final inputId = buildStep.inputId;

    log.info(
      'Enter buildStep for ${buildStep.inputId} '
      '|-> allowed outputs: ${buildStep.allowedOutputs}',
    );
    if (await resolver.isLibrary(inputId)) {
      final library = LibraryReader(await resolver.libraryFor(inputId));
      // Calling generator.generate.
      log.fine('Running ${generator.runtimeType} on: $inputId.');
      final source = await generator.generate(library, buildStep);

      final output = outputId(buildStep);

      /// Do not write files with empty content.
      if (source.trim().isEmpty) {
        log.fine('Generated content is empty, skip writing: $output');
        return;
      } else {
        // Create output file name.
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
    } else {
      log.info('Skipping input $inputId. It is not a Dart library. \n');
    }
  }
}
