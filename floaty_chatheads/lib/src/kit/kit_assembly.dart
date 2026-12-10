/// Builds the three parts of a kit so a kit registers all of them or none.
abstract final class KitAssembly {
  /// Creates [first], [second] and [third] in order. When a later part
  /// throws, the parts already created are undone with [undoFirst] and
  /// [undoSecond] before the error is rethrown.
  static (A, B, C) build<A, B, C>(
    A Function() first,
    B Function() second,
    C Function() third,
    void Function(A part) undoFirst,
    void Function(B part) undoSecond,
  ) {
    final a = first();
    try {
      final b = second();
      try {
        return (a, b, third());
      } on Object {
        undoSecond(b);
        rethrow;
      }
    } on Object {
      undoFirst(a);
      rethrow;
    }
  }
}
