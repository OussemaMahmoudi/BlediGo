import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../core/models/reclamation_model.dart';
import '../../shared/widgets/reclamation_card.dart';
import '../../shared/widgets/empty_state.dart';

class MyReclamationsScreen extends StatefulWidget {
  const MyReclamationsScreen({Key? key}) : super(key: key);

  @override
  State<MyReclamationsScreen> createState() => _MyReclamationsScreenState();
}

class _MyReclamationsScreenState extends State<MyReclamationsScreen> {
  List<ReclamationModel> _reclamations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMyReclamations();
  }

  void _fetchMyReclamations() async {
    try {
      final response = await ApiClient().dio.get(Endpoints.myHistory);
      if (mounted) {
        setState(() {
          _reclamations = (response.data['data'] as List)
              .map((r) => ReclamationModel.fromJson(r))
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
      appBar: AppBar(title: const Text('Mes Réclamations')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reclamations.isEmpty
              ? const EmptyState(title: 'Vous n\'avez soumis aucune réclamation')
              : RefreshIndicator(
                  onRefresh: () async => _fetchMyReclamations(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _reclamations.length,
                    itemBuilder: (context, index) {
                      return ReclamationCard(
                        reclamation: _reclamations[index],
                        onTap: () {
                          // TODO: Implement bottom sheet details
                        },
                      );
                    },
                  ),
                ),
    );
  }
}
