import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../core/models/reclamation_model.dart';
import '../../shared/widgets/reclamation_card.dart';
import '../../shared/widgets/empty_state.dart';

class PublicFeedScreen extends StatefulWidget {
  const PublicFeedScreen({Key? key}) : super(key: key);

  @override
  State<PublicFeedScreen> createState() => _PublicFeedScreenState();
}

class _PublicFeedScreenState extends State<PublicFeedScreen> {
  List<ReclamationModel> _reclamations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchFeed();
  }

  void _fetchFeed() async {
    try {
      final response = await ApiClient().dio.get(Endpoints.public);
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
      appBar: AppBar(title: const Text('Fil public')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reclamations.isEmpty
              ? const EmptyState(title: 'Aucune réclamation publique')
              : RefreshIndicator(
                  onRefresh: () async => _fetchFeed(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _reclamations.length,
                    itemBuilder: (context, index) {
                      return ReclamationCard(
                        reclamation: _reclamations[index],
                        onTap: () {
                          // TODO: Navigate to detail
                        },
                      );
                    },
                  ),
                ),
    );
  }
}
