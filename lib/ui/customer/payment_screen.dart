import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/bill_model.dart';
import '../../data/models/payment_method_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/customer_provider.dart';
import '../shared/theme.dart';
import '../shared/widgets/custom_button.dart';

class PaymentScreen extends StatefulWidget {
  final BillModel bill;

  const PaymentScreen({super.key, required this.bill});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethodModel? _selectedMethod;
  bool _isProcessing = false;
  bool _isSuccess = false;
  XFile? _receiptImage;
  Uint8List? _webImage; // For web preview
  final ImagePicker _picker = ImagePicker();

  static const double _adminFee = 2500.0;

  void _processPayment() async {
    if (_selectedMethod == null) return;

    if (_receiptImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan sertakan bukti pembayaran terlebih dahulu'),
        ),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    final customerProvider = Provider.of<CustomerProvider>(
      context,
      listen: false,
    );

    try {
      // Get bytes for cross-platform compatibility
      final bytes = await _receiptImage!.readAsBytes();

      final success = await customerProvider.payWithReceipt(
        widget.bill.id!,
        _selectedMethod!.name,
        bytes,
      );

      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        if (success) {
          _isSuccess = true;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Gagal mengirim bukti. Pastikan koneksi stabil dan ukuran foto tidak terlalu besar.',
              ),
              backgroundColor: AppTheme.primary,
            ),
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      final errorMsg = e.toString();
      String userFriendlyError = 'Terjadi kesalahan: $errorMsg';

      if (errorMsg.contains('PGRST204') || errorMsg.contains('receipt_url')) {
        userFriendlyError =
            'Kesalahan Database: Kolom "receipt_url" tidak ditemukan. Mohon hubungi Admin untuk update database.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(userFriendlyError),
          backgroundColor: AppTheme.primary,
          duration: const Duration(seconds: 10),
        ),
      );
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          if (!mounted) return;
          setState(() {
            _webImage = bytes;
            _receiptImage = image;
          });
        } else {
          if (!mounted) return;
          setState(() {
            _receiptImage = image;
          });
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih foto: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double totalPayment = widget.bill.amount + _adminFee;

    if (_isProcessing) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: AppTheme.primary),
              const SizedBox(height: 24),
              const Text(
                'Memproses Pembayaran...',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Mohon jangan tutup aplikasi',
                style: TextStyle(fontSize: 14, color: AppTheme.textLight),
              ),
            ],
          ),
        ),
      );
    }

    if (_isSuccess) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: AppTheme.success, size: 80),
              const SizedBox(height: 24),
              const Text(
                'Pembayaran Berhasil!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                'Bukti pembayaran Anda telah dikirim dan sedang menunggu verifikasi Admin. Pemberitahuan akan muncul setelah dikonfirmasi.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: AppTheme.textLight),
              ),

              const SizedBox(height: 40),
              CustomButton(
                text: 'Kembali ke Dashboard',
                onPressed: () async {
                  final auth = Provider.of<AuthProvider>(context, listen: false);
                  final user = auth.currentUser;
                  if (user != null) {
                    await Provider.of<CustomerProvider>(context, listen: false)
                        .fetchCustomerData(user.id!, user.packageId);
                  }
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      );
    }

    final customerProvider = Provider.of<CustomerProvider>(context);
    final paymentMethods = customerProvider.paymentMethods;
    
    // Group methods by category
    final Map<String, List<PaymentMethodModel>> groupedMethods = {};
    for (var method in paymentMethods) {
      if (!groupedMethods.containsKey(method.category)) {
        groupedMethods[method.category] = [];
      }
      groupedMethods[method.category]!.add(method);
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Detail Pembayaran'), elevation: 0),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Bill Summary Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'Total Transfer (termasuk biaya admin)',
                    style: TextStyle(fontSize: 14, color: AppTheme.textLight),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    NumberFormat.currency(
                      locale: 'id_ID',
                      symbol: 'Rp',
                      decimalDigits: 0,
                    ).format(totalPayment),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tagihan ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0).format(widget.bill.amount)} + Biaya admin ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0).format(_adminFee)}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Bulan: ${widget.bill.month}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Metode Pembayaran',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  
                  if (paymentMethods.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          'Belum ada metode pembayaran yang tersedia. Hubungi admin.',
                          style: TextStyle(color: AppTheme.textLight, fontStyle: FontStyle.italic),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                  ...groupedMethods.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: _buildPaymentMethodSection(entry.key, entry.value),
                    );
                  }),

                  const SizedBox(height: 24),

                  // Instruction Card
                  if (_selectedMethod != null) _buildInstructionCard(),

                  const SizedBox(height: 32),

                  CustomButton(
                    text: 'Kirim Bukti Pembayaran',
                    onPressed: _selectedMethod == null ? null : _processPayment,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Catatan: nominal tagihan yang diverifikasi admin tetap sesuai tagihan (biaya admin ditampilkan sebagai rincian transfer).',
                    style: TextStyle(fontSize: 11, color: AppTheme.textLight),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSection(String title, List<PaymentMethodModel> methods) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textLight,
                ),
              ),
            ),
            ...methods.map((method) {
              final isSelected = _selectedMethod?.id == method.id;
              return ListTile(
                title: Text(
                  method.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                leading: Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: isSelected ? AppTheme.primary : AppTheme.textLight,
                ),
                onTap: () {
                  setState(() {
                    _selectedMethod = method;
                  });
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionCard() {
    final detail = _selectedMethod!;

    return Card(
      color: AppTheme.primaryLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.primary, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppTheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Instruksi Pembayaran ${detail.name}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Silakan transfer ke nomor berikut:',
              style: TextStyle(fontSize: 13, color: AppTheme.textDark),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        detail.accountNumber,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: detail.accountNumber),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Nomor berhasil disalin'),
                            ),
                          );
                        },
                        child: const Text('Salin'),
                      ),
                    ],
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Atas Nama:', style: TextStyle(fontSize: 12)),
                      Text(
                        detail.accountName,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Catatan: Silakan lampirkan bukti pembayaran agar Admin bisa memverifikasi tagihan Anda.',
              style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 20),

            // Image Picker UI
            const Text(
              'Unggah Bukti Transfer:',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _pickImage,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  children: [
                    if (_receiptImage != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: kIsWeb
                            ? (_webImage != null
                                  ? Image.memory(_webImage!, height: 150)
                                  : const SizedBox())
                            : Image.file(
                                File(_receiptImage!.path),
                                height: 150,
                              ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Ganti Foto',
                        style: TextStyle(color: AppTheme.primary, fontSize: 12),
                      ),
                    ] else ...[
                      const Icon(
                        Icons.add_a_photo_outlined,
                        color: AppTheme.primary,
                        size: 40,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Klik untuk memilih foto dari galeri',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


