import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/app_config.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/kos_repository.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/kos_provider.dart';
import 'presentation/screens/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    // ignore: deprecated_member_use_from_same_package, deprecated_member_use
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      // ignore: deprecated_member_use
      anonKey: AppConfig.supabaseAnonKey,
    );
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final SupabaseClient? supabaseClient;

  const MyApp({super.key, this.supabaseClient});

  @override
  Widget build(BuildContext context) {
    final client = supabaseClient ?? Supabase.instance.client;

    return MultiProvider(
      providers: [
        Provider<AuthRepository>(
          create: (_) => AuthRepository(client: client),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (context) => AuthProvider(
            repository: context.read<AuthRepository>(),
          ),
        ),
        Provider<KosRepository>(
          create: (_) => KosRepository(client: client),
        ),
        ChangeNotifierProvider<KosProvider>(
          create: (context) => KosProvider(
            repository: context.read<KosRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'KosFinder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
