import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../core/models/reclamation_model.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/reclamation_card.dart';
import '../../shared/widgets/empty_state.dart';

class AgentDashboardScreen extends StatefulWidget {
  const AgentDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AgentDashboardScreen> createState() => _AgentDashboardScreenState();
}

class _AgentDashboardScreenState extends State<AgentDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<ReclamationModel> _assignedReclamations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchAssigned();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _fetchAssigned() async {
    try {
      final response = await ApiClient().dio.get(Endpoints.all);
      // In reality, API should filter by assigned agent, we will just simulate filter locally if needed
      // assuming endpoint `/all` gives all reclamations.
      if (mounted) {
        setState(() {
          _assignedReclamations = (response.data['data'] as List)
              .map((r) => ReclamationModel.fromJson(r))
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<ReclamationModel> _filterByStatus(String status) {
    if (status == 'Resolved') {
      return _assignedReclamations.where((r) => r.status == 'Resolved' || r.status == 'Rejected' || r.status == 'Cancelled').toList();
    }
    return _assignedReclamations.where((r) => r.status == status).toList();
  }

  Widget _buildList(String status) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    
    final filtered = _filterByStatus(status);
    if (filtered.isEmpty) {
      return const EmptyState(title: 'Aucune réclamation dans cette catégorie');
    }

    return RefreshIndicator(
      onRefresh: () async => _fetchAssigned(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          return ReclamationCard(
            reclamation: filtered[index],
            onTap: () {
              // TODO: Detail sheet with status update
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Espace Agent'),
        backgroundColor: AppColors.agentGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              auth.logout();
              context.go('/login');
            },
          )
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'En attente'),
            Tab(text: 'En cours'),
            Tab(text: 'Traitées'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList('Pending'),
          _buildList('In Progress'),
          _buildList('Resolved'),
        ],
      ),
    );
  }
}
