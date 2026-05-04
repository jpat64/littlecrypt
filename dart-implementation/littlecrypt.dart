/*
  Littlecrypt.dart
    USAGE: `dart littlecrypt.dart [options]
  
  Options:
    -t [term]             the term to encrypt or decrypt (required)
                            -tf [file_location] if the term is the contents of a file
    -me -md               the mode to use
                            -me to encrypt, -md to decrypt
    -c [term]             the character sequence of the plaintext or ciphertext (for Littlecrypt, these should always be the same)
                            -cs is shorthand for the standard character sequence
    -o [term]             the offset equation for encryption. This should be self-reversible.
                            -os is shorthand for the standard offset (linear: (index) => index)
                            -op [term] is shorthand for the standard offset plus offset based on the provided term
                            -opf [file_location] is shorthand for the standard offset plus offset based on the term in the `file_location`
    -f [file_location]    the file location to output the resulting text
*/
import 'dart:io';

enum LittlecryptMode { Encrypt, Decrypt }

enum LittlecryptCharacterSequence {
  standard(
    set:
        "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ,.:'/?!@#\$%^&*()[]{}-_+=\n\t\\\"",
    key: "-cs",
  );

  const LittlecryptCharacterSequence({required this.set, required this.key});
  final String set;
  final String key;
}

enum LittlecryptOffsetFunction {
  standard(func: _standard, key: "-os", termKey: "-ost", fileKey: "-osf");

  const LittlecryptOffsetFunction({
    required this.func,
    required this.key,
    required this.termKey,
    required this.fileKey,
  });

  final int Function(
    int index,
    String? term,
    LittlecryptCharacterSequence? sequence,
  )
  func;
  final String key;
  final String termKey;
  final String fileKey;

  static int _standard(
    int index,
    String? term,
    LittlecryptCharacterSequence? sequence,
  ) {
    return index + _termOffset(index, term, sequence);
  }

  static int _termOffset(
    int index,
    String? term,
    LittlecryptCharacterSequence? sequence,
  ) {
    if (term == null) {
      return 0;
    } else {
      LittlecryptCharacterSequence useThisSequence =
          sequence ?? LittlecryptCharacterSequence.standard;
      String termChar = term.substring(
        (index % term.length),
        (index % term.length) + 1,
      );
      return useThisSequence.set.indexOf(termChar);
    }
  }
}

void main(List<String> args) {
  checkArgs(args);

  var termIndex = args.indexWhere((e) => ['-t', '-tf'].contains(e));
  String term = getTerm(args[termIndex + 1], args[termIndex] == '-tf');
  LittlecryptMode mode = args.contains('-me')
      ? LittlecryptMode.Encrypt
      : LittlecryptMode.Decrypt;

  LittlecryptCharacterSequence sequence = getSequence(args);
  (LittlecryptOffsetFunction func, String? term) offsetRecord = getOffset(args);

  String returned;
  switch (mode) {
    case LittlecryptMode.Encrypt:
      returned = encrypt(term, sequence, offsetRecord.$1, offsetRecord.$2);
      break;
    case LittlecryptMode.Decrypt:
      returned = decrypt(term, sequence, offsetRecord.$1, offsetRecord.$2);
      break;
  }

  print(
    "${mode.name} [${term}] using sequence [${sequence.name}] and offset func [${offsetRecord.$1.name}]${offsetRecord.$2 != null ? ' for offset term [${offsetRecord.$2}]' : ''}",
  );

  print('returned: ${returned}');
  int outfileIndex = args.indexOf('-f');
  if (outfileIndex >= 0) {
    String filename = args[outfileIndex + 1];
    File(filename).writeAsStringSync(returned);
  }
}

String encrypt(
  String term,
  LittlecryptCharacterSequence sequence,
  LittlecryptOffsetFunction func,
  String? offsetTerm,
) {
  String toReturn = "";
  for (int i = 0; i < term.length; i++) {
    int initialIndex = sequence.set.indexOf(term.substring(i, i + 1));
    int offset = func.func(i, offsetTerm, sequence);
    toReturn += sequence.set.substring(
      (initialIndex + offset) % sequence.set.length,
      ((initialIndex + offset) % sequence.set.length) + 1,
    );
  }
  return toReturn;
}

String decrypt(
  String term,
  LittlecryptCharacterSequence sequence,
  LittlecryptOffsetFunction func,
  String? offsetTerm,
) {
  String toReturn = "";
  for (int i = 0; i < term.length; i++) {
    int initialIndex = sequence.set.indexOf(term.substring(i, i + 1));
    int offset = func.func(i, offsetTerm, sequence);
    toReturn += sequence.set.substring(
      (initialIndex - offset) % sequence.set.length,
      ((initialIndex - offset) % sequence.set.length) + 1,
    );
  }
  return toReturn;
}

void checkArgs(List<String> args) {
  if (args.contains('-t') || args.contains('-tf')) {
    if (args.contains('-me') || args.contains('-md')) {
      return;
    }
    throw Exception(
      "usage: dart littlecrypt.dart -me OR dart.littlecrypt.dart -md",
    );
  }
  throw Exception(
    "usage: dart littlecrypt.dart -t [term] OR dart littlecrypt.dart -tf [file_location]",
  );
}

String getTerm(String text, bool file) {
  if (file) {
    return File(text).readAsStringSync();
  } else {
    return text;
  }
}

LittlecryptCharacterSequence getSequence(List<String> args) {
  for (LittlecryptCharacterSequence sequence
      in LittlecryptCharacterSequence.values) {
    if (args.contains(sequence.key)) {
      return sequence;
    }
  }

  return LittlecryptCharacterSequence.standard;
}

(LittlecryptOffsetFunction func, String? term) getOffset(List<String> args) {
  for (LittlecryptOffsetFunction func in LittlecryptOffsetFunction.values) {
    if (args.contains(func.key)) {
      return (func, null);
    } else if (args.contains(func.termKey)) {
      int offsetIndex = args.indexOf(func.termKey);
      return (func, args[offsetIndex + 1]);
    } else if (args.contains(func.fileKey)) {
      int offsetIndex = args.indexOf(func.fileKey);
      String fileContents = File(args[offsetIndex + 1]).readAsStringSync();
      return (func, fileContents);
    }
  }

  return (LittlecryptOffsetFunction.standard, null);
}
