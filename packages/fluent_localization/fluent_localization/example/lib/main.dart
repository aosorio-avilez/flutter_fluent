import 'package:fluent_localization/fluent_localization.dart';
import 'package:fluent_localization_example/localization_keys.g.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Fluent.build([const LocalizationModule(initialLocale: Locale('en'))]);
  runApp(MainApp(localizationApi: Fluent.get()));
}

class MainApp extends StatefulWidget {
  const MainApp({super.key, required this.localizationApi});

  final LocalizationApi localizationApi;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  int _count = 1;

  @override
  Widget build(BuildContext context) {
    const locales = [Locale('en'), Locale('es')];

    return ValueListenableBuilder<Locale?>(
      valueListenable: widget.localizationApi.localeListenable,
      builder: (context, activeLocale, _) {
        final localizationDelegates = widget.localizationApi.getDelegates(
          locales,
          defaultLocale: activeLocale ?? const Locale('en'),
          fallbackLocale: const Locale('en'),
        );

        return MaterialApp(
          locale: activeLocale ?? const Locale('en'),
          localizationsDelegates: localizationDelegates,
          supportedLocales: locales,
          home: Scaffold(
            appBar: AppBar(
              title: Builder(builder: (context) => Text(context.loc.homeTitle)),
              actions: [
                TextButton(
                  onPressed: () {
                    final next = activeLocale?.languageCode == 'es'
                        ? const Locale('en')
                        : const Locale('es');
                    widget.localizationApi.setLocale(next);
                  },
                  child: Text(activeLocale?.languageCode == 'es' ? 'EN' : 'ES'),
                ),
              ],
            ),
            body: Builder(
              builder: (context) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(context.loc.welcome),
                        const SizedBox(height: 12),
                        Text(context.loc.hello(name: 'Developer')),
                        const SizedBox(height: 12),
                        Text(
                          context.loc.items(count: _count),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FilledButton.tonal(
                              onPressed: () {
                                setState(() {
                                  if (_count > 0) _count--;
                                });
                              },
                              child: const Text('-'),
                            ),
                            const SizedBox(width: 12),
                            FilledButton.tonal(
                              onPressed: () => setState(() => _count++),
                              child: const Text('+'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          context.loc.fallbackOnly,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'WithoutContext: '
                          '${widget.localizationApi.translateWithoutContext('home.description')}',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
