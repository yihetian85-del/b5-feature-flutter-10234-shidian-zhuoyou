#!/usr/bin/env dart
/// Independent verifier for B5-FEATURE-FLUTTER-10234.
///
/// It assembles scratch Flutter projects from each candidate's `lib/`, installs
/// the hidden acceptance suite that lives in `verifier/tests/`, and runs it.
/// Hidden tests use their own synthetic task IDs and an independent ScoreRepository
/// double, so neither the starter workspace nor a hard-coded demo can pass.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

const String verifierVersion = '1.0.0';
const int expectedHiddenTests = 15;

class Candidate {
  const Candidate(this.name, this.relativeDir, this.expectPass);

  final String name;
  final String relativeDir;
  final bool expectPass;
}

const List<Candidate> candidates = [
  Candidate('starter', 'app', false),
  Candidate('reference', 'solutions/reference', true),
  Candidate('alt', 'solutions/alt', true),
  Candidate('negative-incomplete', 'negative/incomplete', false),
  Candidate('negative-hardcoded', 'negative/hardcoded', false),
];

class CandidateResult {
  CandidateResult({
    required this.candidate,
    required this.tests,
    required this.passed,
    required this.failed,
    required this.skipped,
    required this.failingNames,
    required this.missingReason,
    required this.exitCode,
  });

  final Candidate candidate;
  final int tests;
  final int passed;
  final int failed;
  final int skipped;
  final List<String> failingNames;
  final String? missingReason;
  final int? exitCode;

  bool get actualPass => tests == expectedHiddenTests && failed == 0;

  bool get expectedMatched {
    if (tests != expectedHiddenTests) return false;
    return candidate.expectPass ? failed == 0 : failed > 0;
  }
}

