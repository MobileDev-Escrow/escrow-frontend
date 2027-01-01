import 'package:flutter/material.dart';

import '../../api.dart';
import '../../main.dart';
import '../../models.dart';
import '../../session.dart';
import '../../theme.dart';
import '../../widgets.dart';
import 'sms_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final phone = _phone.text.trim();
    final password = _password.text;
    if (phone.isEmpty || password.isEmpty) {
      showAppSnack(context, 'Enter your phone number and password.');
      return;
    }
    setState(() => _busy = true);
    try {
      final data = await Api.instance.post('/api/auth/login/', {
        'phone': phone,
        'password': password,
      });
      if (!mounted) return;
      if (data['requires_otp'] == true) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => SmsScreen(phone: phone)),
        );
      } else {
        Session.instance.setUser(AppUser.fromJson(data['user']));
        await Session.instance.applyToken(data['token']);
        if (!mounted) return;
        goHome(context);
      }
    } catch (e) {
      if (mounted) showAppSnack(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 48),
              const Center(
                child: Icon(
                  Icons.inventory_2_outlined,
                  size: 56,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'SafeShip Escrow',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Buyer and seller payments, held safely',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.placeholder),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const Spacer(),
                  for (var i = 0; i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.only(left: 5),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.chipLight,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                style: const TextStyle(fontSize: 14, color: AppColors.ink),
                decoration: const InputDecoration(hintText: '+251 9.. .. .. ..'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: _obscure,
                style: const TextStyle(fontSize: 14, color: AppColors.ink),
                decoration: InputDecoration(
                  hintText: 'Password',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 18,
                      color: AppColors.placeholder,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: _busy ? 'Signing in...' : 'Sign in',
                onPressed: _busy ? null : _submit,
              ),
              const SizedBox(height: 8),
              GhostLink('Forgot password?'),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'First time here?',
                    style: TextStyle(fontSize: 13, color: AppColors.inkSoft),
                  ),
                  GhostLink(
                    'Create an account',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SmsScreen(phone: '')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
