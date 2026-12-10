mixin SourceEmitter {
  /// Adds a [header] and [footer] to the [source].
  String emit({
    required String source,
    String header = '',
    String generatedBy = '',
    String footer = '',
  }) {
    final b = StringBuffer();

    if (header.isNotEmpty) {
      b.writeln(header);
    }
    if (generatedBy.isNotEmpty) {
      b.writeln(generatedBy);
    }
    b.writeln('');
    b.writeln(source.trim());
    if (footer.isNotEmpty) {
      b.writeln('');
      b.writeln(footer);
    }
    return b.toString();
  }
}