Future<void> main(List<String> arguments) async {
  String? flutterArgument;
  String? reportPath;
  var keepWork = false;
  var only = '';

  for (var index = 0; index < arguments.length; index++) {
    final arg = arguments[index];
    if (arg == '--help' || arg == '-h') {
      stdout.writeln(_usage);
      return;
    }
    if (arg == '--keep-work') {
      keepWork = true;
      continue;
    }
    if (arg == '--flutter' || arg == '--report' || arg == '--only') {
      if (index + 1 >= arguments.length) {
        stderr.writeln('Missing value for $arg');
        stderr.writeln(_usage);
        exitCode = 64;
        return;
      }
      final value = arguments[++index];
      if (arg == '--flutter') flutterArgument = value;
      if (arg == '--report') reportPath = value;
      if (arg == '--only') only = value;
      continue;
    }
    if (arg.startsWith('--flutter=')) {
      flutterArgument = arg.substring('--flutter='.length);
      continue;
    }
    if (arg.startsWith('--report=')) {
      reportPath = arg.substring('--report='.length);
      continue;
    }
    if (arg.startsWith('--only=')) {
      only = arg.substring('--only='.length);
      continue;
    }
    stderr.writeln('Unknown option: $arg');
    stderr.writeln(_usage);
    exitCode = 64;
    return;
  }

  final root = _packageRoot();
  final testsDir = Directory('${root.path}${Platform.pathSeparator}verifier${Platform.pathSeparator}tests');
  if (!testsDir.existsSync()) {
    stderr.writeln('Verifier tests not found: ${testsDir.path}');
    exitCode = 66;
    return;
  }

  final flutter = _resolveFlutter(flutterArgument);
  final env = Map<String, String>.from(Platform.environment)
    ..['FLUTTER_SUPPRESS_ANALYTICS'] = 'true';

  stdout.writeln('B5-FEATURE-FLUTTER-10234 independent verifier v$verifierVersion');
  stdout.writeln('Package root : ${root.path}');
  stdout.writeln('Flutter      : $flutter');
  stdout.writeln('Hidden tests : $expectedHiddenTests tests');
  stdout.writeln('');

  final selected = only.isEmpty
      ? candidates
      : candidates.where((candidate) => candidate.name == only).toList();
  if (selected.isEmpty) {
    stderr.writeln('Unknown candidate for --only: $only');
    exitCode = 64;
    return;
  }

  final workRoot = Directory.systemTemp.createTempSync('b5_flutter_verifier_');
  final results = <CandidateResult>[];
  String? toolchain;
  try {
    for (final candidate in selected) {
      final result = await _runCandidate(
        root: root,
        testsDir: testsDir,
        candidate: candidate,
        flutter: flutter,
        env: env,
        workRoot: workRoot,
      );
      results.add(result);
      stdout.writeln(_formatResult(result));
      if (result.failingNames.isNotEmpty) {
        for (final name in result.failingNames.take(6)) {
          stdout.writeln('    failing: $name');
        }
        if (result.failingNames.length > 6) {
          stdout.writeln('    ... ${result.failingNames.length - 6} more');
        }
      }
      if (result.missingReason != null) {
        stdout.writeln('    invalid: ${result.missingReason}');
      }
      stdout.writeln('');
    }

    final versionResult = await _runProcess(
      flutter,
      ['--version'],
      env: env,
      timeout: const Duration(minutes: 2),
    );
    toolchain = '${versionResult.stdout}${versionResult.stderr}'.trim();

    final matrixOk = results.length == selected.length &&
        results.every((result) => result.expectedMatched);
    stdout.writeln('Matrix: ${matrixOk ? 'PASS' : 'FAIL'}');
    for (final result in results) {
      stdout.writeln(
        '  ${result.candidate.name.padRight(22)} '
        'actual=${result.actualPass ? 'PASS' : 'FAIL'} '
        'expected=${result.candidate.expectPass ? 'PASS' : 'FAIL'} '
        '${result.expectedMatched ? 'OK' : 'MISMATCH'}',
      );
    }

    if (reportPath != null) {
      final report = {
        'package': 'B5-FEATURE-FLUTTER-10234',
        'verifierVersion': verifierVersion,
        'generatedAt': DateTime.now().toUtc().toIso8601String(),
        'expectedHiddenTests': expectedHiddenTests,
        'matrix': matrixOk ? 'PASS' : 'FAIL',
        'toolchain': toolchain,
        'flutterCommand': flutter,
        'candidates': [
          for (final result in results)
            {
              'name': result.candidate.name,
              'directory': result.candidate.relativeDir,
              'expected': result.candidate.expectPass ? 'pass' : 'fail',
              'actual': result.actualPass ? 'pass' : 'fail',
              'matched': result.expectedMatched,
              'tests': result.tests,
              'passed': result.passed,
              'failed': result.failed,
              'skipped': result.skipped,
              'failingTests': result.failingNames,
              'invalidReason': result.missingReason,
              'flutterTestExitCode': result.exitCode,
            },
        ],
      };
      final file = File(reportPath);
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(report));
      stdout.writeln('Report written: ${file.absolute.path}');
    }

    if (!matrixOk) {
      exitCode = 1;
    }
  } finally {
    if (!keepWork) {
      try {
        if (workRoot.existsSync()) workRoot.deleteSync(recursive: true);
      } on FileSystemException catch (error) {
        stderr.writeln('Could not clean temporary verifier directory: $error');
      }
    } else {
      stdout.writeln('Kept work directory: ${workRoot.path}');
    }
  }
}

