import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/auth_provider.dart';
import 'providers/pointage_provider.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/admin/admin_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialiser les données de locale pour DateFormat
  await initializeDateFormatting('fr_FR', null);
  
  // Capturer les erreurs Flutter non gérées
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
  };
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PointageProvider()),
      ],
      child: MaterialApp(
        title: 'WorkTimeTrack',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const HomeScreen(),
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoadingData = false;

  @override
  void initState() {
    super.initState();
    // Charger l'utilisateur de manière asynchrone sans bloquer l'UI
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserAsync();
    });
  }

  Future<void> _loadUserAsync() async {
    if (!mounted) return;
    await context.read<AuthProvider>().loadUser();
    
    // Si l'utilisateur est authentifié, charger ses données
    if (mounted && context.read<AuthProvider>().isAuthenticated) {
      final user = context.read<AuthProvider>().user;
      if (user != null && user.role != 'admin') {
        setState(() => _isLoadingData = true);
        final pointageProvider = context.read<PointageProvider>();
        await Future.wait([
          pointageProvider.loadTodayPointages(),
          pointageProvider.loadSites(),
          pointageProvider.loadHistorique(),
        ]);
        if (mounted) {
          setState(() => _isLoadingData = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isLoading || _isLoadingData) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Chargement...',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        }

        if (authProvider.isAuthenticated) {
          final user = authProvider.user;
          
          // Si c'est un admin, utiliser l'interface admin
          if (user?.role == 'admin') {
            return const AdminHomeScreen();
          }
          
          // Pour les autres (manager/employee), utiliser HomeScreen
          // Les données sont déjà chargées dans _loadUserAsync
          return const HomeScreen();
        }

        return const LoginScreen();
      },
    );
  }
}
