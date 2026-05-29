import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../data/app_state.dart';
import '../../utils/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  static const _adminCreds = {
    'email': 'admin@artsub.com',
    'password': 'admin123',
  };

  void _tryLogin() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    await Future.delayed(const Duration(milliseconds: 400));
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    final state = context.read<AppState>();

    if (email == _adminCreds['email'] && pass == _adminCreds['password']) {
      state.login('admin');
      return;
    }

    // Cek organizer
    try {
      final org = state.organizers.firstWhere(
        (o) => o.email == email && o.password == pass,
      );
      state.login('organizer', organizerId: org.id);
      return;
    } catch (_) {}

    setState(() {
      _loading = false;
      _error = 'Email atau password salah.';
    });
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.cream,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.brown,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  CupertinoIcons.building_2_fill,
                  color: AppColors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Selamat Datang',
                style: TextStyle(
                  fontSize: 28,
                  fontFamily: 'Georgia',
                  fontWeight: FontWeight.w700,
                  color: AppColors.brownDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Masuk ke Dashboard',
                style: TextStyle(fontSize: 15, color: AppColors.textMid),
              ),
              const SizedBox(height: 36),

              // Email
              _label('Email'),
              _field(
                _emailCtrl,
                'artsub@gmail.com',
                keyboard: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              // Password
              _label('Password'),
              _field(_passCtrl, 'Masukkan password', obscure: true),
              const SizedBox(height: 8),

              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(fontSize: 13, color: AppColors.red),
                  ),
                ),

              const SizedBox(height: 8),
              GestureDetector(
                onTap: _loading ? null : _tryLogin,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.brown,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: _loading
                        ? const CupertinoActivityIndicator(
                            color: AppColors.white,
                          )
                        : const Text(
                            'Masuk',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
      );

  Widget _field(
    TextEditingController ctrl,
    String placeholder, {
    bool obscure = false,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.divider),
      ),
      child: CupertinoTextField(
        controller: ctrl,
        placeholder: placeholder,
        obscureText: obscure,
        keyboardType: keyboard,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: null,
        style: const TextStyle(fontSize: 14, color: AppColors.textDark),
        placeholderStyle: const TextStyle(
          fontSize: 14,
          color: AppColors.textLight,
        ),
      ),
    );
  }
}
