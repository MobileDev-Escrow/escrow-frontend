import 'dart:async';

import 'package:flutter/material.dart';

import '../../api.dart';
import '../../main.dart';
import '../../models.dart';
import '../../session.dart';
import '../../theme.dart';
import '../../widgets.dart';

/// Four-box OTP entry, verify CTA, resend countdown — the SMS frame.
class SmsScreen extends StatefulWidget {
  final String phone;
  const SmsScreen({super.key, required this.phone});

  @override
  State<SmsScreen> createState() => _SmsScreenState();
}

class _SmsScreenState extends State<SmsScreen> {
  final List<TextEditingController> _boxes =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _nodes = List.generate(4, (_) => FocusNode());

  int _resendIn = 45;
  Timer? _timer;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _resendIn = 45;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_resendIn > 0) {
          _resendIn--;
        } else {
          t.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _boxes) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _code => _boxes.map((c) => c.text).join();

  Future<void> _verify() async {
    if (_code.length < 4) {
      showAppSnack(context, 'Enter the 4-digit code.');
      return;
    }
    setState(() => _busy = true);
    try {
      final data = await Api.instance.post('/api/auth/otp/verify/', {
        'phone': widget.phone,
        'code': _code,
      });
      Session.instance.setUser(AppUser.fromJson(data['user']));
      await Session.instance.applyToken(data['token']);
      if (!mounted) return;
      goHome(context);
    } catch (e) {
      if (mounted) showAppSnack(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    if (_resendIn > 0) return;
    try {
      await Api.instance.post('/api/auth/otp/request/', {'phone': widget.phone});
      if (mounted) {
        showAppSnack(context, 'A new code is on its way.');
        _startCountdown();
      }
    } catch (e) {
      if (mounted) showAppSnack(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              const Text(
                'Verify your phone',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'We sent a 4-digit code to ${widget.phone.isEmpty ? 'your number' : widget.phone}.',
                style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 4; i++)
                    Container(
                      width: 58,
                      height: 58,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: AppColors.fill,
                        borderRadius: BorderRadius.circular(AppRadius.field),
                      ),
                      alignment: Alignment.center,
                      child: TextField(
                        controller: _boxes[i],
                        focusNode: _nodes[i],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                        decoration: const InputDecoration(
                          counterText: '',
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                        onChanged: (value) {
                          if (value.isNotEmpty && i < 3) {
                            _nodes[i + 1].requestFocus();
                          } else if (value.isEmpty && i > 0) {
                            _nodes[i - 1].requestFocus();
                          }
                          setState(() {});
                        },
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                label: _busy ? 'Verifying...' : 'Verify',
                onPressed: _busy ? null : _verify,
              ),
              const SizedBox(height: 10),
              Center(
                child: _resendIn > 0
                    ? Text(
                        'Resend code in 0:${_resendIn.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.placeholder),
                      )
                    : GhostLink('Resend code', onPressed: _resend),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
