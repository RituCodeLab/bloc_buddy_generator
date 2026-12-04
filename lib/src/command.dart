import 'dart:io';

import 'package:args/args.dart';

import 'generator.dart';

/// Parses CLI arguments and runs the generator.
Future<void> runBlocBuddy(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('name', abbr: 'n', help: 'Feature name, for example Login.')
    ..addOption(
      'output',
      abbr: 'o',
      defaultsTo: 'lib/features',
      help: 'Output directory. Defaults to lib/features.',
    )
    ..addFlag(
      'overwrite',
      defaultsTo: false,
      negatable: false,
      help: 'Overwrite generated files if they already exist.',
    )
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show usage.');

  late ArgResults result;
  try {
    result = parser.parse(arguments);
  } on FormatException catch (error) {
    stderr.writeln('Error: ${error.message}');
    stdout.writeln(parser.usage);
    exitCode = 64;
    return;
  }

  if (result['help'] == true) {
    stdout.writeln('Bloc Buddy Generator');
    stdout.writeln(parser.usage);
    return;
  }

  final name = result['name'] as String?;
  if (name == null || name.trim().isEmpty) {
    stderr.writeln('Missing required option: --name');
    stdout.writeln(parser.usage);
    exitCode = 64;
    return;
  }

  final output = Directory(result['output'] as String);
  try {
    final generation = await const BlocBuddyGenerator().generate(
      featureName: name,
      outputDirectory: output,
      overwrite: result['overwrite'] as bool,
    );

    for (final file in generation.created) {
      stdout.writeln('Created: ${file.path}');
    }
    for (final file in generation.skipped) {
      stdout.writeln('Skipped (already exists): ${file.path}');
    }

    if (generation.created.isEmpty && generation.skipped.isNotEmpty) {
      stdout.writeln(
          'No files created. Use --overwrite to replace existing files.');
    } else {
      stdout.writeln('Done! ${generation.created.length} file(s) created.');
    }
  } on ArgumentError catch (error) {
    stderr.writeln('Invalid feature name: ${error.message}');
    exitCode = 64;
  } on FileSystemException catch (error) {
    stderr.writeln('Could not write generated files: ${error.message}');
    exitCode = 1;
  }
}