Future<CandidateResult> _runCandidate({
  required Directory root,
  required Directory testsDir,
  required Candidate candidate,
  required String flutter,
  required Map<String, String> env,
  required Directory workRoot,
}) async {
  final candidateDir = Directory(
    '${root.path}${Platform.pathSeparator}${candidate.relativeDir}',
  );
  final libDir = Directory('${candidateDir.path}${Platform.pathSeparator}lib');
  final pubspec = File('${candidateDir.path}${Platform.pathSeparator}pubspec.yaml');
  if (!libDir.existsSync()) {
    return CandidateResult(
      candidate: candidate,
      tests: 0,
      passed: 0,
      failed: 0,
      skipped: 0,
      failingNames: const [],
      missingReason: 'missing lib directory: ${libDir.path}',
      exitCode: null,
    );
  }
  if (!pubspec.existsSync()) {
    return CandidateResult(
      candidate: candidate,
      tests: 0,
      passed: 0,
      failed: 0,
      skipped: 0,
      failingNames: const [],
      missingReason: 'missing pubspec.yaml: ${pubspec.path}',
      exitCode: null,
    );
  }

  final project = Directory(
    '${workRoot.path}${Platform.pathSeparator}${candidate.name}',
  )..createSync(recursive: true);
  File('${project.path}${Platform.pathSeparator}pubspec.yaml')
      .writeAsStringSync(pubspec.readAsStringSync());
  final lock = File('${candidateDir.path}${Platform.pathSeparator}pubspec.lock');
  if (lock.existsSync()) {
    File('${project.path}${Platform.pathSeparator}pubspec.lock')
        .writeAsStringSync(lock.readAsStringSync());
  }
  _copyDirectory(libDir, Directory('${project.path}${Platform.pathSeparator}lib'));
  _copyDirectory(testsDir, Directory('${project.path}${Platform.pathSeparator}test'));

  final pubGet = await _runProcess(
    flutter,
    ['pub', 'get'],
    workingDirectory: project.path,
    env: env,
    timeout: const Duration(minutes: 6),
  );
  if (pubGet.exitCode != 0) {
    stderr.writeln('[${candidate.name}] flutter pub get failed:');
    stderr.writeln(pubGet.stdout);
    stderr.writeln(pubGet.stderr);
    return CandidateResult(
      candidate: candidate,
      tests: 0,
      passed: 0,
      failed: 0,
      skipped: 0,
      failingNames: const [],
      missingReason: 'flutter pub get failed',
      exitCode: pubGet.exitCode,
    );
  }

  final testRun = await _runProcess(
    flutter,
    ['test', '--no-pub', '--reporter', 'json'],
    workingDirectory: project.path,
    env: env,
    timeout: const Duration(minutes: 12),
  );

  final parsed = _parseReporter(testRun.stdout);
  if (parsed.total == 0) {
    stderr.writeln('[${candidate.name}] no hidden tests completed.');
    if (parsed.sawLoadFailure) {
      stderr.writeln('The hidden test file failed to load (compile/import error).');
    }
    stderr.writeln(testRun.stdout);
    stderr.writeln(testRun.stderr);
    return CandidateResult(
      candidate: candidate,
      tests: 0,
      passed: 0,
      failed: 0,
      skipped: 0,
      failingNames: const [],
      missingReason: 'hidden suite did not run to completion',
      exitCode: testRun.exitCode,
    );
  }

  return CandidateResult(
    candidate: candidate,
    tests: parsed.total,
    passed: parsed.passed,
    failed: parsed.failed,
    skipped: parsed.skipped,
    failingNames: parsed.failingNames,
    missingReason: parsed.total == expectedHiddenTests
        ? null
        : 'expected $expectedHiddenTests hidden tests, ran ${parsed.total}',
    exitCode: testRun.exitCode,
  );
}

class _ReporterSummary {
  int total = 0;
  int passed = 0;
  int failed = 0;
  int skipped = 0;
  bool sawLoadFailure = false;
  final List<String> failingNames = [];
}

_ReporterSummary _parseReporter(String output) {
  final summary = _ReporterSummary();
  final names = <int, String>{};
  for (final line in const LineSplitter().convert(output)) {
    final trimmed = line.trim();
    if (!trimmed.startsWith('{')) continue;
    Map<String, dynamic> event;
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is! Map) continue;
      event = decoded.cast<String, dynamic>();
    } on FormatException {
      continue;
    }
    final type = event['type'];
    if (type == 'testStart') {
      final test = event['test'];
      if (test is Map && test['id'] is int && test['name'] is String) {
        final name = test['name'] as String;
        names[test['id'] as int] = name;
        if (name.startsWith('loading ') && name.contains('[E]')) {
          summary.sawLoadFailure = true;
        }
      }
    } else if (type == 'testDone') {
      final id = event['testID'];
      if (id is! int) continue;
      final name = names[id] ?? '';
      if (!name.startsWith('hidden:')) continue;
      if (event['hidden'] == true) continue;
      summary.total += 1;
      final result = event['result'];
      if (event['skipped'] == true) {
        summary.skipped += 1;
      } else if (result == 'success') {
        summary.passed += 1;
      } else {
        summary.failed += 1;
        summary.failingNames.add(name);
      }
    }
  }
  summary.failingNames.sort();
  return summary;
}

