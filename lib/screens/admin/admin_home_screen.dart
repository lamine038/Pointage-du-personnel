import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pointage_provider.dart';
import 'dashboard_admin_screen.dart';
import 'pointages_realtime_screen.dart';
import 'rapports_screen.dart';
import 'parametres_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _currentIndex = 0;

  Widget _getCurrentScreen() {
    switch (_currentIndex) {
      case 0:
        return DashboardAdminScreen(key: ValueKey('dashboard_$_currentIndex'));
      case 1:
        return PointagesRealtimeScreen(key: ValueKey('pointages_$_currentIndex'));
      case 2:
        return RapportsScreen(key: ValueKey('rapports_$_currentIndex'));
      case 3:
        return ParametresScreen(key: ValueKey('parametres_$_currentIndex'));
      default:
        return const Center(
          child: Text(
            'Page non trouvée',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - WorkTimeTrack'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final navigator = Navigator.of(context);
              // Réinitialiser les données du PointageProvider avant le logout
              context.read<PointageProvider>().clear();
              await context.read<AuthProvider>().logout();
              if (mounted) {
                navigator.pushReplacementNamed('/login');
              }
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    user?.name ?? 'Admin',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    user?.email ?? '',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            _buildDrawerItem(
              icon: Icons.dashboard,
              title: 'Dashboard',
              index: 0,
            ),
            _buildDrawerItem(
              icon: Icons.access_time,
              title: 'Pointages',
              index: 1,
            ),
            _buildDrawerItem(
              icon: Icons.assessment,
              title: 'Rapports',
              index: 2,
            ),
            _buildDrawerItem(
              icon: Icons.settings,
              title: 'Paramètres',
              index: 3,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Déconnexion'),
              onTap: () async {
                // Réinitialiser les données du PointageProvider avant le logout
                context.read<PointageProvider>().clear();
                await context.read<AuthProvider>().logout();
                if (mounted) {
                  Navigator.of(context).pushReplacementNamed('/login');
                }
              },
            ),
          ],
        ),
      ),
      body: Builder(
        builder: (context) {
          // S'assurer que le contexte est disponible pour les providers
          return _getCurrentScreen();
        },
      ),
      // Pas de BottomNavigationBar, toutes les pages sont accessibles via le drawer
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: _currentIndex == index,
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
        Navigator.of(context).pop(); // Fermer le drawer
      },
    );
  }
}

