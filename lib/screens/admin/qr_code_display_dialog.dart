import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/site.dart';

class QrCodeDisplayDialog extends StatelessWidget {
  final Site site;

  const QrCodeDisplayDialog({super.key, required this.site});

  @override
  Widget build(BuildContext context) {
    final qrValue = site.qrCodePath ?? '';

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'QR Code - ${site.nom}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            if (qrValue.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: QrImageView(
                  data: qrValue,
                  version: QrVersions.auto,
                  size: 250.0,
                ),
              )
            else
              const Text('QR Code non disponible'),
            const SizedBox(height: 24),
            Text(
              'Code: ${qrValue.isNotEmpty ? qrValue.substring(0, qrValue.length > 20 ? 20 : qrValue.length) : "N/A"}...',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
              label: const Text('Fermer'),
            ),
          ],
        ),
      ),
    );
  }
}

