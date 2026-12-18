import 'package:flutter/material.dart';
import '../shared/theme.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Pendaftaran')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Card(
            color: Colors.white,
            surfaceTintColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppTheme.border),
            ),
            child: const Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_outline, size: 40, color: AppTheme.primary),
                  SizedBox(height: 12),
                  Text(
                    'Pendaftaran Mandiri Dinonaktifkan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Pendaftaran akun baru hanya dapat dilakukan oleh Admin WIFA DWIAULIA. Silakan hubungi Admin untuk dibuatkan akun.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textLight, fontSize: 13),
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
