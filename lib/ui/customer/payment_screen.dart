import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/customer_provider.dart';
import '../../data/models/bill_model.dart';
import '../shared/theme.dart';
import '../shared/widgets/custom_button.dart';

class PaymentScreen extends StatefulWidget {
  final BillModel bill;

  const PaymentScreen({super.key, required this.bill});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String? _selectedMethod;
  bool _isProcessing = false;
  bool _isSuccess = false;

  final double _adminFee = 2500.0;

  // --- Payment Details Data ---
  final Map<String, Map<String, String>> _methodDetails = {
    'BCA Virtual Account': {
      'number': '8830108123456789',
      'holder': 'DWI AULIA NET',
      'type': 'Bank BCA',
    },
    'Mandiri Virtual Account': {
      'number': '9034208123456789',
      'holder': 'DWI AULIA NET',
      'type': 'Bank Mandiri',
    },
    'BNI Virtual Account': {
      'number': '8241008123456789',
      'holder': 'DWI AULIA NET',
      'type': 'Bank BNI',
    },
    'BRI Virtual Account': {
      'number': '1120108123456789',
      'holder': 'DWI AULIA NET',
      'type': 'Bank BRI',
    },
    'Dana E-Wallet': {
      'number': '0812-3456-7890',
      'holder': 'DWI AULIA NET',
      'type': 'DANA',
    },
    'OVO E-Wallet': {
      'number': '0812-3456-7890',
      'holder': 'DWI AULIA NET',
      'type': 'OVO',
    },
    'GoPay E-Wallet': {
      'number': '0812-3456-7890',
      'holder': 'DWI AULIA NET',
      'type': 'GoPay',
    },
    'LinkAja E-Wallet': {
      'number': '0812-3456-7890',
      'holder': 'DWI AULIA NET',
      'type': 'LinkAja',
    },
  };

  String _formatRupiah(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  void _processPayment() async {
    if (_selectedMethod == null) return;

    setState(() {
      _isProcessing = true;
    });

    final customerProvider = Provider.of<CustomerProvider>(
      context,
      listen: false,
    );

    // Simulate network delay for bank authorization
    await Future.delayed(const Duration(seconds: 2));

    final success = await customerProvider.payBill(
      widget.bill.id!,
      _selectedMethod!,
    );

    setState(() {
      _isProcessing = false;
      if (success) {
        _isSuccess = true;
      }
    });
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
              const SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Memproses Pembayaran...',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Mohon jangan tutup aplikasi atau menekan tombol kembali.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppTheme.textLight),
              ),
            ],
          ),
        ),
      );
    }

    if (_isSuccess) {
      final now = DateTime.now();
      final dateStr = DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(now);

      return Scaffold(
        backgroundColor: AppTheme.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.success.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: AppTheme.success,
                    size: 72,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Pembayaran Berhasil!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Transaksi Anda telah sukses diproses.',
                  style: TextStyle(color: AppTheme.textLight, fontSize: 13),
                ),
                const SizedBox(height: 32),

                // Digital Receipt Card
                Card(
                  color: Colors.white,
                  surfaceTintColor: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        const Text(
                          'STRUK DIGITAL RESMI',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            color: AppTheme.textLight,
                          ),
                        ),
                        const Divider(height: 24),
                        _buildReceiptRow(
                          'Produk Layanan',
                          'Dwi Aulia Net Internet',
                        ),
                        _buildReceiptRow('Periode Tagihan', widget.bill.month),
                        _buildReceiptRow('Tanggal Bayar', dateStr),
                        _buildReceiptRow('Metode Pembayaran', _selectedMethod!),
                        _buildReceiptRow(
                          'Status Transaksi',
                          'LUNAS / BERHASIL',
                          isSuccessVal: true,
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Pembayaran',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                            ),
                            Text(
                              _formatRupiah(totalPayment),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primary,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                CustomButton(
                  text: 'Kembali Ke Beranda',
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Pembayaran Tagihan'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Transaction Summary Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Rincian Transaksi',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const Divider(height: 20),
                    _buildSummaryRow(
                      'Tagihan Internet ${widget.bill.month}',
                      _formatRupiah(widget.bill.amount),
                    ),
                    _buildSummaryRow('Biaya Admin', _formatRupiah(_adminFee)),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          _formatRupiah(totalPayment),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primary,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Payment Methods Section
            const Text(
              'Pilih Metode Pembayaran',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 12),

            _buildPaymentMethodSection('Transfer Bank / Virtual Account', [
              'BCA Virtual Account',
              'Mandiri Virtual Account',
              'BNI Virtual Account',
              'BRI Virtual Account',
            ]),
            const SizedBox(height: 16),

            _buildPaymentMethodSection('E-Wallet & Mobile Payment', [
              'GoPay E-Wallet',
              'OVO E-Wallet',
              'Dana E-Wallet',
              'LinkAja E-Wallet',
            ]),
            const SizedBox(height: 24),

            // --- Instruction Card (Shows up when method selected) ---
            if (_selectedMethod != null) _buildInstructionCard(),

            const SizedBox(height: 32),

            CustomButton(
              text: 'Bayar Sekarang',
              onPressed: _selectedMethod == null ? null : _processPayment,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppTheme.textLight, fontSize: 13),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textDark,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(
    String label,
    String value, {
    bool isSuccessVal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppTheme.textLight, fontSize: 12),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: isSuccessVal ? AppTheme.success : AppTheme.textDark,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionCard() {
    final details = _methodDetails[_selectedMethod];
    if (details == null) return const SizedBox.shrink();

    return Card(
      elevation: 0,
      color: AppTheme.primaryLight.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.primary, width: 0.5),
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
                  size: 18,
                  color: AppTheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Instruksi Pembayaran (${details['type']})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            const Text(
              'Silakan transfer sesuai nominal ke nomor berikut:',
              style: TextStyle(fontSize: 12, color: AppTheme.textDark),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          details['number']!,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'a.n. ${details['holder']}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.copy,
                      color: AppTheme.primary,
                      size: 20,
                    ),
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: details['number']!),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Nomor berhasil disalin!'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '*Setelah transfer, tekan tombol "Bayar Sekarang" di bawah untuk konfirmasi.',
              style: TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: AppTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSection(String title, List<String> methods) {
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
              final isSelected = _selectedMethod == method;
              return ListTile(
                title: Text(
                  method,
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
}
