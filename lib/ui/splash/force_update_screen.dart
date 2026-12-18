import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../shared/theme.dart';
import '../shared/widgets/custom_button.dart';

class ForceUpdateScreen extends StatelessWidget {
  final String downloadUrl;
  
  const ForceUpdateScreen({
    super.key, 
    required this.downloadUrl,
  });

  Future<void> _launchUrl() async {
    final Uri url = Uri.parse(downloadUrl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $downloadUrl');
    }
  }

  @override
  Widget build(BuildContext context) {
    // WillPopScope prevents the user from going back using the system back button
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.system_update_rounded,
                  size: 100,
                  color: AppTheme.primary,
                ),
                const SizedBox(height: 32),
                const Text(
                  'Pembaruan Wajib',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Versi aplikasi yang Anda gunakan saat ini sudah usang dan tidak didukung lagi. Silakan unduh versi terbaru untuk melanjutkan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.textLight,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 48),
                CustomButton(
                  text: 'Unduh Pembaruan',
                  onPressed: () {
                    _launchUrl();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

