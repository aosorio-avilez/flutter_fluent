import 'package:fluent_sdk/fluent_sdk.dart';
import 'package:fluient_sdk_example/feature/home/home_api.dart';
import 'package:fluient_sdk_example/feature/home/home_module.dart';
import 'package:material_ui/material_ui.dart';

class SessionApi {
  const SessionApi(this.userId);
  final String userId;
}

class SessionModule extends FluentModule {
  @override
  List<Type> get dependencies => const [HomeModule];

  @override
  void onCreate(Registry registry) {
    registry.registerLazySingleton<SessionApi>(
      (_) => const SessionApi('user_123'),
    );
  }
}

void main() async {
  await Fluent.build([HomeModule()]);

  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  Future<void> _toggleSession() async {
    if (Fluent.currentScopeName == null) {
      await Fluent.pushScope('auth_session', modules: [SessionModule()]);
    } else {
      await Fluent.popScope();
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final homePage = Fluent.get<HomeApi>().getHomePage();
    final session = Fluent.maybeGet<SessionApi>();

    return MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            Expanded(child: homePage),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                session == null
                    ? 'Guest mode (no active scope)'
                    : 'Signed in as ${session.userId} '
                          '(scope: ${Fluent.currentScopeName})',
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _toggleSession,
          label: Text(session == null ? 'Push Scope' : 'Pop Scope'),
          icon: Icon(session == null ? Icons.login : Icons.logout),
        ),
      ),
    );
  }
}
