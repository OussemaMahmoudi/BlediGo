import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../core/models/service_model.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/empty_state.dart';

class AdminServicesScreen extends StatefulWidget {
  const AdminServicesScreen({Key? key}) : super(key: key);

  @override
  State<AdminServicesScreen> createState() => _AdminServicesScreenState();
}

class _AdminServicesScreenState extends State<AdminServicesScreen> {
  List<ServiceModel> _services = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchServices();
  }

  void _fetchServices() async {
    try {
      final response = await ApiClient().dio.get(Endpoints.services);
      if (mounted) {
        setState(() {
          _services = (response.data['data'] as List)
              .map((s) => ServiceModel.fromJson(s))
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des Services')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _services.isEmpty
              ? const EmptyState(title: 'Aucun service à administrer')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _services.length,
                  itemBuilder: (context, index) {
                    final svc = _services[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.business_center, color: AppColors.primary),
                        title: Text(svc.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(svc.category),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit, color: AppColors.accent),
                          onPressed: () {
                            // TODO: Edit service modal
                          },
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.adminGold,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
