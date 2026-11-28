import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/auth/token_storage.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/primary_button.dart';

class OtpVerificationScreen extends StatefulWidget {
  final Map<String, dynamic> registerData;

  const OtpVerificationScreen({Key? key, required this.registerData}) : super(key: key);

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpCtrl = TextEditingController();
  bool _isLoading = false;
  int _countdown = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    setState(() => _countdown = 60);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _verifyOtpAndRegister(String otp) async {
    setState(() => _isLoading = true);
    try {
      final dio = ApiClient().dio;
      final email = widget.registerData['email'];

      // 1. Verify OTP
      await dio.post(Endpoints.verifyOtp, data: {
        'email': email,
        'otp': otp,
      });

      // 2. Register User
      final regResponse = await dio.post(Endpoints.register, data: widget.registerData);
      
      // 3. Save Token and Auth
      final token = regResponse.data['token'];
      if (token != null) {
        await TokenStorage.saveToken(token);
        if (mounted) {
          await context.read<AuthProvider>().initializeAuth();
          final role = widget.registerData['role'];
          if (role == 'Citoyen') context.go('/citoyen/dashboard');
          if (role == 'Agent') context.go('/agent/dashboard');
          if (role == 'Admin') context.go('/admin/dashboard');
        }
      }
    } catch (e) {
      if (mounted) {
        String msg = 'Code invalide ou erreur serveur';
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
      appBar: AppBar(title: const Text('Vérification OTP')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Entrez le code envoyé à :',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.textSub),
              ),
              const SizedBox(height: 8),
              Text(
                widget.registerData['email'] ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
              const SizedBox(height: 32),
              
              PinCodeTextField(
                appContext: context,
                length: 6,
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                animationType: AnimationType.fade,
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(8),
                  fieldHeight: 50,
                  fieldWidth: 40,
                  activeColor: AppColors.primary,
                  inactiveColor: AppColors.border,
                  selectedColor: AppColors.accent,
                ),
                onChanged: (value) {},
                onCompleted: _verifyOtpAndRegister,
              ),
              
              const SizedBox(height: 32),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                PrimaryButton(
                  text: 'Vérifier',
                  onPressed: () {
                    if (_otpCtrl.text.length == 6) {
                      _verifyOtpAndRegister(_otpCtrl.text);
                    }
                  },
                ),
                
              const SizedBox(height: 24),
              TextButton(
                onPressed: _countdown == 0 ? () {
                  _startTimer();
                  // Re-send OTP using api client
                  ApiClient().dio.post(Endpoints.sendOtp, data: {
                    'email': widget.registerData['email'],
                    'firstName': widget.registerData['firstName'],
                    'role': widget.registerData['role'],
                  });
                } : null,
                child: Text(
                  _countdown > 0 ? 'Renvoyer le code dans $_countdown s' : 'Renvoyer le code',
                  style: TextStyle(color: _countdown > 0 ? AppColors.textSub : AppColors.primary),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
