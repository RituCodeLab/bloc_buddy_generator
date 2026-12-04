# Bloc Buddy Generator

A lightweight Dart CLI tool that generates a BLoC, event, and state files for a Flutter feature. It works with the existing [`bloc`](https://pub.dev/packages/bloc) package and does not replace `flutter_bloc`.

## Features

- Generate a BLoC, event, and state files from one command.
- Includes initial, loading, success, and failure states.
- Includes example submitted and reset events.
- Avoids overwriting existing files unless explicitly requested.
- Works with Dart 3.3 or later.

## Installation

Activate globally:

```bash
dart pub global activate bloc_buddy_generator
```

Or run from a Flutter/Dart project:

```bash
dart pub add dev:bloc_buddy_generator
dart run bloc_buddy_generator:bloc_buddy --name login
```

Your Flutter app should already depend on `bloc` or `flutter_bloc`, because the generated BLoC imports `package:bloc/bloc.dart`.

## Usage

Generate a Login feature:

```bash
dart run bloc_buddy_generator:bloc_buddy --name login
```

By default, files are generated in `lib/features`:

```text
lib/features/
  login_event.dart
  login_state.dart
  login_bloc.dart
```

Choose a feature-specific output directory:

```bash
dart run bloc_buddy_generator:bloc_buddy --name login --output lib/features/login/bloc
```

Overwrite generated files:

```bash
dart run bloc_buddy_generator:bloc_buddy --name login --output lib/features/login/bloc --overwrite
```

Show help:

```bash
dart run bloc_buddy_generator:bloc_buddy --help
```

## Generated structure

```text
login_event.dart
login_state.dart
login_bloc.dart
```

The generated BLoC handles `LoginSubmitted` and `LoginReset`. Add your repository calls and feature-specific data to the TODO section. The generated success and failure states are intentionally minimal starting points; customize them for your application.

## Programmatic API

You can also use the generator from Dart code:

```dart
import 'dart:io';

import 'package:bloc_buddy_generator/bloc_buddy_generator.dart';

Future<void> main() async {
  final result = await const BlocBuddyGenerator().generate(
    featureName: 'Login',
    outputDirectory: Directory('lib/features/login/bloc'),
  );

  print('Created: ${result.created.length}');
  print('Skipped: ${result.skipped.length}');
}
```

## Development

```bash
dart pub get
dart format .
dart analyze
dart test
```

## Publishing to pub.dev

1. Replace the placeholder GitHub URLs in `pubspec.yaml`.
2. Review the package name on pub.dev and choose an available name if needed.
3. Run `dart pub get`, `dart format .`, `dart analyze`, and `dart test`.
4. Run `dart pub publish --dry-run`.
5. If the dry run is clean, publish with `dart pub publish`.

Review generated code and test it in a sample Flutter app before publishing a stable release.

## License

MIT. See [LICENSE](LICENSE).
