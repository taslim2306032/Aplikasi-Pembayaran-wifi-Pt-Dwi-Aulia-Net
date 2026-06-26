import 'package:flutter/material.dart';
import 'package:dwi_aulia_net/ui/shared/theme.dart';

/// Widget tombol panduan penggunaan + dialog/sheet step-by-step
class UserGuideButton extends StatelessWidget {
  const UserGuideButton({super.key});

  void _showGuide(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _UserGuideSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showGuide(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF5252), Color(0xFFE12026)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.menu_book_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text(
              'Panduan Penggunaan',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Bottom Sheet Panduan ────────────────────────────────────────────────────

class _UserGuideSheet extends StatefulWidget {
  const _UserGuideSheet();

  @override
  State<_UserGuideSheet> createState() => _UserGuideSheetState();
}

class _UserGuideSheetState extends State<_UserGuideSheet>
    with SingleTickerProviderStateMixin {
  int _currentPage = 0;
  late final PageController _pageController;
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;

  static const List<_GuideStep> _steps = [
    _GuideStep(
      icon: Icons.app_registration_rounded,
      iconColor: Color(0xFF7C4DFF),
      bgColor: Color(0xFFEDE7F6),
      title: 'Daftar Akun',
      subtitle: 'Langkah 1',
      description:
          'Pelanggan baru harus mendaftar terlebih dahulu. Tekan tombol '
          '"Daftar Sekarang" di halaman login, lalu isi data diri lengkap: '
          'nama, username, password, nomor WhatsApp, dan alamat.',
      tips: [
        'Username minimal 4 karakter, tanpa spasi',
        'Password minimal 6 karakter',
        'Nomor WA aktif agar Admin bisa menghubungi',
      ],
    ),
    _GuideStep(
      icon: Icons.login_rounded,
      iconColor: Color(0xFF1565C0),
      bgColor: Color(0xFFE3F2FD),
      title: 'Masuk ke Akun',
      subtitle: 'Langkah 2',
      description:
          'Setelah terdaftar dan disetujui Admin, masukkan username dan '
          'password yang telah kamu daftarkan, lalu tekan "Masuk Ke Akun".',
      tips: [
        'Gunakan username, bukan email',
        'Centang ikon mata untuk melihat password',
        'Hubungi Admin jika lupa password',
      ],
    ),
    _GuideStep(
      icon: Icons.dashboard_rounded,
      iconColor: Color(0xFF00897B),
      bgColor: Color(0xFFE0F2F1),
      title: 'Dashboard Pelanggan',
      subtitle: 'Langkah 3',
      description:
          'Setelah login, kamu akan melihat dashboard utama yang menampilkan '
          'tagihan aktif, tanggal jatuh tempo, dan status paket internet kamu. '
          'Klik ikon 🔔 untuk melihat notifikasi.',
      tips: [
        'Tagihan berwarna merah = belum dibayar',
        'Tagihan berwarna hijau = sudah lunas',
        'Pull down untuk refresh data terbaru',
      ],
    ),
    _GuideStep(
      icon: Icons.payment_rounded,
      iconColor: Color(0xFFE65100),
      bgColor: Color(0xFFFFF3E0),
      title: 'Bayar Tagihan',
      subtitle: 'Langkah 4',
      description:
          'Tekan tombol "Bayar Sekarang" pada tagihan yang belum dibayar. '
          'Pilih metode pembayaran (Transfer Bank atau E-Wallet), '
          'salin nomor rekening, lakukan transfer, lalu unggah foto bukti pembayaran.',
      tips: [
        'Pilih metode: BCA / Mandiri / DANA / GoPay / dll',
        'Salin nomor rekening dengan tepat',
        'Upload foto bukti transfer yang jelas',
      ],
    ),
    _GuideStep(
      icon: Icons.verified_rounded,
      iconColor: Color(0xFF2E7D32),
      bgColor: Color(0xFFE8F5E9),
      title: 'Verifikasi Admin',
      subtitle: 'Langkah 5',
      description:
          'Setelah upload bukti bayar, status tagihan berubah menjadi '
          '"Menunggu Verifikasi". Admin akan memeriksa dan mengkonfirmasi. '
          'Kamu akan mendapat notifikasi setelah dikonfirmasi.',
      tips: [
        'Proses verifikasi maks. 1x24 jam kerja',
        'Cek tab "Riwayat" untuk status terbaru',
        'Tagihan akan berstatus "Lunas" setelah konfirmasi',
      ],
    ),
    _GuideStep(
      icon: Icons.support_agent_rounded,
      iconColor: Color(0xFFAD1457),
      bgColor: Color(0xFFFCE4EC),
      title: 'Laporan Gangguan',
      subtitle: 'Langkah 6',
      description:
          'Jika mengalami gangguan internet, buka tab "Komplain" di menu bawah. '
          'Pilih kategori gangguan, tulis deskripsi masalah, lalu kirim. '
          'Admin akan menindaklanjuti sesegera mungkin.',
      tips: [
        'Sertakan waktu terjadinya gangguan',
        'Jelaskan masalah dengan detail',
        'Cek status komplain di tab yang sama',
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _animController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _animController.reverse().then((_) {
      setState(() => _currentPage = index);
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
      _animController.forward();
    });
  }

  void _next() {
    if (_currentPage < _steps.length - 1) _goToPage(_currentPage + 1);
  }

  void _prev() {
    if (_currentPage > 0) _goToPage(_currentPage - 1);
  }

  @override
  Widget build(BuildContext context) {
    final _ = _steps[_currentPage];
    final isFirst = _currentPage == 0;
    final isLast = _currentPage == _steps.length - 1;

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: AppTheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Panduan Penggunaan Aplikasi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                  tooltip: 'Tutup',
                ),
              ],
            ),
          ),

          // Step indicator dots
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_steps.length, (i) {
                final isActive = i == _currentPage;
                return GestureDetector(
                  onTap: () => _goToPage(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isActive ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isActive ? AppTheme.primary : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              }),
            ),
          ),

          // Content
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _steps.length,
              itemBuilder: (_, index) {
                return _StepContent(
                  step: _steps[index],
                  fadeAnimation: _fadeAnim,
                  stepNumber: index + 1,
                  totalSteps: _steps.length,
                );
              },
            ),
          ),

          // Navigation buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
            child: Row(
              children: [
                // Prev button
                if (!isFirst)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _prev,
                      icon: const Icon(Icons.arrow_back_ios_rounded, size: 16),
                      label: const Text('Sebelumnya'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primary,
                        side: const BorderSide(color: AppTheme.primary),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  )
                else
                  const Expanded(child: SizedBox()),

                const SizedBox(width: 12),

                // Next / Close button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isLast ? () => Navigator.pop(context) : _next,
                    icon: Icon(
                      isLast
                          ? Icons.check_circle_outline_rounded
                          : Icons.arrow_forward_ios_rounded,
                      size: 16,
                    ),
                    label: Text(isLast ? 'Selesai' : 'Selanjutnya'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Step Content Widget ────────────────────────────────────────────────────

class _StepContent extends StatelessWidget {
  final _GuideStep step;
  final Animation<double> fadeAnimation;
  final int stepNumber;
  final int totalSteps;

  const _StepContent({
    required this.step,
    required this.fadeAnimation,
    required this.stepNumber,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: fadeAnimation,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon area
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: step.bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(step.icon, color: step.iconColor, size: 52),
              ),
            ),
            const SizedBox(height: 20),

            // Step label
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: step.bgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${step.subtitle} dari $totalSteps',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: step.iconColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Title
            Center(
              child: Text(
                step.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Description
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FC),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                step.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF444444),
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tips
            Row(
              children: [
                Container(
                  width: 3,
                  height: 16,
                  decoration: BoxDecoration(
                    color: step.iconColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Tips Penting',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...step.tips.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 5),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: step.iconColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF555555),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ─── Data Model ─────────────────────────────────────────────────────────────

class _GuideStep {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String subtitle;
  final String description;
  final List<String> tips;

  const _GuideStep({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.tips,
  });
}
