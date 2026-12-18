import 'dart:async';

import 'package:build/build.dart';

import '../emitter/source_emitter.dart';
import '../generator/merging_generator.dart';
import 'merging_builder.dart';

/// Builder that merges its output into one file. All input files are
/// processed including those that are not Dart libraries.
class MergingBuilderForAsset<T> extends MergingBuilder with SourceEmitter {
  new({
    required this.generator,
    required super.inputFiles,
    required super.outputFile,
    super.header,
    super.footer,
    super.sortLibraryAssets,
    super.formatter,
    super.generatedBy,
  });

  /// The generator used to create the source code.
  final MergingGenerator<T> generator;

  /// Writes the merged content to the stand-alone file
  /// specified by [outputFile].
  @override
  Future<void> build(BuildStep buildStep) async {
    log.info(
      'buildStep for ${buildStep.inputId} |-> '
      'allowed outputs: ${buildStep.allowedOutputs}',
    );

    if (hasInvalidInputOutput()) {
      return;
    }

    final assets = await inputAssets(
      buildStep,
      sortLibraryAssets: sortLibraryAssets,
    );

    log.info('Found input non-libraries: ${assets.nonLibraryAssets}');
    log.info('Found input libraries: ${assets.libraryAssets}');

    final source = await generator.generateMergedContent(
      _combineStreams(
        buildStep,
        assets.nonLibraryAssets.followedBy(assets.libraryAssets),
      ),
      buildStep,
    );

    final output = outputId(buildStep);

    // Do not write files with empty content.
    if (source.isEmpty) {
      log.info(
        'Generated content is the empty string. '
        'Skip writing file: $output',
      );
    } else {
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

  /// Processes each input asset, calls [MergingGenerator.generateStreamItem]
  /// and returns a stream of objects of type [T].
  Stream<T> _combineStreams(
    BuildStep buildStep,
    Iterable<AssetId> assetIds,
  ) async* {
    for (final assetId in assetIds) {
      log.fine('Running ${generator.runtimeType} on: ${assetId.path}.');
      yield await generator.generateStreamItem(buildStep, assetId);
    }
  }
}
