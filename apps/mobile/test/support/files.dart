import 'dart:io';

/// A file's text with Windows line ends turned into Unix ones, so the
/// freshness checks pass on a Windows checkout too.
String readText(String path) => File(path).readAsStringSync().replaceAll('\r\n', '\n');
