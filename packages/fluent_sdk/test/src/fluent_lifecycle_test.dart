import 'package:fluent_sdk/fluent_sdk.dart';
import 'package:test/test.dart';

class TestModule extends FluentModule {
  TestModule(this.name, this.log);
  final List<String> log;
  final String name;

  @override
  Future<void> onCreate(Registry registry) async {
    log.add('$name:build');
  }

  @override
  Future<void> onStart() async {
    log.add('$name:onStart');
  }

  @override
  Future<void> onStop() async {
    log.add('$name:onStop');
  }
}

class FailingCreateModule extends FluentModule {
  @override
  void onCreate(Registry registry) {
    throw StateError('create failed');
  }
}

class FailingStopModule extends FluentModule {
  FailingStopModule(this.name, this.log);
  final List<String> log;
  final String name;

  @override
  void onCreate(Registry registry) {
    registry.registerSingleton<String>((_) => name, instanceName: name);
  }

  @override
  void onStop() {
    log.add('$name:onStop_attempt');
    throw StateError('$name stop failed');
  }
}

void main() {
  tearDown(Fluent.reset);

  test('verify lifecycle order', () async {
    final log = <String>[];
    final moduleA = TestModule('ModuleA', log);
    final moduleB = TestModule('ModuleB', log);

    await Fluent.build([moduleA, moduleB]);

    expect(log, [
      'ModuleA:build',
      'ModuleB:build',
      'ModuleA:onStart',
      'ModuleB:onStart',
    ]);

    await Fluent.reset();

    expect(log, [
      'ModuleA:build',
      'ModuleB:build',
      'ModuleA:onStart',
      'ModuleB:onStart',
      'ModuleB:onStop', // LIFO
      'ModuleA:onStop',
    ]);
  });

  test(
    'verify partial build failure only stops initialized modules on reset',
    () async {
      final log = <String>[];
      final moduleA = TestModule('ModuleA', log);
      final failing = FailingCreateModule();
      final moduleC = TestModule('ModuleC', log);

      await expectLater(
        () => Fluent.build([moduleA, failing, moduleC]),
        throwsStateError,
      );

      await Fluent.reset();

      expect(log, [
        'ModuleA:build',
        'ModuleA:onStop',
      ]);
    },
  );

  test(
    'verify reset runs all onStop and clears container even if one fails',
    () async {
      final log = <String>[];
      final moduleA = TestModule('ModuleA', log);
      final failingStop = FailingStopModule('ModuleB', log);

      await Fluent.build([moduleA, failingStop]);

      await expectLater(Fluent.reset, throwsStateError);

      expect(log, [
        'ModuleA:build',
        'ModuleA:onStart',
        'ModuleB:onStop_attempt',
        'ModuleA:onStop',
      ]);
      expect(
        () => Fluent.get<String>(instanceName: 'ModuleB'),
        throwsStateError,
      );
    },
  );
}
