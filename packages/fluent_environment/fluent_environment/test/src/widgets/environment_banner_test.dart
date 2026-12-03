import 'package:fluent_environment/fluent_environment.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks/environment_api_mock.dart';

class MockEnvironment extends Mock implements Environment {}

class BuildContextFake extends Fake implements BuildContext {}

void main() {
  setUpAll(() {
    registerFallbackValue(BuildContextFake());
  });

  late MockEnvironment mockEnv;
  late EnvironmentApiMock mockEnvApi;

  setUp(() {
    mockEnv = MockEnvironment();
    mockEnvApi = EnvironmentApiMock();

    when(() => mockEnvApi.environmentNotifier).thenReturn(
      ValueNotifier(mockEnv),
    );
    Fluent.mock<EnvironmentApi>(mockEnvApi);
  });

  tearDown(() async {
    await Fluent.reset();
  });

  testWidgets('should display banner when environment is NOT prod', (
    tester,
  ) async {
    // Arrange
    when(() => mockEnv.type).thenReturn(EnvironmentType.dev);
    when(() => mockEnv.name).thenReturn('DEV');
    when(() => mockEnv.color).thenReturn(Colors.red);

    // Act
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: EnvironmentBanner(
            environment: mockEnv,
            child: const Text('Content'),
          ),
        ),
      ),
    );

    // Assert
    final bannerFinder = find.byType(Banner);
    expect(bannerFinder, findsOneWidget);

    final bannerWidget = tester.widget<Banner>(bannerFinder);
    expect(bannerWidget.message, 'DEV');
    expect(bannerWidget.color, Colors.red);
    expect(bannerWidget.location, BannerLocation.bottomEnd);

    // Check Semantics
    final semanticsFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label == 'Environment: DEV' &&
          widget.properties.hintOverrides?.onLongPressHint == null,
    );
    expect(semanticsFinder, findsOneWidget);
  });

  testWidgets('should respect custom banner location', (tester) async {
    // Arrange
    when(() => mockEnv.type).thenReturn(EnvironmentType.stg);
    when(() => mockEnv.name).thenReturn('STG');
    when(() => mockEnv.color).thenReturn(Colors.orange);

    // Act
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: EnvironmentBanner(
            environment: mockEnv,
            location: BannerLocation.topStart,
            child: const Text('Content'),
          ),
        ),
      ),
    );

    // Assert
    final bannerFinder = find.byType(Banner);
    expect(bannerFinder, findsOneWidget);

    final bannerWidget = tester.widget<Banner>(bannerFinder);
    expect(bannerWidget.location, BannerLocation.topStart);
  });

  testWidgets('should display banner when environment IS prod in debug mode', (
    tester,
  ) async {
    // Arrange
    when(() => mockEnv.type).thenReturn(EnvironmentType.prod);
    when(() => mockEnv.name).thenReturn('PROD');
    when(() => mockEnv.color).thenReturn(Colors.black);

    // Act
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: EnvironmentBanner(
            environment: mockEnv,
            child: const Text('Content'),
          ),
        ),
      ),
    );

    // Assert
    expect(find.byType(Banner), findsOneWidget);
    expect(find.text('Content'), findsOneWidget);
  });

  testWidgets(
    'should call showInspector on long press when enableInspector is true',
    (
      tester,
    ) async {
      // Arrange
      when(() => mockEnv.type).thenReturn(EnvironmentType.dev);
      when(() => mockEnv.name).thenReturn('DEV');
      when(() => mockEnv.color).thenReturn(Colors.red);
      when(() => mockEnvApi.environment).thenReturn(mockEnv);
      when(() => mockEnvApi.showInspector(any())).thenAnswer((_) async {});

      // Act
      await tester.pumpWidget(
        const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: EnvironmentBanner(
              enableInspector: true,
              child: Text('Content'),
            ),
          ),
        ),
      );

      await tester.longPress(find.byType(Banner));

      // Assert
      verify(() => mockEnvApi.showInspector(any())).called(1);

      // Check Semantics
      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.hintOverrides?.onLongPressHint ==
                'Long press to open environment inspector',
      );
      expect(semanticsFinder, findsOneWidget);
    },
  );

  testWidgets('should apply custom text style', (tester) async {
    // Arrange
    const textStyle = TextStyle(fontSize: 20, color: Colors.blue);
    when(() => mockEnv.type).thenReturn(EnvironmentType.dev);
    when(() => mockEnv.name).thenReturn('DEV');
    when(() => mockEnv.color).thenReturn(Colors.red);

    // Act
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: EnvironmentBanner(
            environment: mockEnv,
            textStyle: textStyle,
            child: const Text('Content'),
          ),
        ),
      ),
    );

    // Assert
    final bannerWidget = tester.widget<Banner>(find.byType(Banner));
    expect(bannerWidget.textStyle, textStyle);
  });

  testWidgets('should NOT override child directionality', (tester) async {
    // Arrange
    when(() => mockEnv.type).thenReturn(EnvironmentType.dev);
    when(() => mockEnv.name).thenReturn('DEV');
    when(() => mockEnv.color).thenReturn(Colors.red);

    TextDirection? capturedDirection;

    // Act
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: EnvironmentBanner(
              environment: mockEnv,
              child: Builder(
                builder: (context) {
                  capturedDirection = Directionality.of(context);
                  return const Text('Content');
                },
              ),
            ),
          ),
        ),
      ),
    );

    // Assert
    expect(capturedDirection, TextDirection.rtl);
  });

  testWidgets('should respect ambient directionality', (tester) async {
    // Arrange
    when(() => mockEnv.type).thenReturn(EnvironmentType.dev);
    when(() => mockEnv.name).thenReturn('DEV');
    when(() => mockEnv.color).thenReturn(Colors.red);

    // Act
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: EnvironmentBanner(
              environment: mockEnv,
              child: const Text('Content'),
            ),
          ),
        ),
      ),
    );

    // Assert
    final bannerWidget = tester.widget<Banner>(find.byType(Banner));
    expect(bannerWidget.textDirection, TextDirection.rtl);
    expect(bannerWidget.layoutDirection, TextDirection.rtl);
  });

  testWidgets('should update when environment changes', (tester) async {
    // Arrange
    final notifier = ValueNotifier<Environment>(mockEnv);
    when(() => mockEnvApi.environmentNotifier).thenReturn(notifier);
    when(() => mockEnv.type).thenReturn(EnvironmentType.dev);
    when(() => mockEnv.name).thenReturn('DEV');
    when(() => mockEnv.color).thenReturn(Colors.red);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: EnvironmentBanner(
            child: Text('Content'),
          ),
        ),
      ),
    );

    expect(tester.widget<Banner>(find.byType(Banner)).message, 'DEV');

    // Act
    final mockEnv2 = MockEnvironment();
    when(() => mockEnv2.type).thenReturn(EnvironmentType.stg);
    when(() => mockEnv2.name).thenReturn('STG');
    when(() => mockEnv2.color).thenReturn(Colors.orange);

    notifier.value = mockEnv2;
    await tester.pump();

    // Assert
    expect(tester.widget<Banner>(find.byType(Banner)).message, 'STG');
    final bannerWidget = tester.widget<Banner>(find.byType(Banner));
    expect(bannerWidget.color, Colors.orange);
  });

  testWidgets(
    'should trigger medium haptic feedback on long press',
    (tester) async {
      // Arrange
      final log = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (methodCall) async {
          log.add(methodCall);
          return null;
        },
      );

      when(() => mockEnv.type).thenReturn(EnvironmentType.dev);
      when(() => mockEnv.name).thenReturn('DEV');
      when(() => mockEnv.color).thenReturn(Colors.red);
      when(() => mockEnvApi.environment).thenReturn(mockEnv);
      when(() => mockEnvApi.showInspector(any())).thenAnswer((_) async {});

      // Act
      await tester.pumpWidget(
        const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: EnvironmentBanner(
              enableInspector: true,
              child: Text('Content'),
            ),
          ),
        ),
      );

      await tester.longPress(find.byType(Banner));
      await tester.pump();

      // Assert
      final hapticCall = log.firstWhere(
        (call) => call.method == 'HapticFeedback.vibrate',
      );
      expect(hapticCall.arguments, 'HapticFeedbackType.mediumImpact');
    },
  );

  testWidgets(
    'should render explicit environment even without EnvironmentApi registered',
    (tester) async {
      await Fluent.reset();
      when(() => mockEnv.type).thenReturn(EnvironmentType.dev);
      when(() => mockEnv.name).thenReturn('LOCAL');
      when(() => mockEnv.color).thenReturn(Colors.green);

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: EnvironmentBanner(
              environment: mockEnv,
              child: const Text('Standalone'),
            ),
          ),
        ),
      );

      expect(find.byType(Banner), findsOneWidget);
      expect(find.text('Standalone'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(EnvironmentBanner),
          matching: find.byType(Stack),
        ),
        findsNothing,
      );
    },
  );

  testWidgets('should use AlignmentDirectional for inspector overlay', (
    tester,
  ) async {
    when(() => mockEnv.type).thenReturn(EnvironmentType.dev);
    when(() => mockEnv.name).thenReturn('DEV');
    when(() => mockEnv.color).thenReturn(Colors.red);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: EnvironmentBanner(
              environment: mockEnv,
              enableInspector: true,
              location: BannerLocation.topStart,
              child: const Text('RTL'),
            ),
          ),
        ),
      ),
    );

    final align = tester.widget<Align>(find.byType(Align));
    expect(align.alignment, AlignmentDirectional.topStart);
  });
}
