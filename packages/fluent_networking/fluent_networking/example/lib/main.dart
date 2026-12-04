import 'package:fluent_networking/fluent_networking.dart';
import 'package:fluent_networking_example/app_config.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Fluent.build([NetworkingModule(config: ApiConfig())]);

  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _PokemonSummary {
  const _PokemonSummary({required this.name, required this.url});

  final String name;
  final String url;
}

class _MainAppState extends State<MainApp> {
  late Future<ResponseResult<List<_PokemonSummary>>> _future;
  CancelToken? _cancelToken;
  bool _useCache = true;

  @override
  void initState() {
    super.initState();
    _fetchPokemon();
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    super.dispose();
  }

  void _fetchPokemon() {
    _cancelToken?.cancel();
    _cancelToken = CancelToken();
    final networkingApi = Fluent.get<NetworkingApi>();

    setState(() {
      _future = networkingApi.get<List<_PokemonSummary>>(
        '/pokemon',
        queryParameters: const {'limit': 20},
        cancelToken: _cancelToken,
        decoder: (data) {
          final map = data as Map<String, dynamic>;
          final results = map['results'] as List<dynamic>? ?? const [];
          return results
              .cast<Map<String, dynamic>>()
              .map(
                (item) => _PokemonSummary(
                  name: item['name']?.toString() ?? 'Unknown',
                  url: item['url']?.toString() ?? '',
                ),
              )
              .toList();
        },
        cacheConfig: _useCache
            ? const CacheConfig(duration: Duration(minutes: 1))
            : const CacheConfig(forceRefresh: true),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Fluent Networking Demo"),
          elevation: 2,
          actions: [
            Row(
              children: [
                const Text("Use Cache"),
                Switch(
                  value: _useCache,
                  onChanged: (value) {
                    setState(() {
                      _useCache = value;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
        body: FutureBuilder<ResponseResult<List<_PokemonSummary>>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData) {
              return const Center(child: Text('No data received'));
            }

            final result = snapshot.data!;

            return result.when(
              success: (items) =>
                  _PokemonList(items: items, onRefresh: _fetchPokemon),
              failure: (httpError) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Error ${httpError.code ?? httpError.type.name}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(httpError.message),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _fetchPokemon,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _fetchPokemon,
          child: const Icon(Icons.refresh),
        ),
      ),
    );
  }
}

class _PokemonList extends StatelessWidget {
  const _PokemonList({required this.items, required this.onRefresh});

  final List<_PokemonSummary> items;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text('No Pokemons found'));
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final pokemon = items[index];
          return ListTile(
            leading: CircleAvatar(child: Text(pokemon.name[0].toUpperCase())),
            title: Text(
              pokemon.name.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(pokemon.url),
            trailing: const Icon(Icons.chevron_right),
          );
        },
      ),
    );
  }
}
