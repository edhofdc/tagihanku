import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tagihanku/core/localization/app_localizations.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Text(
                l10n.translate('welcome_msg'),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.translate('login_subtitle'),
                style: const TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const Spacer(),
              _buildTextField(l10n.translate('email'), Icons.email_outlined),
              const SizedBox(height: 16),
              _buildTextField(l10n.translate('password'), Icons.lock_outline, isPassword: true),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: Text(l10n.translate('forgot_password')),
                ),
              ),
              const SizedBox(height: 24),
              _buildLoginButton(context, l10n),
              const SizedBox(height: 16),
              Center(child: Text(l10n.translate('offline_mode_active'), style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.translate('no_account')),
                  TextButton(
                    onPressed: () {},
                    child: Text(l10n.translate('register_now')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String hint, IconData icon, {bool isPassword = false}) {
    return TextField(
      obscureText: isPassword,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  Widget _buildLoginButton(BuildContext context, AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pushReplacementNamed(context, '/dashboard');
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(l10n.translate('login_demo'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
