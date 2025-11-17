import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:ui' as ui;
import '../providers/pointage_provider.dart';
import '../models/site.dart';

class PointageScreen extends StatefulWidget {
  const PointageScreen({super.key});

  @override
  State<PointageScreen> createState() => _PointageScreenState();
}

class _PointageScreenState extends State<PointageScreen> {
  Site? _selectedSite;
  String _pointageType = 'arrivee';
  bool _isScanning = false;
  MobileScannerController? _scannerController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSitesAndSelectFirst();
    });
  }

  Future<void> _loadSitesAndSelectFirst() async {
    if (!mounted) return;
    final pointageProvider = context.read<PointageProvider>();
    
    // Vérifier si les sites sont déjà chargés (éviter le double chargement)
    if (pointageProvider.sites.isEmpty) {
      await pointageProvider.loadSites();
    }
    
    // Sélectionner automatiquement le premier site s'il n'y en a qu'un
    if (mounted && pointageProvider.sites.isNotEmpty && _selectedSite == null) {
      setState(() {
        _selectedSite = pointageProvider.sites.first;
      });
    }
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    super.dispose();
  }

  Future<void> _handlePointageGPS() async {
    if (_selectedSite == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un site avant de pointer'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Vérifier si le service de localisation est activé
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le service de localisation est désactivé. Veuillez l\'activer dans les paramètres.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 4),
        ),
      );
      return;
    }

    // Demander la permission de localisation
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permission de localisation refusée. Veuillez l\'autoriser dans les paramètres.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
          ),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La localisation est définitivement refusée. Veuillez l\'activer dans les paramètres de l\'application.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 5),
        ),
      );
      return;
    }

    // Afficher un indicateur de chargement
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: true,
        onPopInvoked: (didPop) {
          // Le dialog sera automatiquement fermé par Flutter
        },
        child: const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Récupération de votre position...'),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Obtenir la position actuelle avec précision
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      
      if (!mounted) return;
      // Fermer le dialog de chargement GPS
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      
      final pointageProvider = context.read<PointageProvider>();
      final messenger = ScaffoldMessenger.of(context);
      
      // Afficher un indicateur pendant l'envoi
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => PopScope(
          canPop: true,
          onPopInvoked: (didPop) {
            // Le dialog sera automatiquement fermé par Flutter
          },
          child: const Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Enregistrement du pointage...'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final success = await pointageProvider.createPointage(
        siteId: _selectedSite!.id,
        type: _pointageType,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (!mounted) return;
      // Fermer le dialog d'envoi
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      
      if (success) {
        messenger.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pointage ${_pointageType == 'arrivee' ? 'd\'arrivée' : 'de départ'} enregistré avec succès !',
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
      await pointageProvider.loadTodayPointages();
      // Rafraîchir aussi l'historique
      await pointageProvider.loadHistorique();
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(pointageProvider.error ?? 'Erreur lors du pointage'),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      // Fermer tous les dialogs qui pourraient être ouverts
      try {
        while (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      } catch (_) {
        // Ignorer les erreurs de navigation
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Erreur GPS: ${e.toString()}'),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _handlePointageQR() async {
    if (_selectedSite == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un site avant de pointer'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Vérifier la permission de la caméra
    final cameraStatus = await Permission.camera.request();
    if (!mounted) return;
    
    if (!cameraStatus.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permission de la caméra refusée. Veuillez l\'autoriser dans les paramètres.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 4),
        ),
      );
      return;
    }

    // Initialiser le scanner
    setState(() {
      _isScanning = true;
      _scannerController = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        facing: CameraFacing.back,
      );
    });
  }

  void _onQRCodeDetect(String code) async {
    if (_selectedSite == null || !mounted) return;
    
    // Nettoyer le code scanné (supprimer les espaces, retours à la ligne, etc.)
    final cleanedCode = code.trim();
    
    // Vérifier si le code scanné ressemble à une date (format YYYY-MM-DD ou similaire)
    // Détecter les formats: YYYY-MM-DD, YYYY-MM-DD HH:MM:SS, etc.
    final datePattern1 = RegExp(r'\d{4}-\d{2}-\d{2}');
    final datePattern2 = RegExp(r'\d{4}-\d{2}-\d{2}\s+\d{4}-\d{2}-\d{2}'); // Double date
    final datePattern3 = RegExp(r'\d{4}-\d{2}-\d{2}.*\d{2}:\d{2}:\d{2}'); // Date avec heure
    
    if (datePattern1.hasMatch(cleanedCode) || 
        datePattern2.hasMatch(cleanedCode) || 
        datePattern3.hasMatch(cleanedCode)) {
      // Arrêter le scanner
      _scannerController?.stop();
      _scannerController?.dispose();
      setState(() {
        _isScanning = false;
        _scannerController = null;
      });
      
      if (!mounted) return;
      
      // Fermer le dialog de scanner si ouvert
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'QR Code invalide !\n'
                  'Le code scanné ressemble à une date.\n'
                  'Veuillez scanner le QR code du site affiché dans l\'application.',
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
      return;
    }
    
    // Vérifier que le code scanné correspond au code du site sélectionné
    if (_selectedSite!.qrCodePath != null && cleanedCode != _selectedSite!.qrCodePath) {
      // Arrêter le scanner
      _scannerController?.stop();
      _scannerController?.dispose();
      setState(() {
        _isScanning = false;
        _scannerController = null;
      });
      
      if (!mounted) return;
      
      // Fermer le dialog de scanner si ouvert
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'QR Code invalide !\n'
                  'Code scanné: ${cleanedCode.length > 30 ? cleanedCode.substring(0, 30) + "..." : cleanedCode}\n'
                  'Code attendu: ${_selectedSite!.qrCodePath!.length > 30 ? _selectedSite!.qrCodePath!.substring(0, 30) + "..." : _selectedSite!.qrCodePath}',
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
      return;
    }
    
    // Arrêter le scanner immédiatement
    _scannerController?.stop();
    _scannerController?.dispose();
    setState(() {
      _isScanning = false;
      _scannerController = null;
    });

    if (!mounted) return;

    // Afficher un indicateur de chargement
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: true,
        onPopInvoked: (didPop) {
          // Le dialog sera automatiquement fermé par Flutter
        },
        child: const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Enregistrement du pointage...'),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final pointageProvider = context.read<PointageProvider>();
    final messenger = ScaffoldMessenger.of(context);
    
    // Utiliser le code nettoyé
    final success = await pointageProvider.createPointage(
      siteId: _selectedSite!.id,
      type: _pointageType,
      qrCode: cleanedCode,
    );

    if (!mounted) return;
    // Fermer le dialog de chargement QR
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }

    if (success) {
      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pointage ${_pointageType == 'arrivee' ? 'd\'arrivée' : 'de départ'} enregistré avec succès !',
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
      await pointageProvider.loadTodayPointages();
      // Rafraîchir aussi l'historique
      await pointageProvider.loadHistorique();
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(pointageProvider.error ?? 'Erreur lors du pointage'),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  // Fonction pour utiliser directement le QR code affiché dans l'app
  Future<void> _useQRCodeDirectly(String qrCode) async {
    if (_selectedSite == null || !mounted) return;

    // Vérification finale avant envoi
    if (qrCode != _selectedSite!.qrCodePath) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Erreur: Le QR code ne correspond pas au site sélectionné.',
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    // Afficher un indicateur de chargement
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Enregistrement du pointage...'),
              ],
            ),
          ),
        ),
      ),
    );

    final pointageProvider = context.read<PointageProvider>();
    final messenger = ScaffoldMessenger.of(context);
    
    final success = await pointageProvider.createPointage(
      siteId: _selectedSite!.id,
      type: _pointageType,
      qrCode: qrCode,
    );

    if (!mounted) return;
    // Fermer le dialog de chargement
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }

    if (success) {
      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pointage ${_pointageType == 'arrivee' ? 'd\'arrivée' : 'de départ'} enregistré avec succès !',
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
      await pointageProvider.loadTodayPointages();
      // Rafraîchir aussi l'historique
      await pointageProvider.loadHistorique();
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(pointageProvider.error ?? 'Erreur lors du pointage'),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PointageProvider>(
      builder: (context, pointageProvider, _) {
        if (_isScanning && _scannerController != null) {
          return PopScope(
            canPop: true,
            onPopInvoked: (didPop) {
              if (didPop) {
                // Nettoyer quand on fait retour
                _scannerController?.stop();
                _scannerController?.dispose();
                if (mounted) {
                  setState(() {
                    _isScanning = false;
                    _scannerController = null;
                  });
                }
              }
            },
            child: Scaffold(
              appBar: AppBar(
                title: const Text('Scanner QR Code'),
                leading: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _scannerController?.stop();
                    _scannerController?.dispose();
                    if (mounted) {
                      setState(() {
                        _isScanning = false;
                        _scannerController = null;
                      });
                    }
                  },
                ),
              ),
            body: Stack(
              children: [
                MobileScanner(
                  controller: _scannerController,
                  onDetect: (capture) {
                    final List<Barcode> barcodes = capture.barcodes;
                    for (final barcode in barcodes) {
                      if (barcode.rawValue != null && mounted) {
                        _onQRCodeDetect(barcode.rawValue!);
                        break;
                      }
                    }
                  },
                ),
                // Overlay avec instructions
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.qr_code_scanner,
                          color: Colors.white,
                          size: 48,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Scannez le QR Code du site',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Positionnez le QR Code dans le cadre',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '⚠️ Scannez le QR code affiché dans l\'app,\n'
                            'pas celui de la galerie !',
                            style: TextStyle(
                              color: Colors.yellow.shade300,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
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

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Type de pointage',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'arrivee',
                            label: Text('Arrivée'),
                            icon: Icon(Icons.login),
                          ),
                          ButtonSegment(
                            value: 'depart',
                            label: Text('Départ'),
                            icon: Icon(Icons.logout),
                          ),
                        ],
                        selected: {_pointageType},
                        onSelectionChanged: (Set<String> newSelection) {
                          setState(() => _pointageType = newSelection.first);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sélectionner un site',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (pointageProvider.isLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (pointageProvider.sites.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.warning, color: Colors.red.shade700),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Aucun site disponible. Contactez votre administrateur.',
                                  style: TextStyle(color: Colors.red.shade700),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        DropdownButtonFormField<Site>(
                          value: _selectedSite,
                          decoration: const InputDecoration(
                            labelText: 'Site',
                            hintText: 'Sélectionnez un site',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.location_on),
                          ),
                          items: pointageProvider.sites.map((site) {
                            return DropdownMenuItem<Site>(
                              value: site,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.business, size: 20),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      site.nom,
                                      style: const TextStyle(fontSize: 16),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (site) {
                            if (site != null) {
                              setState(() {
                                _selectedSite = site;
                              });
                            }
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Veuillez sélectionner un site';
                            }
                            return null;
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Méthode de pointage',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _handlePointageGPS();
                      },
                      icon: const Icon(Icons.location_on, size: 24),
                      label: const Text(
                        'GPS',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        backgroundColor: _selectedSite == null 
                            ? Colors.grey.shade400 
                            : Colors.blue,
                        foregroundColor: Colors.white,
                        elevation: _selectedSite == null ? 2 : 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _handlePointageQR();
                      },
                      icon: const Icon(Icons.qr_code_scanner, size: 24),
                      label: const Text(
                        'QR Code',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        backgroundColor: _selectedSite == null 
                            ? Colors.grey.shade400 
                            : Colors.green,
                        foregroundColor: Colors.white,
                        elevation: _selectedSite == null ? 2 : 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_selectedSite == null && pointageProvider.sites.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '⚠️ Veuillez sélectionner un site dans la liste ci-dessus avant de pointer',
                          style: TextStyle(
                            color: Colors.orange.shade700,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_selectedSite != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Site sélectionné: ${_selectedSite!.nom}',
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Afficher le QR Code du site pour référence
                if (_selectedSite!.qrCodePath != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text(
                            'QR Code du site',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: QrImageView(
                              data: _selectedSite!.qrCodePath!,
                              version: QrVersions.auto,
                              size: 200.0,
                              backgroundColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Bouton pour utiliser directement le QR code
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _useQRCodeDirectly(_selectedSite!.qrCodePath!);
                              },
                              icon: const Icon(Icons.check_circle, size: 20),
                              label: const Text(
                                'Utiliser ce QR code',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Code: ${_selectedSite!.qrCodePath}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                              fontFamily: 'monospace',
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '💡 Cliquez sur "Utiliser ce QR code" ou scannez-le avec le bouton "QR Code"',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade700,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}

