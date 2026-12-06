import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'parity/lesson_content.dart';

/// The web app runs the same check against its own copy of this snapshot
/// (web/src/lib/parity/lessonContent.test.ts). If this fails, the two apps no longer teach the
/// same thing: make the same change in the web app, then run `npm run parity:update` there.
void main() {
  test('lesson content, wording and rules match the shared snapshot', () {
    final snapshot = jsonDecode(File('test/parity/lesson-content.json').readAsStringSync());
    final mine = jsonDecode(jsonEncode(canonical(lessonContent())));
    expect(mine, equals(snapshot));
  });
}
