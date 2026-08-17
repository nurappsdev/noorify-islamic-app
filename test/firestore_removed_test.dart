import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('project source does not reference Firestore package or APIs', () {
    final banned = <String>[
      'cloud_firestore',
      'FirebaseFirestore',
      'CollectionReference',
      'QuerySnapshot',
      'DocumentSnapshot',
      'DocumentReference',
    ];

    final paths = <String>[
      'pubspec.yaml',
      ...Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .map((file) => file.path),
    ];

    final violations = <String>[];
    for (final path in paths) {
      final content = File(path).readAsStringSync();
      for (final symbol in banned) {
        if (content.contains(symbol)) {
          violations.add('$path contains $symbol');
        }
      }
    }

    expect(violations, isEmpty);
  });
}
