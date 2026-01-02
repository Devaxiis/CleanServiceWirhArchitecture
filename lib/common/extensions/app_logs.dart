

import 'dart:developer';

import 'package:flutter/foundation.dart';

extension LogerExtension on Object {

  //todo Info logger.
  // ignore: non_constant_identifier_names
  void l_i(String msg, {String name = "I"}) {
    if (!kReleaseMode && kDebugMode) {
      log(msg, name: name, level: 800); // Info
    }
  }

  //todo Warning logger.
  // ignore: non_constant_identifier_names
  void l_w(String msg, {String name = "W"}) {
    if (!kReleaseMode && kDebugMode) {
      log(msg, name: name, level: 900); // Warning
    }
  }

  //todo Error logger.
  // ignore: non_constant_identifier_names
  void l_e(
    String msg, {
    Object? err,
    StackTrace? trace,
    String name = "Error",
  }) {
    if (!kReleaseMode && kDebugMode) {
      log(msg, name: name, level: 1000, error: err, stackTrace: trace,); // Error
    }
  }

  //todo Pretty logger.
  void logPretty([String? title]) {
    if (kDebugMode) {
      final objectTitle = title ?? 'themates';
      final separator = '=' * 50;
      log('\n$separator\n📦 $objectTitle:\n${toString()}\n$separator',
        name: _getCallerInfo(),
      );
    }
  }

  //todo Coller info.
  String _getCallerInfo() {
    final stackTrace = StackTrace.current;
    final frames = stackTrace.toString().split('\n');
    
    if (frames.length > 3) {
      final callerFrame = frames[3];
      final match = RegExp(r'#\d+\s+(.+?)\s+\((.+?):(\d+):\d+\)').firstMatch(callerFrame);
      if (match != null) {
        final className = match.group(1)?.split('.').first ?? 'Unknown';
        final fileName = match.group(2)?.split('/').last ?? 'Unknown';
        return '$className ($fileName)';
      }
    }
    return 'Unknown';
  }
  //todo
}