import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/input_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  String _selectedRole = 'Citoyen'; // Default role

  final List<String> _roles = ['Citoyen', 'Agent', 'Admin'];
  
  Color _getRoleColor(String role) {
    switch (role) {
      case 'Citoyen': return AppColors.primary;
      case 'Agent': return AppColors.agentGreen;
      case 'Admin': return AppColors.adminGold;
      default: return AppColors.primary;
    }
  }

  void _handleLogin() async {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs'), backgroundColor: AppColors.error),
      );
      return;
    }

    try {
      final authProvider = context.read<AuthProvider>();
      await authProvider.login(email, password, _selectedRole);
      
      // Go router will redirect automatically based on state, but we can push explicitly:
      if (mounted) {
        if (_selectedRole == 'Citoyen') context.go('/citoyen/dashboard');
        if (_selectedRole == 'Agent') context.go('/agent/dashboard');
        if (_selectedRole == 'Admin') context.go('/admin/dashboard');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final themeColor = _getRoleColor(_selectedRole);

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: AppTheme.cardShadow,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Connexion BlediGo',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Accédez à votre espace $_selectedRole',
                    style: const TextStyle(color: AppColors.textSub),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  
                  // Role Selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _roles.map((role) {
                      final isSelected = _selectedRole == role;
                      final baseColor = _getRoleColor(role);
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedRole = role),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected ? baseColor.withOpacity(0.1) : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected ? baseColor : AppColors.border,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              role,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? baseColor : AppColors.textSub,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  
                  InputField(
                    label: 'Email',
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  const SizedBox(height: 16),
                  InputField(
                    label: 'Mot de passe',
                    controller: _passwordCtrl,
                    isPassword: true,
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                  
                  const SizedBox(height: 32),
                  PrimaryButton(
                    text: 'Se connecter',
                    color: themeColor,
                    isLoading: authProvider.isLoading,
                    onPressed: _handleLogin,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
