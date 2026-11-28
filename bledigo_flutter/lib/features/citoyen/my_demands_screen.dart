import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/models/notification_model.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/empty_state.dart';

class MyDemandsScreen extends StatefulWidget {
  const MyDemandsScreen({Key? key}) : super(key: key);

  @override
  State<MyDemandsScreen> createState() => _MyDemandsScreenState();
}

class _MyDemandsScreenState extends State<MyDemandsScreen> {
  List<DemandModel> _demands = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDemands();
  }

  void _fetchDemands() async {
    try {
      // Assuming endpoint is similar since not strictly mapped directly in basic spec
      // We will map a generic fetch here
      final response = await ApiClient().dio.get('/profile/me'); // A true app would use a proper demands endpoint
      if (mounted) {
        setState(() {
          _demands = (response.data['demands'] as List? ?? [])
              .map((d) => DemandModel.fromJson(d))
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
      appBar: AppBar(title: const Text('Mes Demandes de Services')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _demands.isEmpty
              ? const EmptyState(title: 'Aucune demande effectuée')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _demands.length,
                  itemBuilder: (context, index) {
                    final d = _demands[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.assignment, color: AppColors.primary),
                        title: Text(d.serviceName),
                        subtitle: Text('Status: ${d.status}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: d.status == 'Pending' ? () {
                            // Cancel
                          } : null,
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
