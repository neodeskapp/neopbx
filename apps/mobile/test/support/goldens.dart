import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// Golden pictures are made and compared on Linux (CI and the developer's
/// Linux sandbox): text is drawn a little differently on each system. On
/// other systems the comparison is skipped and says so; run them in CI.
bool get goldensHere => Platform.isLinux || Platform.environment['NEOPBX_GOLDENS'] == 'on';

void configureGoldens() {
  if (!goldensHere && goldenFileComparator is LocalFileComparator) {
    goldenFileComparator = _SkipComparator(goldenFileComparator as LocalFileComparator);
  }
}

class _SkipComparator extends LocalFileComparator {
  _SkipComparator(LocalFileComparator base) : super(base.basedir.resolve('x.dart'));

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    markTestSkipped('golden $golden is compared on Linux only');
    return true;
  }

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) => super.update(golden, imageBytes);
}
