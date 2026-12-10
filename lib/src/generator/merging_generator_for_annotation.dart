import 'dart:async';

import 'package:analyzer/dart/element/element.dart' show Element;
import 'package:build/build.dart' show BuildStep;
import 'package:source_gen/source_gen.dart';

/// Generic class that extends [GeneratorForAnnotation].
/// 
/// [T] is a generic type and [A] is the type of an annotation.
abstract class const MergingGeneratorForAnnotation<T, A>()
    extends GeneratorForAnnotation<A> {
  /// Generates a stream of objects of type [T]. Each value of [T] is
  /// calculated by calling [generateStreamItemForAnnotatedElement].
  Stream<T> generateStream(LibraryReader library, BuildStep buildStep) async* {
    for (final annotatedElement in library.annotatedWith(typeChecker)) {
      yield generateStreamItemForAnnotatedElement(
        annotatedElement.element,
        annotatedElement.annotation,
        buildStep,
      );
    }
  }

  /// Returns an object of type [T] that will be added to the [Stream]
  /// emitted by [generateStream].
  ///
  /// * Override this method in classes extending
  ///   [MergingGeneratorForAnnotation].
  /// * This method is a generalization of [generateForAnnotatedElement].
  ///
  T generateStreamItemForAnnotatedElement(
    Element element,
    ConstantReader annotation,
    BuildStep buildStep,
  );

  /// Returns the merged content.
  ///
  /// * Override this method in classes extending
  /// [MergingGeneratorForAnnotation].
  /// * Note: [stream] contains objects generated for all annotated elements
  /// found in all files that match the input `Glob` of the builder.
  FutureOr<String> generateMergedContent(Stream<T> stream);

  @override
  FutureOr<String> generateForAnnotatedElement(
    Element element,
    ConstantReader annotation,
    BuildStep buildStep,
  ) {
    return '';
  }
}
