// The default Dart formatter
import 'package:dart_style/dart_style.dart' show DartFormatter;

/// Function used to format the generated output before it
/// is written to a file by a builder.
typedef Formatter = String Function(String input, {Object? uri});

/// The default Dart formatter.
String dartFormatter(String source, {Object? uri}) {
  return DartFormatter(languageVersion: DartFormatter.latestLanguageVersion)
      .format(source, uri: uri);
}

/// Returns [source] unchanged.
String bypassFormatter(String source, {Object? uri}) {
  return source;
}
