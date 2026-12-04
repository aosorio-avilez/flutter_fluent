import 'package:fluent_navigation/fluent_navigation.dart';
import 'package:fluent_navigation_example/example_module.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
  await Fluent.build([
    NavigationModule(
      initialLocation: '/a',
      debugLogDiagnostics: true,
      errorBuilder: (context, state) =>
          Scaffold(body: Center(child: Text('Not found: ${state.uri}'))),
    ),
    ExampleModule(),
  ]);

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = Fluent.get<NavigationApi>().router;

    return MaterialApp.router(
      title: "Fluent Navigation Demo",
      routerConfig: router,
    );
  }
}
