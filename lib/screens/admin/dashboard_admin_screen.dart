import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../models/user.dart';
import '../../models/pointage.dart';
import '../../providers/pointage_provider.dart';

class DashboardAdminScreen extends StatefulWidget {
  const DashboardAdminScreen({super.key});

  @override
  State<DashboardAdminScreen> createState() => _DashboardAdminScreenState();
}

class _DashboardAdminScreenState extends State<DashboardAdminScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  Map<String, dynamic>? _dashboardData;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
    // Charger les pointages récents
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        try {
          context.read<PointageProvider>().loadHistorique();
        } catch (e) {
          // Provider non disponible, ignorer
        }
      }
    });
  }

  Future<void> _loadDashboard() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _apiService.getDashboard();
      if (!mounted) return;
      setState(() {
        _dashboardData = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ne pas utiliser Scaffold ici car on est déjà dans le body d'un Scaffold parent
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              'Erreur: $_error',
              style: TextStyle(color: Colors.red.shade700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadDashboard,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_dashboardData == null) {
      return const Center(child: Text('Aucune donnée disponible'));
    }

    final stats = _dashboardData!['stats'] as Map<String, dynamic>;
    final presents = _dashboardData!['presents'] as List<dynamic>;
    final absents = _dashboardData!['absents'] as List<dynamic>;
    final retards = _dashboardData!['retards'] as List<dynamic>;

    return RefreshIndicator(
      onRefresh: () async {
        await _loadDashboard();
        // Recharger aussi les pointages
        if (mounted) {
          try {
            await context.read<PointageProvider>().loadHistorique();
          } catch (e) {
            // Provider non disponible, ignorer
          }
        }
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec date
            Text(
              'Aujourd\'hui - ${DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(DateTime.now())}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Cartes de statistiques
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Présents',
                    stats['presents'].toString(),
                    Colors.green,
                    Icons.check_circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    'Retards',
                    stats['retards'].toString(),
                    Colors.red,
                    Icons.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Absents',
                    stats['absents'].toString(),
                    Colors.orange,
                    Icons.person_off,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    'Total',
                    stats['total_employes'].toString(),
                    Colors.blue,
                    Icons.people,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Section Présents
            if (presents.isNotEmpty) ...[
              _buildSectionTitle('✅ Présents du jour (${presents.length})'),
              const SizedBox(height: 8),
              ...presents.take(5).map((present) => _buildPresentCard(present)),
              if (presents.length > 5)
                TextButton(
                  onPressed: () {
                    // TODO: Naviguer vers la liste complète
                  },
                  child: const Text('Voir plus...'),
                ),
              const SizedBox(height: 24),
            ],

            // Section Retards
            if (retards.isNotEmpty) ...[
              _buildSectionTitle('⚠️ Retards aujourd\'hui (${retards.length})'),
              const SizedBox(height: 8),
              ...retards.take(5).map((retard) => _buildRetardCard(retard)),
              if (retards.length > 5)
                TextButton(
                  onPressed: () {
                    // TODO: Naviguer vers la liste complète
                  },
                  child: const Text('Voir plus...'),
                ),
              const SizedBox(height: 24),
            ],

            // Section Absents
            if (absents.isNotEmpty) ...[
              _buildSectionTitle('❌ Absents (${absents.length})'),
              const SizedBox(height: 8),
              ...absents.take(5).map((absent) => _buildAbsentCard(absent)),
              if (absents.length > 5)
                TextButton(
                  onPressed: () {
                    // TODO: Naviguer vers la liste complète
                  },
                  child: const Text('Voir plus...'),
                ),
            ],

            // Section Pointages récents
            const SizedBox(height: 24),
            _buildSectionTitle('📋 Pointages récents'),
            const SizedBox(height: 8),
            Consumer<PointageProvider>(
              builder: (context, pointageProvider, _) {
                if (pointageProvider.isLoading) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final pointages = pointageProvider.historique;
                if (pointages.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.grey.shade600),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text('Aucun pointage enregistré aujourd\'hui'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Trier les pointages par heure (plus récent en premier)
                final sortedPointages = List<Pointage>.from(pointages)
                  ..sort((a, b) => b.heure.compareTo(a.heure));

                // Prendre les 10 plus récents
                final recentPointages = sortedPointages.take(10).toList();

                return Column(
                  children: recentPointages.map((pointage) {
                    return _buildPointageCard(pointage);
                  }).toList(),
                );
              },
            ),

            // TODO: Section Pointages suspects (GPS hors zone)
            const SizedBox(height: 24),
            _buildSectionTitle('🔍 Pointages suspects'),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey.shade600),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('Aucun pointage suspect détecté'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, MaterialColor color, IconData icon) {
    return Card(
      color: color.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: color.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildPresentCard(dynamic present) {
    final user = User.fromJson(present);
    final pointages = present['pointages'] as List<dynamic>?;
    final arrivee = pointages?.firstWhere(
      (p) => p['type'] == 'arrivee',
      orElse: () => null,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Icon(Icons.person, color: Colors.green.shade700),
        ),
        title: Text(user.name),
        subtitle: arrivee != null
            ? Text('Arrivée: ${DateFormat('HH:mm').format(DateTime.parse(arrivee['heure']))}')
            : const Text('En cours'),
        trailing: const Icon(Icons.check_circle, color: Colors.green),
      ),
    );
  }

  Widget _buildRetardCard(dynamic retard) {
    final user = User.fromJson(retard['user']);
    DateTime heure;
    try {
      if (retard['heure'] is String) {
        heure = DateTime.parse(retard['heure']);
      } else if (retard['heure'] is Map) {
        heure = DateTime.parse(retard['heure']['date'] ?? retard['heure'].toString());
      } else {
        heure = DateTime.now();
      }
    } catch (e) {
      heure = DateTime.now();
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.red.shade50,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.red.shade100,
          child: Icon(Icons.warning, color: Colors.red.shade700),
        ),
        title: Text(user.name),
        subtitle: Text('Arrivée: ${DateFormat('HH:mm').format(heure)}'),
        trailing: const Icon(Icons.warning, color: Colors.red),
      ),
    );
  }

  Widget _buildAbsentCard(dynamic absent) {
    final user = User.fromJson(absent);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.orange.shade100,
          child: Icon(Icons.person_off, color: Colors.orange.shade700),
        ),
        title: Text(user.name),
        subtitle: Text(user.email ?? user.phone ?? ''),
        trailing: const Icon(Icons.cancel, color: Colors.orange),
      ),
    );
  }

  Widget _buildPointageCard(Pointage pointage) {
    final isArrivee = pointage.type == 'arrivee';
    final color = isArrivee ? Colors.green : Colors.blue;
    final icon = isArrivee ? Icons.login : Icons.logout;
    final typeLabel = isArrivee ? 'Arrivée' : 'Départ';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.shade100,
          child: Icon(icon, color: color.shade700, size: 20),
        ),
        title: Text(
          pointage.user?.name ?? 'Employé inconnu',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '$typeLabel - ${DateFormat('HH:mm').format(pointage.heure)}',
              style: TextStyle(color: color.shade700),
            ),
            if (pointage.site != null) ...[
              const SizedBox(height: 2),
              Text(
                '📍 ${pointage.site!.nom}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
            if (pointage.isLate && isArrivee) ...[
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(Icons.warning, size: 14, color: Colors.red.shade700),
                  const SizedBox(width: 4),
                  Text(
                    'En retard',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        trailing: Icon(
          isArrivee ? Icons.arrow_downward : Icons.arrow_upward,
          color: color,
        ),
      ),
    );
  }
}

