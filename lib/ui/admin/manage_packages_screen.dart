import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/admin_provider.dart';
import '../../data/models/package_model.dart';
import '../shared/theme.dart';
import '../shared/widgets/custom_text_field.dart';

class ManagePackagesScreen extends StatefulWidget {
  const ManagePackagesScreen({super.key});

  @override
  State<ManagePackagesScreen> createState() => _ManagePackagesScreenState();
}

class _ManagePackagesScreenState extends State<ManagePackagesScreen> {
  String _formatRupiah(double amount) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final adminProvider = Provider.of<AdminProvider>(context);
    final packages = adminProvider.packages;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Kelola Paket Internet'),
        elevation: 0,
      ),
      body: packages.isEmpty
          ? const Center(
              child: Text(
                'Belum ada paket internet terdaftar.',
                style: TextStyle(color: AppTheme.textLight),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: packages.length,
              itemBuilder: (context, index) {
                final package = packages[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Icon(Icons.speed, color: AppTheme.primary, size: 24),
                      ),
                    ),
                    title: Text(
                      package.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        'Kecepatan: ${package.speed} Mbps\nHarga: ${_formatRupiah(package.price)} / bulan',
                        style: const TextStyle(fontSize: 12, height: 1.4),
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, color: AppTheme.info),
                          onPressed: () => _showPackageForm(package: package),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppTheme.primary),
                          onPressed: () => _confirmDelete(package.id!, package.name),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPackageForm(),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showPackageForm({PackageModel? package}) {
    final bool isEdit = package != null;
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(text: package?.name ?? '');
    final speedController = TextEditingController(text: package?.speed.toString() ?? '');
    final priceController = TextEditingController(text: package?.price.toStringAsFixed(0) ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            isEdit ? 'Edit Paket Internet' : 'Tambah Paket Baru',
            style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(
                    controller: nameController,
                    label: 'Nama Paket',
                    hint: 'Contoh: Dwi Aulia Net Gamer 50 Mbps',
                    prefixIcon: Icons.wifi,
                    validator: (val) => val!.isEmpty ? 'Nama paket wajib diisi' : null,
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    controller: speedController,
                    label: 'Kecepatan (Mbps)',
                    hint: 'Masukkan angka (misal: 30)',
                    prefixIcon: Icons.speed,
                    keyboardType: TextInputType.number,
                    validator: (val) {
                      if (val!.isEmpty) return 'Kecepatan wajib diisi';
                      if (int.tryParse(val) == null) return 'Harus berupa angka bulat';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    controller: priceController,
                    label: 'Harga Bulanan (Rp)',
                    hint: 'Masukkan nominal harga (misal: 280000)',
                    prefixIcon: Icons.monetization_on_outlined,
                    keyboardType: TextInputType.number,
                    validator: (val) {
                      if (val!.isEmpty) return 'Harga wajib diisi';
                      if (double.tryParse(val) == null) return 'Harus berupa angka';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final adminProvider = Provider.of<AdminProvider>(context, listen: false);
                final String name = nameController.text.trim();
                final int speed = int.parse(speedController.text.trim());
                final double price = double.parse(priceController.text.trim());

                bool success;
                if (isEdit) {
                  final updatedPkg = package.copyWith(name: name, speed: speed, price: price);
                  success = await adminProvider.editPackage(updatedPkg);
                } else {
                  success = await adminProvider.addPackage(name, speed, price);
                }

                if (success && context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isEdit
                          ? 'Paket berhasil diperbarui'
                          : 'Paket baru berhasil ditambahkan'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                }
              },
              child: Text(
                isEdit ? 'Simpan' : 'Tambah',
                style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  void _confirmDelete(int id, String name) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Paket'),
          content: Text('Apakah Anda yakin ingin menghapus paket "$name"? Pelanggan yang berlangganan paket ini akan berubah status paketnya menjadi "Tidak Ada Paket".'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final adminProvider = Provider.of<AdminProvider>(context, listen: false);
                final success = await adminProvider.deletePackage(id);
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Paket berhasil dihapus'),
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
