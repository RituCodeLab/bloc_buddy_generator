import 'dart:io';

/// Generates a BLoC, event, and state file for a feature.
class BlocBuddyGenerator {
  const BlocBuddyGenerator();

  /// Creates [featureName]_bloc.dart, [featureName]_event.dart and
  /// [featureName]_state.dart in [outputDirectory].
  Future<GenerationResult> generate({
    required String featureName,
    required Directory outputDirectory,
    bool overwrite = false,
  }) async {
    final normalized = _normalize(featureName);
    if (normalized.isEmpty) {
      throw ArgumentError.value(
          featureName, 'featureName', 'Must contain letters or numbers.');
    }

    await outputDirectory.create(recursive: true);

    final files = <String, String>{
      '${normalized}_event.dart': _eventContent(normalized),
      '${normalized}_state.dart': _stateContent(normalized),
      '${normalized}_bloc.dart': _blocContent(normalized),
    };

    final created = <File>[];
    final skipped = <File>[];

    for (final entry in files.entries) {
      final file =
          File('${outputDirectory.path}${Platform.pathSeparator}${entry.key}');
      if (await file.exists() && !overwrite) {
        skipped.add(file);
        continue;
      }
      await file.writeAsString(entry.value);
      created.add(file);
    }

    return GenerationResult(created: created, skipped: skipped);
  }

  String _normalize(String value) {
    final words = value
        .replaceAll(RegExp(r'([a-z0-9])([A-Z])'), r'$1 $2')
        .split(RegExp(r'[^a-zA-Z0-9]+'))
        .where((word) => word.isNotEmpty)
        .toList();
    return words.map((word) => word.toLowerCase()).join('_');
  }

  String _pascal(String snake) => snake
      .split('_')
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join();

  String _eventContent(String name) {
    final feature = _pascal(name);
    return '''/// Events for the $feature feature.
sealed class ${feature}Event {
  const ${feature}Event();
}

/// Dispatched when the user submits the $feature action.
final class ${feature}Submitted extends ${feature}Event {
  const ${feature}Submitted();
}

/// Dispatched when the $feature flow should be reset.
final class ${feature}Reset extends ${feature}Event {
  const ${feature}Reset();
}
''';
  }

  String _stateContent(String name) {
    final feature = _pascal(name);
    return '''/// States emitted by the $feature feature.
sealed class ${feature}State {
  const ${feature}State();
}

/// The initial state before any action has been performed.
final class ${feature}Initial extends ${feature}State {
  const ${feature}Initial();
}

/// Indicates that the feature is processing a request.
final class ${feature}Loading extends ${feature}State {
  const ${feature}Loading();
}

/// Indicates that the feature completed successfully.
final class ${feature}Success extends ${feature}State {
  const ${feature}Success();
}

/// Indicates that the feature failed.
final class ${feature}Failure extends ${feature}State {
  const ${feature}Failure({this.message = 'Something went wrong'});

  final String message;
}
''';
  }

  String _blocContent(String name) {
    final feature = _pascal(name);
    return '''import 'package:bloc/bloc.dart';

import '${name}_event.dart';
import '${name}_state.dart';

/// Handles events and emits states for the $feature feature.
class ${feature}Bloc extends Bloc<${feature}Event, ${feature}State> {
  ${feature}Bloc() : super(const ${feature}Initial()) {
    on<${feature}Submitted>(_onSubmitted);
    on<${feature}Reset>(_onReset);
  }

  Future<void> _onSubmitted(
    ${feature}Submitted event,
    Emitter<${feature}State> emit,
  ) async {
    emit(const ${feature}Loading());

    try {
      // TODO: Add your business logic here.
      // Example: await repository.performAction();

      emit(const ${feature}Success());
    } catch (error) {
      emit(${feature}Failure(message: error.toString()));
    }
  }

  void _onReset(
    ${feature}Reset event,
    Emitter<${feature}State> emit,
  ) {
    emit(const ${feature}Initial());
  }
}
''';
  }
}

/// Summary of files created and skipped by a generation run.
class GenerationResult {
  const GenerationResult({required this.created, required this.skipped});

  final List<File> created;
  final List<File> skipped;

  bool get hasSkippedFiles => skipped.isNotEmpty;
}
