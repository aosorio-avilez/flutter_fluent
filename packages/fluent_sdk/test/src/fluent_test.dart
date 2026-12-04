import 'package:fluent_sdk/fluent_sdk.dart';
import 'package:get_it/get_it.dart'; // Necesario para verificaciones de bajo nivel
import 'package:test/test.dart';

import 'mocks/test_class.dart';
import 'mocks/test_class_2.dart';
import 'mocks/test_module.dart';

class ModuleA extends FluentModule {
  @override
  Future<void> onCreate(Registry registry) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    registry.registerSingleton<String>((_) => 'ModuleA Ready');
  }
}

class ModuleB extends FluentModule {
  @override
  void onCreate(Registry registry) {
    if (!registry.isRegistered<String>()) {
      throw Exception('Race Condition Detected: ModuleA not ready!');
    }
    registry.registerSingleton<int>((_) => 1);
  }
}

class DependentModule extends FluentModule {
  @override
  List<Type> get dependencies => const [ModuleA];

  @override
  void onCreate(Registry registry) {
    registry.registerSingleton<double>((_) => 2.5);
  }
}

class ScopedSessionModule extends FluentModule {
  new(this.log);

  final List<String> log;

  @override
  List<Type> get dependencies => const [ModuleA];

  @override
  void onCreate(Registry registry) {
    log.add('session:onCreate');
    registry.registerSingleton<int>((_) => 99, instanceName: 'scoped');
  }

  @override
  void onStart() {
    log.add('session:onStart');
  }

  @override
  void onStop() {
    log.add('session:onStop');
  }
}

class FailingScopeModule extends FluentModule {
  @override
  void onCreate(Registry registry) {
    throw StateError('scope create failed');
  }
}

void main() {
  tearDown(Fluent.reset);

  group('Fluent Orchestrator Tests', () {
    test('verify build modules registers dependencies', () async {
      await Fluent.build([TestModule()]);
      expect(Fluent.get<TestClass>(), isA<TestClass>());
    });

    test('verify build executes modules sequentially (A -> B)', () async {
      await Fluent.build([ModuleA(), ModuleB()]);

      expect(Fluent.get<String>(), 'ModuleA Ready');
      expect(Fluent.get<int>(), 1);
    });

    test('verify get returns specific instance registered via GetIt', () async {
      GetIt.instance.registerLazySingleton(TestClass.new);
      expect(Fluent.get<TestClass>(), isA<TestClass>());
    });

    test('verify mock overrides existing registration safely', () {
      // Arrange
      GetIt.instance.registerLazySingleton<TestClass>(TestClass.new);

      // Act
      Fluent.mock<TestClass>(TestClass2());

      // Assert
      expect(Fluent.get<TestClass>(), isA<TestClass2>());
    });

    test('verify mock locks container after registration (Safety Check)', () {
      GetIt.instance.registerLazySingleton<TestClass>(TestClass.new);

      Fluent.mock<TestClass>(TestClass2());

      expect(
        () => GetIt.instance.registerLazySingleton(TestClass.new),
        throwsA(isA<ArgumentError>()),
        reason:
            'Container should be locked (allowReassignment=false) after mock',
      );
    });

    test('verify reset clears all instances', () async {
      Fluent.mock<TestClass>(TestClass2());
      expect(Fluent.get<TestClass>(), isA<TestClass>());

      await Fluent.reset();

      expect(() => Fluent.get<TestClass>(), throwsA(isA<StateError>()));
    });

    test('verify get and mock support instanceName', () {
      Fluent.mock<String>('primary');
      Fluent.mock<String>('secondary', instanceName: 'alt');

      expect(Fluent.get<String>(), 'primary');
      expect(Fluent.get<String>(instanceName: 'alt'), 'secondary');
    });

    test('verify mock preserves previous allowReassignment state', () {
      GetIt.instance.allowReassignment = true;
      addTearDown(() => GetIt.instance.allowReassignment = false);

      Fluent.mock<TestClass>(TestClass2());

      expect(GetIt.instance.allowReassignment, isTrue);
    });

    test('verify maybeGet and isRegistered return safe results', () {
      expect(Fluent.isRegistered<String>(), isFalse);
      expect(Fluent.maybeGet<String>(), isNull);

      Fluent.mock<String>('hello', instanceName: 'greeting');

      expect(Fluent.isRegistered<String>(), isFalse);
      expect(Fluent.isRegistered<String>(instanceName: 'greeting'), isTrue);
      expect(Fluent.maybeGet<String>(instanceName: 'greeting'), 'hello');
    });

    test(
      'verify build validates FluentModule.dependencies and throws exception',
      () async {
        await expectLater(
          () => Fluent.build([DependentModule()]),
          throwsA(
            isA<MissingModuleDependencyException>()
                .having((e) => e.moduleType, 'moduleType', DependentModule)
                .having(
                  (e) => e.missingDependencies,
                  'missingDependencies',
                  const [ModuleA],
                )
                .having(
                  (e) => e.toString(),
                  'toString',
                  contains('DependentModule requires [ModuleA]'),
                ),
          ),
        );

        await Fluent.build([ModuleA(), DependentModule()]);
        expect(Fluent.get<double>(), 2.5);
      },
    );

    test(
      'verify pushScope and popScope manage lifecycle and isolation',
      () async {
        final log = <String>[];
        await Fluent.build([ModuleA()]);
        expect(Fluent.currentScopeName, isNull);

        await Fluent.pushScope('auth', modules: [ScopedSessionModule(log)]);
        expect(Fluent.currentScopeName, 'auth');
        expect(Fluent.get<int>(instanceName: 'scoped'), 99);
        expect(log, ['session:onCreate', 'session:onStart']);

        await Fluent.popScope();
        expect(Fluent.currentScopeName, isNull);
        expect(Fluent.isRegistered<int>(instanceName: 'scoped'), isFalse);
        expect(Fluent.get<String>(), 'ModuleA Ready');
        expect(log, ['session:onCreate', 'session:onStart', 'session:onStop']);

        // Popping when no scope is active is a safe no-op
        await Fluent.popScope();
      },
    );

    test(
      'verify pushScope rolls back scope if module onCreate fails',
      () async {
        await Fluent.build([ModuleA()]);

        await expectLater(
          () => Fluent.pushScope('broken', modules: [FailingScopeModule()]),
          throwsStateError,
        );

        expect(Fluent.currentScopeName, isNull);
        expect(Fluent.get<String>(), 'ModuleA Ready');
      },
    );

    test('verify reset pops active scopes before resetting root', () async {
      final log = <String>[];
      await Fluent.build([ModuleA()]);
      await Fluent.pushScope('auth', modules: [ScopedSessionModule(log)]);

      await Fluent.reset();

      expect(Fluent.currentScopeName, isNull);
      expect(log, ['session:onCreate', 'session:onStart', 'session:onStop']);
      expect(Fluent.isRegistered<String>(), isFalse);
    });
  });
}
