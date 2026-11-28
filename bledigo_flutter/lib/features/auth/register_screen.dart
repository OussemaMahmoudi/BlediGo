import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/input_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(text: '+216');
  final _cinCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _municipalityCtrl = TextEditingController(text: 'Tunis');

  String _selectedRole = 'Citoyen';
  bool _isLoading = false;
  bool _acceptTerms = false;

  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez accepter les conditions'), backgroundColor: AppColors.error),
      );
      return;
    }

    if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Les mots de passe ne correspondent pas'), backgroundColor: AppColors.error),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final dio = ApiClient().dio;
      final registerData = {
        'firstName': _firstNameCtrl.text.trim(),
        'lastName': _lastNameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'password': _passwordCtrl.text.trim(),
        'municipality': _municipalityCtrl.text.trim(),
        'role': _selectedRole,
      };

      if (_selectedRole == 'Citoyen') {
        registerData['cin'] = _cinCtrl.text.trim();
      }

      // Step 1: Send OTP
      await dio.post(Endpoints.sendOtp, data: {
        'email': registerData['email'],
        'firstName': registerData['firstName'],
        'role': registerData['role'],
      });

      if (mounted) {
        // Navigate to OTP screen with data
        context.push('/verify-otp', extra: registerData);
      }
    } catch (e) {
      if (mounted) {
        String msg = 'Erreur lors de l\'enregistrement';
        if (e is DioException && e.response?.data != null) {
          msg = e.response?.data['message'] ?? msg;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Créer un compte')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: ['Citoyen', 'Agent'].map((role) {
                  return Expanded(
                    child: RadioListTile<String>(
                      title: Text(role),
                      value: role,
                      groupValue: _selectedRole,
                      onChanged: (val) {
                        setState(() => _selectedRole = val!);
                      },
                      activeColor: AppColors.primary,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              InputField(
                label: 'Prénom',
                controller: _firstNameCtrl,
                validator: (v) => v!.isEmpty ? 'Requis' : null,
              ),
              const SizedBox(height: 16),
              InputField(
                label: 'Nom',
                controller: _lastNameCtrl,
                validator: (v) => v!.isEmpty ? 'Requis' : null,
              ),
              const SizedBox(height: 16),
              InputField(
                label: 'Email',
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v!.contains('@') ? null : 'Email invalide',
              ),
              const SizedBox(height: 16),
              InputField(
                label: 'Téléphone',
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
              ),
              if (_selectedRole == 'Citoyen') ...[
                const SizedBox(height: 16),
                InputField(
                  label: 'CIN (8 chiffres)',
                  controller: _cinCtrl,
                  keyboardType: TextInputType.number,
                ),
              ],
              const SizedBox(height: 16),
              InputField(
                label: 'Mot de passe',
                controller: _passwordCtrl,
                isPassword: true,
                validator: (v) => v!.length >= 6 ? null : 'Min 6 caractères',
              ),
              const SizedBox(height: 16),
              InputField(
                label: 'Confirmer Mot de passe',
                controller: _confirmPasswordCtrl,
                isPassword: true,
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('J\'accepte les conditions d\'utilisation'),
                value: _acceptTerms,
                onChanged: (val) => setState(() => _acceptTerms = val!),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'S\'inscrire',
                isLoading: _isLoading,
                onPressed: _handleRegister,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
