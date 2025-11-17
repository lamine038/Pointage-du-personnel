import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/pointage_provider.dart';
import '../models/pointage.dart';

class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadHistoriqueIfNeeded();
    });
  }

  Future<void> _loadHistoriqueIfNeeded() async {
    if (!mounted) return;
    final pointageProvider = context.read<PointageProvider>();
    
    // Toujours charger/rafraîchir l'historique pour avoir les données à jour
    // (l'historique peut changer avec de nouveaux pointages)
    await pointageProvider.loadHistorique();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PointageProvider>(
      builder: (context, pointageProvider, _) {
        if (pointageProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (pointageProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(pointageProvider.error!),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => pointageProvider.loadHistorique(),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
        }

        if (pointageProvider.historique.isEmpty) {
          return const Center(
            child: Text('Aucun pointage enregistré'),
          );
        }

        // Grouper par date
        final grouped = <String, List<Pointage>>{};
        for (var pointage in pointageProvider.historique) {
          final dateKey = DateFormat('yyyy-MM-dd').format(pointage.heure);
          grouped.putIfAbsent(dateKey, () => []).add(pointage);
        }

        return RefreshIndicator(
          onRefresh: () => pointageProvider.loadHistorique(),
          child: ListView.builder(
            itemCount: grouped.length,
            itemBuilder: (context, index) {
              final dateKey = grouped.keys.elementAt(index);
              final pointages = grouped[dateKey]!;
              final date = DateTime.parse(dateKey);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ExpansionTile(
                  title: Text(
                    DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(date),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  children: pointages.map((pointage) {
                    // Vérifier si c'est un manager/admin qui voit les pointages de son équipe
                    final isManagerView = pointage.user != null;
                    
                    return ListTile(
                      leading: Icon(
                        pointage.type == 'arrivee' ? Icons.login : Icons.logout,
                        color: pointage.type == 'arrivee'
                            ? (pointage.isLate ? Colors.red : Colors.green)
                            : Colors.blue,
                      ),
                      title: Text(
                        isManagerView 
                            ? '${pointage.user!.name} - ${pointage.type == 'arrivee' ? 'Arrivée' : 'Départ'}'
                            : (pointage.type == 'arrivee' ? 'Arrivée' : 'Départ'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        pointage.site?.nom ?? 'Site inconnu',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            DateFormat('HH:mm').format(pointage.heure),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          if (pointage.isLate && pointage.type == 'arrivee')
                            const Text(
                              'Retard',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

