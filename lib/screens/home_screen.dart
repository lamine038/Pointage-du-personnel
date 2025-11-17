import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/pointage_provider.dart';
import 'pointage_screen.dart';
import 'historique_screen.dart';
import 'manager/gestion_screen.dart';
import 'admin/admin_home_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Charger les données de manière asynchrone sans bloquer l'UI
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDataAsync();
    });
  }

  Future<void> _loadDataAsync() async {
    if (!mounted) return;
    final pointageProvider = context.read<PointageProvider>();
    
    // Vérifier si les données sont déjà chargées (éviter le double chargement)
    final hasData = pointageProvider.todayPointages != null && 
                   pointageProvider.sites.isNotEmpty;
    
    // Si les données ne sont pas encore chargées, les charger
    if (!hasData) {
      // Charger en parallèle pour accélérer : pointages du jour, sites, et historique
      await Future.wait([
        pointageProvider.loadTodayPointages(),
        pointageProvider.loadSites(),
        pointageProvider.loadHistorique(), // Charger aussi l'historique au démarrage
      ]);
    } else {
      // Si les données sont déjà là, juste rafraîchir les pointages du jour
      await pointageProvider.loadTodayPointages();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final isManagerOrAdmin = user != null && (user.role == 'manager' || user.role == 'admin');

    return Scaffold(
      appBar: AppBar(
        title: const Text('WorkTimeTrack'),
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
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const DashboardTab(),
          const PointageScreen(),
          const HistoriqueScreen(),
          if (isManagerOrAdmin) const GestionScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          // Limiter l'index au nombre d'onglets disponibles
          final maxIndex = isManagerOrAdmin ? 3 : 2;
          setState(() => _currentIndex = index > maxIndex ? maxIndex : index);
        },
        type: BottomNavigationBarType.fixed,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Accueil',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.access_time),
            label: 'Pointer',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Historique',
          ),
          if (isManagerOrAdmin)
            const BottomNavigationBarItem(
              icon: Icon(Icons.business_center),
              label: 'Gestion',
            ),
        ],
      ),
    );
  }
}

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PointageProvider>(
      builder: (context, pointageProvider, _) {
        final today = pointageProvider.todayPointages;
        final arrivee = today?['arrivee'];
        final depart = today?['depart'];
        final heuresTravaillees = today?['heures_travaillees'];
        final isLate = today?['is_late'] ?? false;

        return RefreshIndicator(
          onRefresh: () async {
            await pointageProvider.loadTodayPointages();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Aujourd\'hui - ${DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(DateTime.now())}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (arrivee != null)
                          _buildInfoRow(
                            'Arrivée',
                            DateFormat('HH:mm').format(DateTime.parse(arrivee['heure'])),
                            isLate ? Colors.red : Colors.green,
                            isLate ? Icons.warning : Icons.check_circle,
                          ),
                        if (arrivee == null)
                          _buildInfoRow(
                            'Arrivée',
                            'Non pointé',
                            Colors.grey,
                            Icons.access_time,
                          ),
                        const SizedBox(height: 8),
                        if (depart != null)
                          _buildInfoRow(
                            'Départ',
                            DateFormat('HH:mm').format(DateTime.parse(depart['heure'])),
                            Colors.blue,
                            Icons.exit_to_app,
                          ),
                        if (depart == null)
                          _buildInfoRow(
                            'Départ',
                            'Non pointé',
                            Colors.grey,
                            Icons.access_time,
                          ),
                        if (heuresTravaillees != null) ...[
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 8),
                          _buildInfoRow(
                            'Heures travaillées',
                            heuresTravaillees,
                            Colors.blue,
                            Icons.timer,
                          ),
                        ],
                        if (isLate) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: const [
                                Icon(Icons.warning, color: Colors.red),
                                SizedBox(width: 8),
                                Text(
                                  'Vous êtes arrivé en retard',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Consumer<AuthProvider>(
                  builder: (context, authProvider, _) {
                    final user = authProvider.user;
                    if (user == null) return const SizedBox.shrink();
                    
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.person),
                        title: Text(user.name),
                        subtitle: Text(user.email ?? user.phone ?? ''),
                        trailing: Chip(
                          label: Text(user.role.toUpperCase()),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _buildInfoRow(String label, String value, Color color, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 16),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

