import 'dart:io';

import 'package:bloc_buddy_generator/bloc_buddy_generator.dart';
import 'package:test/test.dart';

void main() {
  group('BlocBuddyGenerator', () {
    late Directory tempDirectory;

    setUp(() async {
      tempDirectory = await Directory.systemTemp.createTemp('bloc_buddy_test_');
    });

    tearDown(() async {
      if (await tempDirectory.exists()) {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('generates bloc, event and state files', () async {
      final result = await const BlocBuddyGenerator().generate(
        featureName: 'Login',
        outputDirectory: tempDirectory,
      );

      expect(result.created, hasLength(3));
      expect(
        await File('${tempDirectory.path}/login_bloc.dart').exists(),
        isTrue,
      );
      expect(
        await File('${tempDirectory.path}/login_event.dart').exists(),
        isTrue,
      );
      expect(
        await File('${tempDirectory.path}/login_state.dart').exists(),
        isTrue,
      );
    });

    test('does not overwrite existing files by default', () async {
      final blocFile = File('${tempDirectory.path}/profile_bloc.dart');
      await tempDirectory.create(recursive: true);
      await blocFile.writeAsString('// keep me');

      final result = await const BlocBuddyGenerator().generate(
        featureName: 'Profile',
        outputDirectory: tempDirectory,
      );

      expect(result.skipped.map((file) => file.path), contains(blocFile.path));
      expect(await blocFile.readAsString(), '// keep me');
    });

    test('rejects an empty feature name', () async {
      expect(
        () => const BlocBuddyGenerator().generate(
          featureName: '---',
          outputDirectory: tempDirectory,
        ),
        throwsArgumentError,
      );
    });
  });
}
