import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../services/api_service.dart';
import '../../../models/user.dart';

class DashboardEntrepriseTab extends StatefulWidget {
  const DashboardEntrepriseTab({super.key});

  @override
  State<DashboardEntrepriseTab> createState() => _DashboardEntrepriseTabState();
}

class _DashboardEntrepriseTabState extends State<DashboardEntrepriseTab> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  Map<String, dynamic>? _dashboardData;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _apiService.getDashboard();
      setState(() {
        _dashboardData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
      onRefresh: _loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Statistiques
            Text(
              'Aujourd\'hui - ${DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(DateTime.now())}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total',
                    stats['total_employes'].toString(),
                    Colors.blue,
                    Icons.people,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    'Présents',
                    stats['presents'].toString(),
                    Colors.green,
                    Icons.check_circle,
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
                    'Retards',
                    stats['retards'].toString(),
                    Colors.red,
                    Icons.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Présents
            if (presents.isNotEmpty) ...[
              _buildSectionTitle('✅ Employés présents (${presents.length})'),
              const SizedBox(height: 8),
              ...presents.map((present) => _buildPresentCard(present)),
              const SizedBox(height: 24),
            ],

            // Absents
            if (absents.isNotEmpty) ...[
              _buildSectionTitle('❌ Employés absents (${absents.length})'),
              const SizedBox(height: 8),
              ...absents.map((absent) => _buildAbsentCard(absent)),
              const SizedBox(height: 24),
            ],

            // Retards
            if (retards.isNotEmpty) ...[
              _buildSectionTitle('⚠️ Retards aujourd\'hui (${retards.length})'),
              const SizedBox(height: 8),
              ...retards.map((retard) => _buildRetardCard(retard)),
            ],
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
}

