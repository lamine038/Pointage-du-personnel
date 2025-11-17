import 'package:flutter/material.dart';
import '../../models/site.dart';
import '../../services/api_service.dart';

class AddEditSiteDialog extends StatefulWidget {
  final Site? site;

  const AddEditSiteDialog({super.key, this.site});

  @override
  State<AddEditSiteDialog> createState() => _AddEditSiteDialogState();
}

class _AddEditSiteDialogState extends State<AddEditSiteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _adresseController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _radiusController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.site != null) {
      _nomController.text = widget.site!.nom;
      _adresseController.text = widget.site!.adresse ?? '';
      _latitudeController.text = widget.site!.latitude?.toString() ?? '';
      _longitudeController.text = widget.site!.longitude?.toString() ?? '';
      _radiusController.text = (widget.site!.radius ?? 50).toString();
    } else {
      _radiusController.text = '50';
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _adresseController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (widget.site == null) {
        // Créer
        await _apiService.createSite(
          nom: _nomController.text,
          adresse: _adresseController.text.isEmpty ? null : _adresseController.text,
          latitude: _latitudeController.text.isEmpty ? null : double.tryParse(_latitudeController.text),
          longitude: _longitudeController.text.isEmpty ? null : double.tryParse(_longitudeController.text),
          radius: int.tryParse(_radiusController.text),
        );
      } else {
        // Modifier
        await _apiService.updateSite(
          widget.site!.id,
          nom: _nomController.text,
          adresse: _adresseController.text.isEmpty ? null : _adresseController.text,
          latitude: _latitudeController.text.isEmpty ? null : double.tryParse(_latitudeController.text),
          longitude: _longitudeController.text.isEmpty ? null : double.tryParse(_longitudeController.text),
          radius: int.tryParse(_radiusController.text),
        );
      }

      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.site == null ? 'Site créé' : 'Site modifié'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.site == null ? 'Ajouter un site' : 'Modifier le site'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(
                  labelText: 'Nom du site *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Le nom est requis' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _adresseController,
                decoration: const InputDecoration(
                  labelText: 'Adresse',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latitudeController,
                      decoration: const InputDecoration(
                        labelText: 'Latitude',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _longitudeController,
                      decoration: const InputDecoration(
                        labelText: 'Longitude',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _radiusController,
                decoration: const InputDecoration(
                  labelText: 'Rayon (mètres)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Le rayon est requis';
                  final radius = int.tryParse(value);
                  if (radius == null || radius < 10 || radius > 1000) {
                    return 'Le rayon doit être entre 10 et 1000 mètres';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _save,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(widget.site == null ? 'Créer' : 'Modifier'),
        ),
      ],
    );
  }
}

