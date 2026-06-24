import 'package:flutter/material.dart';
import 'package:dwi_aulia_net/data/models/package_model.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/admin_provider.dart';
import '../../data/models/user_model.dart';
import '../shared/theme.dart';
import '../shared/widgets/custom_button.dart';
import '../shared/widgets/custom_text_field.dart';
import '../shared/widgets/status_badge.dart';

class ManageBillsScreen extends StatefulWidget {
  const ManageBillsScreen({super.key});

  @override
  State<ManageBillsScreen> createState() => _ManageBillsScreenState();
}

class _ManageBillsScreenState extends State<ManageBillsScreen> {
  String _formatRupiah(double amount) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);
    final bills = adminProvider.bills;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Kelola Tagihan'),
        elevation: 0,
      ),
      body: bills.isEmpty
          ? const Center(
              child: Text(
                'Belum ada tagihan diterbitkan.',
                style: TextStyle(color: AppTheme.textLight),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: bills.length,
              itemBuilder: (context, index) {
                final bill = bills[index];

                // Find user details
                final UserModel user = adminProvider.customers.firstWhere(
                  (c) => c.id == bill.userId,
                  orElse: () => UserModel(
                    username: '',
                    password: '',
                    name: 'Pelanggan Terhapus',
                    phone: '',
                    address: '',
                    role: 'pelanggan',
                  ),
                );

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              user.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                            ),
                            StatusBadge(status: bill.status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Periode Tagihan: ${bill.month}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Total Nominal: ${_formatRupiah(bill.amount)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Jatuh Tempo: ${bill.dueDate}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textLight,
                          ),
                        ),
                        if (bill.status == 'paid') ...[
                          const SizedBox(height: 6),
                          Text(
                            'Dibayar pada: ${bill.paymentDate} (${bill.paymentMethod})',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (bill.status == 'unpaid') ...[
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.success,
                                  side: const BorderSide(color: AppTheme.success),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                icon: const Icon(Icons.check, size: 16),
                                label: const Text('Tandai Lunas', style: TextStyle(fontSize: 12)),
                                onPressed: () => _confirmMarkAsPaid(bill.id!, user.name),
                              ),
                              const SizedBox(width: 12),
                            ],
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.primary,
                                side: const BorderSide(color: AppTheme.primary),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: const Icon(Icons.delete_outline, size: 16),
                              label: const Text('Hapus', style: TextStyle(fontSize: 12)),
                              onPressed: () => _confirmDelete(bill.id!),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showGenerateBillForm(),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Buat Tagihan', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  void _showGenerateBillForm() {
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController();
    
    // Default months
    final now = DateTime.now();
    final months = [
      "Januari", "Februari", "Maret", "April", "Mei", "Juni",
      "Juli", "Agustus", "September", "Oktober", "November", "Desember"
    ];
    final defaultMonth = "${months[now.month - 1]} ${now.year}";
    final monthController = TextEditingController(text: defaultMonth);
    final dueDateController = TextEditingController(text: '25 ${months[now.month - 1]} ${now.year}');

    int? selectedUserId;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final adminProvider = Provider.of<AdminProvider>(context);

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Penerbitan Tagihan Bulanan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // User selection
                      const Text(
                        'Pilih Pelanggan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        initialValue: selectedUserId,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.person, color: AppTheme.textLight),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        hint: const Text('Pilih pelanggan penerima tagihan'),
                        items: adminProvider.customers.map((user) {
                          return DropdownMenuItem<int>(
                            value: user.id,
                            child: Text(user.name),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setModalState(() {
                            selectedUserId = val;
                            // Prefill amount automatically based on user's active package!
                            if (val != null) {
                              final u = adminProvider.customers.firstWhere((c) => c.id == val);
                              if (u.packageId != null) {
                                final pkg = adminProvider.packages
                                    .cast<PackageModel?>()
                                    .firstWhere(
                                      (p) => p?.id == u.packageId,
                                      orElse: () => null,
                                    );
                                if (pkg != null) {
                                  amountController.text = pkg.price.toStringAsFixed(0);
                                }
                              } else {
                                amountController.text = '';
                              }
                            }
                          });
                        },
                        validator: (value) => value == null ? 'Pelanggan wajib dipilih' : null,
                      ),
                      const SizedBox(height: 16),
                      
                      CustomTextField(
                        controller: monthController,
                        label: 'Periode Tagihan',
                        hint: 'Contoh: Juni 2026',
                        prefixIcon: Icons.calendar_month,
                        validator: (value) => value!.isEmpty ? 'Periode tagihan wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),
                      
                      CustomTextField(
                        controller: amountController,
                        label: 'Jumlah Tagihan (Rp)',
                        hint: 'Masukkan nominal tagihan',
                        prefixIcon: Icons.monetization_on_outlined,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value!.isEmpty) return 'Jumlah tagihan wajib diisi';
                          if (double.tryParse(value) == null) return 'Harus berupa angka';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      CustomTextField(
                        controller: dueDateController,
                        label: 'Batas Jatuh Tempo',
                        hint: 'Contoh: 25 Juni 2026',
                        prefixIcon: Icons.date_range,
                        validator: (value) => value!.isEmpty ? 'Batas jatuh tempo wajib diisi' : null,
                      ),
                      const SizedBox(height: 30),
                      
                      CustomButton(
                        text: 'Terbitkan Tagihan',
                        onPressed: () async {
                          if (!formKey.currentState!.validate() || selectedUserId == null) return;

                          final String month = monthController.text.trim();
                          final double amount = double.parse(amountController.text.trim());
                          final String dueDate = dueDateController.text.trim();

                          final success = await adminProvider.generateBillForUser(
                            selectedUserId!,
                            month,
                            amount,
                            dueDate,
                          );

                          if (success && context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Tagihan baru berhasil diterbitkan'),
                                backgroundColor: AppTheme.success,
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmMarkAsPaid(int billId, String userName) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Konfirmasi Pelunasan'),
          content: Text('Apakah Anda yakin ingin menandai tagihan untuk "$userName" ini sebagai LUNAS secara manual?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final adminProvider = Provider.of<AdminProvider>(context, listen: false);
                final success = await adminProvider.markBillAsPaid(billId, 'Admin Manual System');
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tagihan berhasil ditandai Lunas'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                }
              },
              child: const Text('Tandai Lunas', style: TextStyle(color: AppTheme.success, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _confirmDelete(int billId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Tagihan'),
          content: const Text('Apakah Anda yakin ingin menghapus catatan tagihan ini? Tindakan ini tidak dapat dibatalkan.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final adminProvider = Provider.of<AdminProvider>(context, listen: false);
                final success = await adminProvider.deleteBill(billId);
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tagihan berhasil dihapus'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                }
              },
              child: const Text('Hapus', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
