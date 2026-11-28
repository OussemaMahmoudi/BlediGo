import 'package:flutter/material.dart';
import '../../core/models/service_model.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/primary_button.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:dio/dio.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';

class ServiceDetailScreen extends StatelessWidget {
  final ServiceModel service;

  const ServiceDetailScreen({Key? key, required this.service}) : super(key: key);

  void _showDemandModal(BuildContext context) {
    final noteCtrl = TextEditingController();
    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 24, right: 24, top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Demander le service: ${service.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Notes (Optionnel)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    text: 'Confirmer la demande',
                    isLoading: isLoading,
                    onPressed: () async {
                      setState(() => isLoading = true);
                      try {
                        await ApiClient().dio.post(Endpoints.demandService(service.id), data: {
                          'notes': noteCtrl.text,
                        });
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Demande envoyée'), backgroundColor: AppColors.success),
                          );
                        }
                      } catch (e) {
                         if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(content: Text('Erreur d\'envoi'), backgroundColor: AppColors.error),
                          );
                        }
                      } finally {
                        setState(() => isLoading = false);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détails du Service')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(service.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(service.category, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
            const SizedBox(height: 24),
            const Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text(service.description, style: const TextStyle(color: AppColors.textSub)),
            
            if (service.requiredDocuments.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text('Documents Requis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              ...service.requiredDocuments.map((doc) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.success, size: 20),
                    const SizedBox(width: 8),
                    Text(doc),
                  ],
                ),
              )).toList(),
            ],

            const SizedBox(height: 32),
            if (service.qrCodeUrl.isNotEmpty) ...[
              Center(
                child: QrImageView(
                  data: service.qrCodeUrl,
                  version: QrVersions.auto,
                  size: 200.0,
                ),
              ),
              const Center(child: Text('Présentez ce QR code sur place', style: TextStyle(color: AppColors.textSub))),
              const SizedBox(height: 32),
            ],

            if (service.isActive)
              PrimaryButton(
                text: 'Demander ce service',
                onPressed: () => _showDemandModal(context),
              )
            else
              const PrimaryButton(
                text: 'Service Temporairement Inactif',
                color: Colors.grey,
                onPressed: null,
              ),
          ],
        ),
      ),
    );
  }
}
