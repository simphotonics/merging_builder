import 'dart:async';

import 'package:analyzer/dart/element/element.dart' show Element;
import 'package:build/build.dart' show BuildStep;
import 'package:source_gen/source_gen.dart';

/// Generator processing Dart libraries containing to level elements
/// annotated with constants of type [A].
abstract class const GeneratorForLibraryAsset<A, T>()
    extends GeneratorForAnnotation<A> {
  /// Generates a stream of objects of type [T]. Each value of [T] is
  /// calculated by calling [generateStreamItemForAnnotatedElement].
  Stream<T> stream(BuildStep buildStep) async* {
    final resolver = buildStep.resolver;
    if (!(await resolver.isLibrary(buildStep.inputId))) {
      return;
    }
    final library = LibraryReader(await resolver.libraryFor(buildStep.inputId));
    for (final annotatedElement in library.annotatedWith(typeChecker)) {
      yield generateStreamItemForAnnotatedElement(
        annotatedElement.element,
        annotatedElement.annotation,
        buildStep,
      );
    }
  }

  /// Returns an object of type [T] that will be added to the [Stream]
  /// emitted by [stream].
  ///
  /// * Override this method in classes extending
  ///   [GeneratorForLibraryAsset].
  /// * This method is a generalization of [generateForAnnotatedElement].
  ///
  T generateStreamItemForAnnotatedElement(
    Element element,
    ConstantReader annotation,
    BuildStep buildStep,
  );

  /// Returns the content generated after processing all annotated top level
  /// elements found in the asset `buildStep.inputId`.
  /// ```
  /// // Usage
  /// final b = StringBuffer();
  /// b.writeln("import package:'my_package/my_package.dart';");
  /// await for (final item in stream){
  ///   b.writeln(...) // Adding content
  /// }
  /// return b.toString();
  /// ```
  Future<String> generateForAsset(Stream<T> stream, BuildStep buildStep);
}
