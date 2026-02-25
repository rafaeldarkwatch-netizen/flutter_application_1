import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';

import 'state/pos_state.dart';
import 'screens/login.dart';
import 'screens/pos.dart';
import 'screens/main_admin.dart';
import 'services/logger_service.dart';
import 'services/update_service.dart';

const String supabaseUrl = 'https://intfunegsvelhybcbwxc.supabase.co';
const String supabaseAnonKey = 'sb_publishable_bx1Ik3-vca4sqRvM3qRZrA_pitWUFpF';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar o serviço de logging
  await LoggerService.initialize();
  await LoggerService.logInfo('Aplicativo iniciado', context: 'Main');
  
  final supabase = await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );
  
  await LoggerService.logSuccess('Supabase inicializado com sucesso', context: 'Main');
  
  // Verificar atualizações (não bloqueia o app se falhar)
  bool hasUpdate = false;
  try {
    hasUpdate = await UpdateService.checkForUpdate();
    if (hasUpdate) {
      await LoggerService.logInfo('Atualização disponível!', context: 'Main');
    }
  } catch (e) {
    await LoggerService.logWarning('Não foi possível verificar atualizações: $e', context: 'Main');
  }
  
  runApp(MyApp(supabase: supabase, hasUpdate: hasUpdate));
}

class MyApp extends StatelessWidget {
  final Supabase supabase;
  final bool hasUpdate;

  const MyApp({super.key, required this.supabase, required this.hasUpdate});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PosState(supabase.client),
        ),
      ],
      child: MaterialApp(
        title: 'PDV (Supabase)',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          primaryColor: Colors.white,
          scaffoldBackgroundColor: Colors.black,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            elevation: 2,
          ),
          cardTheme: CardThemeData(
            color: Colors.grey[800],
            shadowColor: Colors.black54,
            elevation: 4,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 4,
            ),
          ),
          textTheme: const TextTheme(
            bodyLarge: TextStyle(color: Colors.white),
            bodyMedium: TextStyle(color: Colors.white),
            bodySmall: TextStyle(color: Colors.white),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.grey[800],
            border: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.white54),
            ),
            hintStyle: TextStyle(color: Colors.white60),
            labelStyle: TextStyle(color: Colors.white70),
          ),
        ),
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    // Verificar atualizações após o login
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowUpdate();
    });
  }

  Future<void> _checkAndShowUpdate() async {
    try {
      final hasUpdate = await UpdateService.checkForUpdate();
      if (hasUpdate && mounted) {
        await UpdateService.showUpdateDialog(context);
      }
    } catch (e) {
      // Silently fail - não atrapalha o uso do app
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;
        if (session == null) {
          return const LoginScreen();
        }
        return const ShellScreen();
      },
    );
  }
}

class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PosState>(
      builder: (context, state, child) {
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              title: const Text(
                'HC Hamburgueria',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              bottom: const TabBar(
                indicatorColor: Colors.white,
                labelColor: Colors.white70,
                unselectedLabelColor: Colors.white38,
                tabs: [
                  Tab(
                    icon: Icon(Icons.point_of_sale),
                    text: 'PDV',
                  ),
                  Tab(
                    icon: Icon(Icons.admin_panel_settings),
                    text: 'Admin',
                  ),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                const PosScreen(),
                const MainAdminScreen(),
              ],
            ),
          ),
        );
      },
    );
  }
}
