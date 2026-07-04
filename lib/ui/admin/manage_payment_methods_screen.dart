import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../data/models/payment_method_model.dart';
import '../shared/theme.dart';
import '../shared/widgets/custom_button.dart';
import '../shared/widgets/custom_text_field.dart';

class ManagePaymentMethodsScreen extends StatefulWidget {
  const ManagePaymentMethodsScreen({super.key});

  @override
  State<ManagePaymentMethodsScreen> createState() => _ManagePaymentMethodsScreenState();
}

class _ManagePaymentMethodsScreenState extends State<ManagePaymentMethodsScreen> {
  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);
    final methods = adminProvider.paymentMethods;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Kelola Metode Pembayaran'), elevation: 0),
      body: methods.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.account_balance_wallet_outlined,
                      size: 64, color: AppTheme.textLight.withValues(alpha: 0.5)),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum ada metode pembayaran.',
                    style: TextStyle(color: AppTheme.textLight),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: methods.length,
              itemBuilder: (context, index) {
                final method = methods[index];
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
                              method.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, color: AppTheme.info),
                                  onPressed: () => _showMethodForm(method: method),
                                  constraints: const BoxConstraints(),
                                  padding: EdgeInsets.zero,
                                ),
                                const SizedBox(width: 14),
                                IconButton(
                                  icon: const Icon(Icons.delete_outlined, color: AppTheme.primary),
                                  onPressed: () => _confirmDelete(method.id!, method.name),
                                  constraints: const BoxConstraints(),
                                  padding: EdgeInsets.zero,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        _buildInfoRow(Icons.category, 'Kategori', method.category),
                        _buildInfoRow(Icons.numbers, 'No. Rekening/HP', method.accountNumber),
                        _buildInfoRow(Icons.person_outline, 'Atas Nama', method.accountName),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMethodForm(),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppTheme.textLight),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textLight,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, color: AppTheme.textDark),
            ),
          ),
        ],
      ),
    );
  }

  void _showMethodForm({PaymentMethodModel? method}) {
    final bool isEdit = method != null;
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(text: method?.name ?? '');
    final accountNumController = TextEditingController(text: method?.accountNumber ?? '');
    final accountNameController = TextEditingController(text: method?.accountName ?? '');
    
    String selectedCategory = method?.category ?? 'Bank Transfer';
    final List<String> categories = ['Bank Transfer', 'E-Wallet'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final adminProvider = Provider.of<AdminProvider>(context, listen: false);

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
                      Text(
                        isEdit ? 'Edit Metode Pembayaran' : 'Tambah Metode Baru',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 20),

                      CustomTextField(
                        controller: nameController,
                        label: 'Nama Bank / E-Wallet',
                        hint: 'Contoh: BCA, Mandiri, GoPay',
                        prefixIcon: Icons.account_balance,
                        validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Kategori',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedCategory,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.category, color: AppTheme.textLight),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: categories.map((cat) {
                          return DropdownMenuItem(value: cat, child: Text(cat));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setModalState(() => selectedCategory = val);
                        },
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        controller: accountNumController,
                        label: 'Nomor Rekening / No. HP',
                        hint: 'Nomor akun',
                        prefixIcon: Icons.numbers,
                        keyboardType: TextInputType.number,
                        validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),

                      CustomTextField(
                        controller: accountNameController,
                        label: 'Atas Nama',
                        hint: 'Nama pemilik rekening',
                        prefixIcon: Icons.person,
                        validator: (value) => value!.isEmpty ? 'Wajib diisi' : null,
                      ),
                      const SizedBox(height: 30),

                      CustomButton(
                        text: isEdit ? 'Simpan Perubahan' : 'Tambah',
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;

                          bool success;
                          if (isEdit) {
                            success = await adminProvider.editPaymentMethod(
                              method.copyWith(
                                name: nameController.text.trim(),
                                category: selectedCategory,
                                accountNumber: accountNumController.text.trim(),
                                accountName: accountNameController.text.trim(),
                              ),
                            );
                          } else {
                            success = await adminProvider.addPaymentMethod(
                              name: nameController.text.trim(),
                              category: selectedCategory,
                              accountNumber: accountNumController.text.trim(),
                              accountName: accountNameController.text.trim(),
                            );
                          }

                          if (success && context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEdit ? 'Berhasil diperbarui' : 'Berhasil ditambahkan',
                                ),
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

  void _confirmDelete(int id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Metode Pembayaran?'),
        content: Text('Apakah Anda yakin ingin menghapus "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            onPressed: () async {
              Navigator.pop(context); // close dialog
              final success = await Provider.of<AdminProvider>(context, listen: false)
                  .deletePaymentMethod(id);
                  
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Metode pembayaran berhasil dihapus'),
                    backgroundColor: AppTheme.success,
                  ),
                );
              }
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