String _formatResult(CandidateResult result) {
  final actual = result.tests == 0
      ? 'ERROR'
      : (result.failed == 0 && result.tests == expectedHiddenTests ? 'PASS' : 'FAIL');
  final expected = result.candidate.expectPass ? 'PASS' : 'FAIL';
  final matched = result.expectedMatched ? 'OK' : 'MISMATCH';
  return '${result.candidate.name.padRight(22)} $actual  '
      'tests=${result.tests} passed=${result.passed} failed=${result.failed} '
      'expected=$expected $matched';
}

Future<ProcessResult> _runProcess(
  String executable,
  List<String> arguments, {
  String? workingDirectory,
  Map<String, String>? env,
  required Duration timeout,
}) async {
  try {
    return await Process.run(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      environment: env,
      runInShell: Platform.isWindows,
    ).timeout(timeout);
  } on TimeoutException {
    return ProcessResult(0, -1, '', 'Timed out after ${timeout.inSeconds}s');
  } on ProcessException catch (error) {
    return ProcessResult(0, -1, '', 'Could not launch $executable: $error');
  }
}

void _copyDirectory(Directory source, Directory destination) {
  destination.createSync(recursive: true);
  for (final entity in source.listSync(followLinks: false)) {
    final name = entity.uri.pathSegments.lastWhere(
      (segment) => segment.isNotEmpty,
      orElse: () => '',
    );
    final target = '${destination.path}${Platform.pathSeparator}$name';
    if (entity is Directory) {
      _copyDirectory(entity, Directory(target));
    } else if (entity is File) {
      entity.copySync(target);
    }
  }
}

Directory _packageRoot() {
  final scriptFile = File.fromUri(Platform.script).absolute;
  final scriptDir = scriptFile.parent;
  // `dart verifier/run.dart` and `dart verifier/run.dart --...` both put the
  // runner directly in the package's verifier directory.
  final root = scriptDir.parent;
  if (File('${root.path}${Platform.pathSeparator}task.md').existsSync()) {
    return root;
  }
  var current = Directory.current;
  for (var depth = 0; depth < 4; depth++) {
    if (File('${current.path}${Platform.pathSeparator}task.md').existsSync()) {
      return current;
    }
    final parent = current.parent;
    if (parent.path == current.path) break;
    current = parent;
  }
  return root;
}

String _resolveFlutter(String? explicit) {
  String? path;
  if (explicit != null && explicit.isNotEmpty) {
    final file = File(explicit);
    if (file.existsSync()) return file.absolute.path;
    final dir = Directory(explicit);
    if (dir.existsSync()) {
      path = _flutterInDir(dir.absolute.path);
      if (path != null) return path;
    }
    final bin = Directory('${dir.path}${Platform.pathSeparator}bin');
    if (bin.existsSync()) {
      path = _flutterInDir(bin.path);
      if (path != null) return path;
    }
    return explicit;
  }

  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null && flutterRoot.isNotEmpty) {
    path = _flutterInDir('${flutterRoot}${Platform.pathSeparator}bin');
    if (path != null) return path;
  }
  final envPath = Platform.environment['PATH'] ?? '';
  final separator = Platform.isWindows ? ';' : ':';
  for (final directory in envPath.split(separator)) {
    if (directory.isEmpty) continue;
    path = _flutterInDir(directory);
    if (path != null) return path;
  }
  return Platform.isWindows ? 'flutter.bat' : 'flutter';
}

String? _flutterInDir(String directory) {
  final names = Platform.isWindows
      ? const ['flutter.bat', 'flutter.exe', 'flutter']
      : const ['flutter'];
  for (final name in names) {
    final candidate = File('$directory${Platform.pathSeparator}$name');
    if (candidate.existsSync()) return candidate.path;
  }
  return null;
}

const String _usage = '''
B5-FEATURE-FLUTTER-10234 independent verifier

Usage:
  dart verifier/run.dart [--flutter <path>] [--report <json>] [--only <name>] [--keep-work]

Candidates:
  starter, reference, alt, negative-incomplete, negative-hardcoded

The runner creates scratch projects, runs flutter pub get, then runs the hidden
suite in verifier/tests using the Flutter JSON reporter. Matrix expectations:
  starter, negative-incomplete, negative-hardcoded -> FAIL
  reference, alt                                  -> PASS
''';
